# PeerPay Design & UX System

## Overview

PeerPay is a student-focused financial tracking and peer benchmarking application.

The product is designed to help students:
- understand spending behavior
- compare spending with similar peers
- receive meaningful financial insights

The app is not designed to feel like a traditional banking app.

It should feel:
- calm
- structured
- modern
- analytical
- human

The overall experience should balance:
- Notion-style cleanliness and structure
- subtle emotional feedback inspired by Duolingo
- modern fintech clarity without corporate heaviness

---

# Core Product Philosophy

PeerPay is primarily:
1. A spending tracker
2. A peer benchmarking system

Everything in the product should reinforce one of these two ideas.

The UI should prioritize:
- clarity
- hierarchy
- readability
- meaningful feedback

Over:
- decoration
- visual complexity
- excessive animation

---

# Design Principles

## 1. Calm Interface

The UI should feel focused and distraction-free.

Avoid:
- loud colors
- excessive gradients
- heavy shadows
- cluttered layouts
- unnecessary illustrations

Use:
- whitespace
- spacing hierarchy
- typography hierarchy
- subtle surfaces

---

## 2. Data First

Financial data is the most important content.

Numbers should:
- stand out visually
- feel intentional
- be easy to scan

Use typography and spacing to create emphasis instead of relying on color.

---

## 3. Human Feedback

The app should not feel robotic.

Insights and feedback should:
- sound human
- be slightly conversational
- avoid technical jargon
- feel supportive, not judgmental

Bad:
"Above average spending detected."

Good:
"You’re spending more on food than most students in your group."

---

## 4. Minimal Color Usage

Color is used only to communicate meaning.

Accent colors should never be decorative.

Use semantic colors only for:
- positive financial behavior
- warnings
- overspending
- informational states

Most of the interface should remain monochrome.

Target ratio:
- 90% monochrome
- 10% semantic color

---

# Typography System

## Primary Font

Inter

Used for:
- all UI text
- headings
- labels
- buttons
- descriptions

### Weights

- Regular (400)
- Medium (500)
- SemiBold (600)

### Usage

400:
- body text
- descriptions
- labels

500:
- buttons
- section titles
- emphasis

600:
- page titles
- onboarding headings
- major headers

Avoid using bold or black weights.

---

## Data Font

JetBrains Mono

Used for:
- balances
- percentages
- comparisons
- key financial statistics

### Weights

- Regular (400)
- Medium (500)

Avoid bold or extra bold mono weights.

Mono font should never replace normal UI text.

---

# Typography Scale

## Display
28–32px
JetBrains Mono Medium

Used for:
- balances
- primary financial numbers

---

## Heading
22–24px
Inter SemiBold

Used for:
- onboarding titles
- screen headers

---

## Subheading
16–18px
Inter Medium

Used for:
- section titles
- card headers

---

## Body
14–15px
Inter Regular

Used for:
- descriptions
- primary content

---

## Label
12–13px
Inter Regular

Used for:
- hints
- labels
- metadata

---

# Color System 
This would follow the color system we have made from the file colors.dart
## Dark Theme

### Base

Background:
#0E0E12

Surface/Card:
#1A1A24

Primary Text:
#F5F5F7

Secondary Text:
#8E8EA0

Divider:
#2A2A35

---

## Semantic Colors

Positive:
#4ADE80

Warning:
#FBBF24

Negative:
#F87171

Neutral Info:
#60A5FA

---

# Light Theme

## Base

Background:
#FAFAFB

Surface/Card:
#FFFFFF

Primary Text:
#111113

Secondary Text:
#6E6E80

Divider:
#E6E6EF

---

## Semantic Colors

Positive:
#22C55E

Warning:
#F59E0B

Negative:
#EF4444

Neutral Info:
#3B82F6

---

# Spacing System

Use a spacing scale based on 16.

## Values

8px:
tight spacing

16px:
default spacing

24px:
section spacing

32px:
large separation

---

## Screen Padding

Default horizontal screen padding:
16px

---

# Component System

## Cards

Radius:
16px

Padding:
16–20px

Style:
- soft surfaces
- minimal borders
- subtle elevation only

---

## Buttons

Height:
48px

Radius:
12px

Horizontal Padding:
16–20px
similar to the buttons.dart etc
### Primary Button

Background:
light surface

Text:
dark

Used for:
primary actions

---

### Secondary Button

Transparent or dark surface.

Minimal styling.

---

# UX Guidelines

## Onboarding

Onboarding should:
- explain value quickly
- remain concise
- avoid long paragraphs

Flow:
1. Track spending
2. Compare with peers
3. Get insights
4. Continue to authentication

---

## Forms

Forms should:
- feel lightweight
- ask only necessary information
- explain why information is needed

Avoid overwhelming users.

---

## Insights

Insights are one of the most important UX elements.

They should:
- be concise
- be readable in seconds
- clearly explain meaning
- avoid financial jargon

---

## Dashboard Philosophy

Dashboard should prioritize:
1. Balance
2. Spending breakdown
3. Peer comparison
4. Insights

The UI should guide attention naturally through hierarchy.

---

# Motion & Interaction

Animations should be subtle.

Use:
- fades
- soft transitions
- number count animations

Avoid:
- excessive motion
- bouncing UI
- flashy transitions

The app should feel smooth and mature.

---

# Illustration Style

Illustrations should:
- feel UI-based
- minimal
- structured
- monochrome-first

Avoid:
- cartoon mascots
- playful characters
- colorful scenes

Illustrations should support the product, not distract from it.

---

# Overall Brand Feeling

PeerPay should feel like:
- a thoughtful product for students
- modern and premium
- trustworthy
- intelligent
- emotionally aware without being playful

The experience should feel:
calm, clear, and intentional.