import * as admin from "firebase-admin";
import {onDocumentWritten} from "firebase-functions/v2/firestore";

if (!admin.apps.length) {
  admin.initializeApp();
}

interface Transaction {
  peerGroupKey: string;
  type: string;
  category?: string;
  amountKobo: number;
  transactionDate: admin.firestore.Timestamp;
  isDeleted: boolean;
}

interface PeerBenchmark {
  peerGroupKey: string;
  sampleSize: number;
  eligibleForBenchmarking: boolean;
  categoryAveragesKobo: Record<string, number>;
  updatedAt: admin.firestore.FieldValue;
}

/**
 * Converts a Firestore Timestamp to a YYYY_MM string.
 * @param {admin.firestore.Timestamp} date The timestamp to convert.
 * @return {string} The formatted year and month.
 */
function getYYYYMM(date: admin.firestore.Timestamp): string {
  const d = date.toDate();
  const year = d.getUTCFullYear();
  const month = String(d.getUTCMonth() + 1).padStart(2, "0");
  return `${year}_${month}`;
}

/**
 * Firestore trigger to calculate and update a user's spending insights.
 */
export const onTransactionWrittenForInsights = onDocumentWritten(
  "users/{userId}/transactions/{transactionId}",
  async (event) => {
    const userId = event.params.userId;
    const beforeData = event.data?.before.data() as Transaction | undefined;
    const afterData = event.data?.after.data() as Transaction | undefined;

    const db = admin.firestore();

    // Determine target months
    const affectedMonths = new Set<string>();
    if (beforeData?.transactionDate) {
      affectedMonths.add(getYYYYMM(beforeData.transactionDate));
    }
    if (afterData?.transactionDate) {
      affectedMonths.add(getYYYYMM(afterData.transactionDate));
    }

    if (affectedMonths.size === 0) {
      return;
    }

    // Fetch user profile to get peerGroupKey
    const userDocSnap = await db.collection("users").doc(userId).get();
    if (!userDocSnap.exists) {
      return;
    }
    const userData = userDocSnap.data();
    const peerGroupKey = userData?.peerGroupKey as string | undefined;

    for (const month of affectedMonths) {
      // 1. Calculate month's date range (in UTC)
      const year = parseInt(month.substring(0, 4), 10);
      const monthIndex = parseInt(month.substring(5, 7), 10) - 1; // 0-based

      const startDate = new Date(Date.UTC(year, monthIndex, 1, 0, 0, 0, 0));
      const endDate = new Date(Date.UTC(year, monthIndex + 1, 1, 0, 0, 0, 0));

      // 2. Query user's non-deleted transactions for this month
      const transactionsSnap = await db
        .collection("users")
        .doc(userId)
        .collection("transactions")
        .where("isDeleted", "==", false)
        .where(
          "transactionDate",
          ">=",
          admin.firestore.Timestamp.fromDate(startDate)
        )
        .where(
          "transactionDate",
          "<",
          admin.firestore.Timestamp.fromDate(endDate)
        )
        .get();

      let totalIncome = 0;
      let totalExpenses = 0;
      const categorySpends: Record<string, number> = {};

      transactionsSnap.docs.forEach((doc) => {
        const tx = doc.data() as Transaction;
        if (tx.type === "income") {
          totalIncome += tx.amountKobo;
        } else if (tx.type === "expense") {
          totalExpenses += tx.amountKobo;
          if (tx.category) {
            categorySpends[tx.category] =
              (categorySpends[tx.category] || 0) + tx.amountKobo;
          }
        }
      });

      // 3. Fetch peer benchmarks
      let benchmark: PeerBenchmark | undefined;
      if (peerGroupKey) {
        const benchmarkSnap = await db
          .collection("peerBenchmarks")
          .doc(`${peerGroupKey}_${month}`)
          .get();
        if (benchmarkSnap.exists) {
          benchmark = benchmarkSnap.data() as PeerBenchmark;
        }
      }

      const batch = db.batch();

      // List of all known transaction categories (from the Flutter enum)
      const categories = [
        "food",
        "transport",
        "data",
        "housing",
        "social",
        "groceries",
        "entertainment",
        "work",
        "miscellaneous",
      ];

      // 4. Evaluate category benchmark insights
      for (const category of categories) {
        const userSpend = categorySpends[category] || 0;
        const peerAverage = benchmark?.categoryAveragesKobo?.[category] ?? 0;
        const isEligible = benchmark?.eligibleForBenchmarking ?? false;

        const docRef = db
          .collection("users")
          .doc(userId)
          .collection("insights")
          .doc(category);

        let insightType: "aboveAverage" | "withinRange" | "efficient" | null =
          null;
        let title = "";
        let description = "";

        if (isEligible && peerAverage > 0) {
          const diffPercent = (userSpend - peerAverage) / peerAverage;

          // Above Average: > +25%
          if (diffPercent > 0.25) {
            insightType = "aboveAverage";
            const readableCategory =
              category.charAt(0).toUpperCase() + category.slice(1);
            title = `${readableCategory} spending is above average`;
            const excessPercent = Math.round(diffPercent * 100);
            description =
              `You spent ${excessPercent}% more on ` +
              `${category} than your peers.`;
          } else if (diffPercent >= -0.1 && diffPercent <= 0.1) {
            // Within Range: -10% to +10%
            insightType = "withinRange";
            const readableCategory =
              category.charAt(0).toUpperCase() + category.slice(1);
            title = `${readableCategory} spending is within range`;
            description =
              `Your ${category} spending is similar to ` +
              "most students.";
          } else if (diffPercent < -0.2 && userSpend > 0) {
            // Efficient: < -20% (and user spend > 0)
            insightType = "efficient";
            const readableCategory =
              category.charAt(0).toUpperCase() + category.slice(1);
            title = `${readableCategory} spending is efficient`;
            description = `You spent less on ${category} than most students.`;
          }
        }

        if (insightType) {
          batch.set(docRef, {
            month,
            title,
            description,
            type: insightType,
            category,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        } else {
          // If no insight fits, delete the document to prevent stale displays
          batch.delete(docRef);
        }
      }

      // 5. Evaluate Balance Warning insight
      const balanceWarningRef = db
        .collection("users")
        .doc(userId)
        .collection("insights")
        .doc("balance_warning");

      if (totalExpenses > totalIncome) {
        batch.set(balanceWarningRef, {
          month,
          title: "Expenses exceed income",
          description: "Your expenses exceed your income this month.",
          type: "warning",
          category: null,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      } else {
        batch.delete(balanceWarningRef);
      }

      await batch.commit();
    }
  }
);
