/// Tetes — a celengan (piggy bank) your agent fills by the droplet.
///
/// Model: the owner pre-funds a `pool`. One named `agent` may move at most
/// `cap_per_day` octas per UTC day from the pool into locked `saved`.
/// The agent can never withdraw, raise its own cap, or touch funds outside
/// the pool. The owner can pause the agent instantly (kill switch), change
/// the cap/agent, and harvest `saved` at any time. Every drip emits an
/// event, so the receipt chain is public and auditable.
module tetes::celengan {
    use std::signer;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::coin::{Self, Coin};
    use aptos_framework::event;
    use aptos_framework::timestamp;

    const E_VAULT_EXISTS: u64 = 1;
    const E_NO_VAULT: u64 = 2;
    const E_NOT_AGENT: u64 = 3;
    const E_OVER_CAP: u64 = 4;
    const E_POOL_TOO_SMALL: u64 = 5;
    const E_PAUSED: u64 = 6;
    const E_ZERO_AMOUNT: u64 = 7;
    const E_ZERO_CAP: u64 = 8;

    const SECONDS_PER_DAY: u64 = 86400;

    struct Vault has key {
        agent: address,
        cap_per_day: u64,
        dripped_today: u64,
        last_day: u64,
        streak: u64,
        last_drip_day: u64,
        total_dripped: u64,
        paused: bool,
        pool: Coin<AptosCoin>,
        saved: Coin<AptosCoin>,
    }

    #[event]
    struct Dripped has drop, store {
        owner: address,
        amount: u64,
        streak: u64,
        total_dripped: u64,
        day: u64,
    }

    #[event]
    struct Harvested has drop, store {
        owner: address,
        amount: u64,
        total_dripped: u64,
    }

    fun today(): u64 {
        timestamp::now_seconds() / SECONDS_PER_DAY
    }

    /// Create the vault and name the one agent allowed to drip into it.
    public entry fun init_vault(owner: &signer, agent: address, cap_per_day: u64) {
        let owner_addr = signer::address_of(owner);
        assert!(!exists<Vault>(owner_addr), E_VAULT_EXISTS);
        assert!(cap_per_day > 0, E_ZERO_CAP);
        if (!coin::is_account_registered<AptosCoin>(owner_addr)) {
            coin::register<AptosCoin>(owner);
        };
        move_to(owner, Vault {
            agent,
            cap_per_day,
            dripped_today: 0,
            last_day: today(),
            streak: 0,
            last_drip_day: 0,
            total_dripped: 0,
            paused: false,
            pool: coin::zero<AptosCoin>(),
            saved: coin::zero<AptosCoin>(),
        });
    }

    /// Owner tops up the pool the agent may drip from. This is the hard
    /// blast-radius limit: the agent can never reach beyond the pool.
    public entry fun deposit(owner: &signer, amount: u64) acquires Vault {
        assert!(amount > 0, E_ZERO_AMOUNT);
        let owner_addr = signer::address_of(owner);
        assert!(exists<Vault>(owner_addr), E_NO_VAULT);
        let coins = coin::withdraw<AptosCoin>(owner, amount);
        let vault = borrow_global_mut<Vault>(owner_addr);
        coin::merge(&mut vault.pool, coins);
    }

    /// The agent drips one round-up into savings. Enforces, in order:
    /// caller is the named agent, not paused, daily cap, pool balance.
    public entry fun drip(agent: &signer, owner: address, amount: u64) acquires Vault {
        assert!(amount > 0, E_ZERO_AMOUNT);
        assert!(exists<Vault>(owner), E_NO_VAULT);
        let vault = borrow_global_mut<Vault>(owner);
        assert!(signer::address_of(agent) == vault.agent, E_NOT_AGENT);
        assert!(!vault.paused, E_PAUSED);

        let day = today();
        if (day != vault.last_day) {
            vault.last_day = day;
            vault.dripped_today = 0;
        };
        assert!(vault.dripped_today + amount <= vault.cap_per_day, E_OVER_CAP);
        assert!(amount <= coin::value(&vault.pool), E_POOL_TOO_SMALL);

        let coins = coin::extract(&mut vault.pool, amount);
        coin::merge(&mut vault.saved, coins);
        vault.dripped_today = vault.dripped_today + amount;
        vault.total_dripped = vault.total_dripped + amount;

        if (vault.last_drip_day == day) {
            // same-day drip: streak unchanged
        } else if (vault.last_drip_day + 1 == day && vault.streak > 0) {
            vault.streak = vault.streak + 1;
        } else {
            vault.streak = 1;
        };
        vault.last_drip_day = day;

        event::emit(Dripped {
            owner,
            amount,
            streak: vault.streak,
            total_dripped: vault.total_dripped,
            day,
        });
    }

    /// Owner takes everything saved back. The agent has no harvest path.
    public entry fun harvest(owner: &signer) acquires Vault {
        let owner_addr = signer::address_of(owner);
        assert!(exists<Vault>(owner_addr), E_NO_VAULT);
        let vault = borrow_global_mut<Vault>(owner_addr);
        let amount = coin::value(&vault.saved);
        assert!(amount > 0, E_ZERO_AMOUNT);
        let coins = coin::extract_all(&mut vault.saved);
        let total = vault.total_dripped;
        coin::deposit(owner_addr, coins);
        event::emit(Harvested { owner: owner_addr, amount, total_dripped: total });
    }

    /// Owner kill switch: pause/unpause the agent instantly.
    public entry fun set_paused(owner: &signer, paused: bool) acquires Vault {
        let owner_addr = signer::address_of(owner);
        assert!(exists<Vault>(owner_addr), E_NO_VAULT);
        borrow_global_mut<Vault>(owner_addr).paused = paused;
    }

    public entry fun set_cap(owner: &signer, cap_per_day: u64) acquires Vault {
        assert!(cap_per_day > 0, E_ZERO_CAP);
        let owner_addr = signer::address_of(owner);
        assert!(exists<Vault>(owner_addr), E_NO_VAULT);
        borrow_global_mut<Vault>(owner_addr).cap_per_day = cap_per_day;
    }

    public entry fun set_agent(owner: &signer, agent: address) acquires Vault {
        let owner_addr = signer::address_of(owner);
        assert!(exists<Vault>(owner_addr), E_NO_VAULT);
        borrow_global_mut<Vault>(owner_addr).agent = agent;
    }

    #[view]
    public fun vault_state(owner: address): (u64, u64, u64, u64, u64, u64, bool) acquires Vault {
        assert!(exists<Vault>(owner), E_NO_VAULT);
        let v = borrow_global<Vault>(owner);
        (
            coin::value(&v.pool),
            coin::value(&v.saved),
            v.cap_per_day,
            v.dripped_today,
            v.streak,
            v.total_dripped,
            v.paused,
        )
    }

    #[view]
    public fun has_vault(owner: address): bool {
        exists<Vault>(owner)
    }
}
