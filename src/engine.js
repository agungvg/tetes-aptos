// Tetes engine — pure JS mirror of move/sources/celengan.move rules.
// The web game runs this exact logic in guest mode; on Aptos the Move
// module enforces the same invariants (cap, pool, pause, streak).

export const OCTAS_PER_APT = 100_000_000;

export function roundUpDrip(spendOctas, stepOctas) {
  if (!Number.isInteger(spendOctas) || spendOctas < 0) throw new Error("spend must be a non-negative integer");
  if (!Number.isInteger(stepOctas) || stepOctas <= 0) throw new Error("step must be a positive integer");
  const rem = spendOctas % stepOctas;
  return rem === 0 ? stepOctas : stepOctas - rem; // always drip at least one step
}

export function createVault({ capPerDay, pool = 0 }) {
  if (!Number.isInteger(capPerDay) || capPerDay <= 0) throw new Error("cap must be positive");
  return {
    capPerDay, pool, saved: 0, drippedToday: 0, lastDay: null,
    streak: 0, lastDripDay: null, totalDripped: 0, paused: false, receipts: [],
  };
}

export function deposit(vault, amount) {
  if (!Number.isInteger(amount) || amount <= 0) throw new Error("ZERO_AMOUNT");
  vault.pool += amount;
  return vault;
}

// Returns {ok:true, receipt} or {ok:false, code} mirroring Move abort codes.
export function drip(vault, amount, day) {
  if (!Number.isInteger(amount) || amount <= 0) return { ok: false, code: "E_ZERO_AMOUNT" };
  if (vault.paused) return { ok: false, code: "E_PAUSED" };
  if (vault.lastDay !== day) { vault.lastDay = day; vault.drippedToday = 0; }
  if (vault.drippedToday + amount > vault.capPerDay) return { ok: false, code: "E_OVER_CAP" };
  if (amount > vault.pool) return { ok: false, code: "E_POOL_TOO_SMALL" };
  vault.pool -= amount;
  vault.saved += amount;
  vault.drippedToday += amount;
  vault.totalDripped += amount;
  if (vault.lastDripDay === day) { /* same day */ }
  else if (vault.lastDripDay !== null && vault.lastDripDay + 1 === day && vault.streak > 0) vault.streak += 1;
  else vault.streak = 1;
  vault.lastDripDay = day;
  const receipt = { amount, day, streak: vault.streak, totalDripped: vault.totalDripped, saved: vault.saved };
  vault.receipts.push(receipt);
  return { ok: true, receipt };
}

export function harvest(vault) {
  if (vault.saved <= 0) return { ok: false, code: "E_ZERO_AMOUNT" };
  const amount = vault.saved;
  vault.saved = 0;
  return { ok: true, amount, totalDripped: vault.totalDripped };
}

export function gardenStage(savedOctas) {
  const apt = savedOctas / OCTAS_PER_APT;
  if (apt >= 5) return { stage: 5, name: "Pohon Panen", emoji: "🌳" };
  if (apt >= 2) return { stage: 4, name: "Rumpun Subur", emoji: "🌿" };
  if (apt >= 0.5) return { stage: 3, name: "Tunas Kuat", emoji: "🌱" };
  if (apt >= 0.1) return { stage: 2, name: "Kecambah", emoji: "🌱" };
  if (apt > 0) return { stage: 1, name: "Biji Basah", emoji: "💧" };
  return { stage: 0, name: "Tanah Kering", emoji: "🟤" };
}

export function fmtApt(octas) {
  return (octas / OCTAS_PER_APT).toFixed(4).replace(/0+$/, "").replace(/\.$/, ".0") + " APT";
}
