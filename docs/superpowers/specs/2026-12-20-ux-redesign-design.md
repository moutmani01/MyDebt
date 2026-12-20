# Tabs UX redesign (phone + PC) — short design

**Why.** The owner still gets confused between the two transaction types, and the app
is a phone screen stretched onto a PC. Goal: clear on both, still tiny and instant.

**Approaches.** A) redesign the screens in place, same vanilla JS, no new deps (picked:
same result on screen for half the work). B) split app.js into modules first (cleaner
code, no visible gain). C) adopt a framework (rejected: adds a build step and weight).

**Goals**
- One colour language everywhere: orange ↑ "I paid" (debit), green ↓ "I got paid"
  (credit). Every transaction row says which one it is. Balances keep their own rule:
  green = they owe you, red = you owe them.
- PC (≥ 900px): left sidebar (brand, Home, Contacts, Add contact, Sign out), contacts
  list and the selected contact side by side, centred dialogs instead of bottom sheets.
- Phone: bottom nav with clear SVG icons; "+" adds a transaction on a contact page and a
  contact elsewhere. Back link gets a proper top bar. Export/Import go into one "More"
  menu-row so the page stays clean.
- Feedback: Save/Delete buttons show "Saving…" and are disabled until done (no duplicate
  entries); changes appear immediately from the server reply instead of a full reload.
- Sign-out asks for confirmation and is labelled.
- Amounts always show 2 decimals; stats show what they say ("Transactions").

**Non-goals.** Security fixes (another branch owns them), new features, DB changes.
**Anti-goals.** No framework, no build step, no new runtime dependency, no slower load.

**Left to the builder.** Exact spacing, icon drawings, breakpoint tuning.
