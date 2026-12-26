#[test_only]
module tetes::celengan_tests {
    use std::signer;
    use aptos_framework::account;
    use aptos_framework::aptos_coin::{Self, AptosCoin};
    use aptos_framework::coin;
    use aptos_framework::timestamp;
    use tetes::celengan;

    const OWNER: address = @0xA11CE;
    const AGENT: address = @0xA6E17;
    const STRANGER: address = @0xBAD;

    fun setup(aptos_framework: &signer, owner: &signer, fund: u64) {
        timestamp::set_time_has_started_for_testing(aptos_framework);
        timestamp::update_global_time_for_test_secs(1_700_000_000);
        let (_burn, mint_cap) = aptos_coin::initialize_for_test(aptos_framework);
        account::create_account_for_test(OWNER);
        account::create_account_for_test(AGENT);
        account::create_account_for_test(STRANGER);
        coin::register<AptosCoin>(owner);
        coin::deposit(OWNER, coin::mint<AptosCoin>(fund, &mint_cap));
        coin::destroy_mint_cap(mint_cap);
        coin::destroy_burn_cap(_burn);
    }

    #[test(aptos_framework = @aptos_framework, owner = @0xA11CE, agent = @0xA6E17)]
    fun drip_within_cap_and_harvest(aptos_framework: signer, owner: signer, agent: signer) {
        setup(&aptos_framework, &owner, 1_000_000);
        celengan::init_vault(&owner, AGENT, 100_000);
        celengan::deposit(&owner, 500_000);
        celengan::drip(&agent, OWNER, 40_000);
        celengan::drip(&agent, OWNER, 60_000);
        let (pool, saved, cap, today, streak, total, paused) = celengan::vault_state(OWNER);
        assert!(pool == 400_000, 1);
        assert!(saved == 100_000, 2);
        assert!(cap == 100_000 && today == 100_000, 3);
        assert!(streak == 1 && total == 100_000 && !paused, 4);
        let before = coin::balance<AptosCoin>(OWNER);
        celengan::harvest(&owner);
        assert!(coin::balance<AptosCoin>(OWNER) == before + 100_000, 5);
        let (_, saved2, _, _, _, _, _) = celengan::vault_state(OWNER);
        assert!(saved2 == 0, 6);
        let _ = signer::address_of(&agent);
    }

    #[test(aptos_framework = @aptos_framework, owner = @0xA11CE, agent = @0xA6E17)]
    #[expected_failure(abort_code = 4, location = tetes::celengan)]
    fun drip_over_cap_aborts(aptos_framework: signer, owner: signer, agent: signer) {
        setup(&aptos_framework, &owner, 1_000_000);
        celengan::init_vault(&owner, AGENT, 50_000);
        celengan::deposit(&owner, 500_000);
        celengan::drip(&agent, OWNER, 50_001);
    }

    #[test(aptos_framework = @aptos_framework, owner = @0xA11CE, stranger = @0xBAD)]
    #[expected_failure(abort_code = 3, location = tetes::celengan)]
    fun stranger_cannot_drip(aptos_framework: signer, owner: signer, stranger: signer) {
        setup(&aptos_framework, &owner, 1_000_000);
        celengan::init_vault(&owner, AGENT, 50_000);
        celengan::deposit(&owner, 500_000);
        celengan::drip(&stranger, OWNER, 1_000);
    }

    #[test(aptos_framework = @aptos_framework, owner = @0xA11CE, agent = @0xA6E17)]
    #[expected_failure(abort_code = 6, location = tetes::celengan)]
    fun paused_agent_cannot_drip(aptos_framework: signer, owner: signer, agent: signer) {
        setup(&aptos_framework, &owner, 1_000_000);
        celengan::init_vault(&owner, AGENT, 50_000);
        celengan::deposit(&owner, 500_000);
        celengan::set_paused(&owner, true);
        celengan::drip(&agent, OWNER, 1_000);
    }

    #[test(aptos_framework = @aptos_framework, owner = @0xA11CE, agent = @0xA6E17)]
    fun streak_grows_next_day_and_cap_resets(
        aptos_framework: signer, owner: signer, agent: signer
    ) {
        setup(&aptos_framework, &owner, 1_000_000);
        celengan::init_vault(&owner, AGENT, 50_000);
        celengan::deposit(&owner, 500_000);
        celengan::drip(&agent, OWNER, 50_000);
        // next UTC day: cap window resets, streak increments
        timestamp::update_global_time_for_test_secs(1_700_000_000 + 86400);
        celengan::drip(&agent, OWNER, 50_000);
        let (_, saved, _, today, streak, total, _) = celengan::vault_state(OWNER);
        assert!(saved == 100_000 && today == 50_000, 1);
        assert!(streak == 2 && total == 100_000, 2);
    }

    #[test(aptos_framework = @aptos_framework, owner = @0xA11CE, agent = @0xA6E17)]
    #[expected_failure(abort_code = 5, location = tetes::celengan)]
    fun drip_beyond_pool_aborts(aptos_framework: signer, owner: signer, agent: signer) {
        setup(&aptos_framework, &owner, 1_000_000);
        celengan::init_vault(&owner, AGENT, 500_000);
        celengan::deposit(&owner, 10_000);
        celengan::drip(&agent, OWNER, 10_001);
    }
}
