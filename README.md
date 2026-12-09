# testnet-token

Fil Forge Test Token (FFTT) is a 6-decimal ERC-20 token for the Filecoin Calibration testnet. We use
it for Fil Forge non-prod deployments as a replacement for axlUSDC, because axlUSDC is not actively
bridged to calibnet. FFTT matches axlUSDC on 6 decimals and EIP-2612 `permit`, so payer wallets can
fund Filecoin Pay with either `deposit` or `depositWithPermit`.

FFTT has no value. Anyone can mint up to 10,000 FFTT per call. The contract has no owner, no admin
and no upgrade path.

## Deployment

| Network                       | Address                                                                                                                                |
| ----------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| Filecoin Calibration (314159) | [`0xCaBab4e06A411c374d7BCFC8DF0f84D87f5c0d13`](https://filecoin-testnet.blockscout.com/address/0xCaBab4e06A411c374d7BCFC8DF0f84D87f5c0d13) |

## Fund a wallet

Mint 10,000 FFTT (the per-call maximum, `10000000000` in base units) to any address:

```bash
cast send 0xCaBab4e06A411c374d7BCFC8DF0f84D87f5c0d13 "mint(address,uint256)" <PAYER_ADDRESS> 10000000000 --rpc-url https://api.calibration.node.glif.io/rpc/v1 --account <KEYSTORE_ACCOUNT>
```

Any Calibration account with a little tFIL for gas can send this transaction. Get tFIL from the Calibration faucet.

## Development

Requires [Foundry](https://getfoundry.sh). Dependencies are git submodules:

```bash
git submodule update --init --recursive
```

```bash
forge build
```

```bash
forge test
```

The contract compiles for the `cancun` EVM version. Filecoin's EVM supports PUSH0, MCOPY and TSTORE ([FIP-0054](https://fips.filecoin.io/FIPS/fip-0054.html), [FIP-0094](https://github.com/filecoin-project/FIPs/blob/master/FIPS/fip-0094.md), [FIP-0097](https://github.com/filecoin-project/FIPs/blob/master/FIPS/fip-0097.md)), and OpenZeppelin's `ERC20Permit` uses MCOPY. OpenZeppelin is pinned to v5.7.0. v5.8 targets the Osaka EVM version, which Filecoin has not been confirmed to support.

## Deploy

Create a throwaway deployer account. `cast` generates the key and writes it straight into an
encrypted Foundry keystore, so the key never appears on screen. It prints only the address:

```bash
cast wallet new ~/.foundry/keystores fftt-deployer
```

Fund that address with tFIL from a Calibration faucet such as
https://faucet.calibnet.chainsafe-fil.io. The deployer has no privileges after deployment. To print
the address again:

```bash
cast wallet address --account fftt-deployer
```

Deploy:

```bash
forge script script/Deploy.s.sol --rpc-url calibration --account fftt-deployer --broadcast --skip-simulation
```

An unfunded deployer fails with `gas required exceeds allowance (0)`. Foundry also warns that
EIP-3855 is not supported on chain 314159; ignore it, Filecoin's EVM supports PUSH0 since FIP-0054.
The script records the deployment in `broadcast/Deploy.s.sol/314159/run-latest.json`. Commit that
file and update the address table above.

Verify the source on Sourcify and Blockscout:

```bash
forge verify-contract 0xCaBab4e06A411c374d7BCFC8DF0f84D87f5c0d13 src/FilForgeTestToken.sol:FilForgeTestToken --chain 314159 --verifier sourcify
```

```bash
forge verify-contract 0xCaBab4e06A411c374d7BCFC8DF0f84D87f5c0d13 src/FilForgeTestToken.sol:FilForgeTestToken --chain 314159 --verifier blockscout --verifier-url https://filecoin-testnet.blockscout.com/api/
```
