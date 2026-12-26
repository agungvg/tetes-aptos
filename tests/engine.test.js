import { test } from "node:test";
import assert from "node:assert/strict";
import { roundUpDrip, createVault, deposit, drip, harvest, gardenStage } from "../src/engine.js";

test("round-up always drips, exact multiples drip one full step", () => {
  assert.equal(roundUpDrip(185_000, 100_000), 15_000);
  assert.equal(roundUpDrip(200_000, 100_000), 100_000);
  assert.equal(roundUpDrip(1, 100_000), 99_999);
});

test("drip within cap moves pool -> saved and writes receipt", () => {
  const v = createVault({ capPerDay: 100_000, pool: 500_000 });
  const r = drip(v, 40_000, 20000);
  assert.equal(r.ok, true);
  assert.equal(v.pool, 460_000);
  assert.equal(v.saved, 40_000);
  assert.equal(v.receipts.length, 1);
  assert.equal(r.receipt.streak, 1);
});

test("over-cap drip is rejected like Move E_OVER_CAP", () => {
  const v = createVault({ capPerDay: 50_000, pool: 500_000 });
  assert.equal(drip(v, 50_001, 20000).code, "E_OVER_CAP");
  assert.equal(v.saved, 0);
});

test("paused agent cannot drip (kill switch)", () => {
  const v = createVault({ capPerDay: 50_000, pool: 500_000 });
  v.paused = true;
  assert.equal(drip(v, 1_000, 20000).code, "E_PAUSED");
});

test("drip beyond pool is rejected", () => {
  const v = createVault({ capPerDay: 500_000, pool: 10_000 });
  assert.equal(drip(v, 10_001, 20000).code, "E_POOL_TOO_SMALL");
});

test("cap resets next day and streak grows; gap resets streak", () => {
  const v = createVault({ capPerDay: 50_000, pool: 500_000 });
  drip(v, 50_000, 20000);
  drip(v, 50_000, 20001);
  assert.equal(v.streak, 2);
  assert.equal(v.drippedToday, 50_000);
  drip(v, 10_000, 20005); // 4-day gap
  assert.equal(v.streak, 1);
});

test("harvest returns all saved, second harvest rejected", () => {
  const v = createVault({ capPerDay: 100_000, pool: 0 });
  deposit(v, 300_000);
  drip(v, 80_000, 20000);
  assert.deepEqual(harvest(v), { ok: true, amount: 80_000, totalDripped: 80_000 });
  assert.equal(harvest(v).ok, false);
});

test("garden stage grows with savings", () => {
  assert.equal(gardenStage(0).stage, 0);
  assert.equal(gardenStage(10_000_000).stage, 2);
  assert.equal(gardenStage(600_000_000).stage, 5);
});
