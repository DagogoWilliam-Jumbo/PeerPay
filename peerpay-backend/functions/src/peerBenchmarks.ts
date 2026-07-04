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

interface PeerBenchmarkAggregate {
  totalsKobo: Record<string, number>;
  userExpenseCounts: Record<string, number>;
  activeUsers: number;
  month: string;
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

export const onTransactionWrittenForBenchmarks = onDocumentWritten(
  "users/{userId}/transactions/{transactionId}",
  async (event) => {
    const userId = event.params.userId;
    const beforeData = event.data?.before.data() as Transaction | undefined;
    const afterData = event.data?.after.data() as Transaction | undefined;

    const db = admin.firestore();

    const oldStateValid =
      beforeData &&
      beforeData.type === "expense" &&
      beforeData.category &&
      !beforeData.isDeleted;

    const newStateValid =
      afterData &&
      afterData.type === "expense" &&
      afterData.category &&
      !afterData.isDeleted;

    if (!oldStateValid && !newStateValid) {
      // Nothing to do if neither old nor new states are valid expenses
      return;
    }

    let oldYYYYMM: string | undefined;
    let newYYYYMM: string | undefined;

    if (beforeData?.transactionDate) {
      oldYYYYMM = getYYYYMM(beforeData.transactionDate);
    }
    if (afterData?.transactionDate) {
      newYYYYMM = getYYYYMM(afterData.transactionDate);
    }

    await db.runTransaction(async (transaction) => {
      const refsToGet = new Map<string, admin.firestore.DocumentReference>();

      const oldDocId =
        oldStateValid && oldYYYYMM && beforeData?.peerGroupKey ?
          `${beforeData.peerGroupKey}_${oldYYYYMM}` :
          null;
      const newDocId =
        newStateValid && newYYYYMM && afterData?.peerGroupKey ?
          `${afterData.peerGroupKey}_${newYYYYMM}` :
          null;

      if (oldDocId) {
        refsToGet.set(
          oldDocId,
          db.collection("peerBenchmarkAggregates").doc(oldDocId)
        );
      }
      if (newDocId) {
        refsToGet.set(
          newDocId,
          db.collection("peerBenchmarkAggregates").doc(newDocId)
        );
      }

      if (refsToGet.size === 0) return;

      const docSnaps = new Map<string, admin.firestore.DocumentSnapshot>();
      for (const [docId, ref] of refsToGet.entries()) {
        docSnaps.set(docId, await transaction.get(ref));
      }

      const aggregateDataMap = new Map<string, PeerBenchmarkAggregate>();

      for (const [docId, snap] of docSnaps.entries()) {
        let data: PeerBenchmarkAggregate;
        if (snap.exists) {
          data = snap.data() as PeerBenchmarkAggregate;
          data.totalsKobo = data.totalsKobo || {};
          data.userExpenseCounts = data.userExpenseCounts || {};
          data.activeUsers = data.activeUsers || 0;
        } else {
          data = {
            totalsKobo: {},
            userExpenseCounts: {},
            activeUsers: 0,
            month: docId.slice(-7), // extract YYYY_MM which is the last 7 chars
          };
        }
        aggregateDataMap.set(docId, data);
      }

      // Step 2: Decrement Old State
      if (oldDocId && oldStateValid && beforeData?.category) {
        const data = aggregateDataMap.get(oldDocId) as PeerBenchmarkAggregate;
        data.totalsKobo[beforeData.category] =
          (data.totalsKobo[beforeData.category] || 0) - beforeData.amountKobo;

        if (data.totalsKobo[beforeData.category] <= 0) {
          delete data.totalsKobo[beforeData.category];
        }

        data.userExpenseCounts[userId] =
          (data.userExpenseCounts[userId] || 0) - 1;

        if (data.userExpenseCounts[userId] <= 0) {
          data.activeUsers = Math.max(0, data.activeUsers - 1);
          delete data.userExpenseCounts[userId];
        }
      }

      // Step 3: Increment New State
      if (newDocId && newStateValid && afterData?.category) {
        const data = aggregateDataMap.get(newDocId) as PeerBenchmarkAggregate;
        data.totalsKobo[afterData.category] =
          (data.totalsKobo[afterData.category] || 0) + afterData.amountKobo;

        const prevCount = data.userExpenseCounts[userId] || 0;
        data.userExpenseCounts[userId] = prevCount + 1;

        if (prevCount === 0) {
          data.activeUsers += 1;
        }
      }

      // Step 4 & 5: Save aggregates and update UI docs
      for (const [docId, ref] of refsToGet.entries()) {
        const data = aggregateDataMap.get(docId) as PeerBenchmarkAggregate;
        transaction.set(ref, data);

        const sampleSize = data.activeUsers;
        const categoryAveragesKobo: Record<string, number> = {};

        if (sampleSize > 0) {
          for (const [category, total] of Object.entries(data.totalsKobo)) {
            categoryAveragesKobo[category] = Math.round(total / sampleSize);
          }
        }

        const peerGroupKey = docId.substring(0, docId.length - 8);

        const uiDocRef = db.collection("peerBenchmarks").doc(docId);
        const uiDocData: PeerBenchmark = {
          peerGroupKey,
          sampleSize,
          eligibleForBenchmarking: sampleSize >= 10,
          categoryAveragesKobo,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        };

        transaction.set(uiDocRef, uiDocData);
      }
    });
  }
);
