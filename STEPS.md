# Contract security with GitHub Actions - step by step

## A. Create the repo (5 min)
1. Go to github.com -> New repository -> name it `web3-campus-security` -> Public (free Actions minutes) -> Create.
2. Unzip this kit on your PC.
3. Copy your 3 .sol files from Remix into the `contracts/` folder. Delete `PUT_YOUR_CONTRACTS_HERE.txt`.
4. Open `.github/workflows/security.yml` and set SOLC_VERSION to match the
   `pragma solidity` line of your contracts (e.g. pragma ^0.8.20 -> keep 0.8.26).
5. Upload everything to the repo: "Add file -> Upload files" (drag the whole folder content,
   including the hidden `.github` folder), then "Commit changes".
   (Tip: if drag & drop skips `.github`, create the file in the GitHub web editor:
   Add file -> Create new file -> type `.github/workflows/security.yml` -> paste.)

## B. Watch it run (2 min)
6. Open the **Actions** tab. A run called "Contract Security" starts automatically.
7. Wait for 3 jobs: 1 Compile, 2 Slither, 3 Check addresses. All green = secured.

## C. Protect the main branch (1 min)
8. Settings -> Branches -> Add branch protection rule -> Branch name `main`.
9. Tick "Require status checks to pass before merging" and select the 3 jobs.
   Tick "Do not allow force pushes" (default).

## D. The live demo for your teacher (5 min)
10. Show the green checks (Actions tab).
11. Add the insecure file: copy `demo/BadAuth.sol` into `contracts/` (on GitHub: Add file -> Upload files). Commit.
12. Show the Slither job turning RED and click it: it reports the `tx.origin` problem.
13. Delete `contracts/BadAuth.sol`, commit, show everything GREEN again.
14. Show `addresses.json` + the "Check deployed addresses" job: proves the 3 Sepolia
    addresses are real deployed contracts.

## E. Bonus (optional)
15. On Sepolia Etherscan, open each contract -> Contract -> "Verify and Publish" and paste the source.

## Troubleshooting
- Compile job fails with "File import callback not supported" -> your contract has `import "@openzeppelin/..."`. Tell Claude, a Hardhat version is needed.
- Compile job fails on pragma -> change SOLC_VERSION in security.yml.
- Slither finds issues in your real contracts -> read the message; for a quick demo you can lower
  `fail-on: medium` to `fail-on: high`.
- Address job fails with a network error -> re-run the job (public RPC can be rate-limited).
