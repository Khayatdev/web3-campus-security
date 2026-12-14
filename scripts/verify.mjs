// Checks that every address in addresses.json is a deployed contract on Sepolia,
// and that no unknown 0x address is hardcoded in the website folders (if present).
import fs from "node:fs";
import path from "node:path";

const RPC = "https://ethereum-sepolia-rpc.publicnode.com";
const cfg = JSON.parse(fs.readFileSync("addresses.json", "utf8"));

async function rpc(method, params) {
  const r = await fetch(RPC, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }),
  });
  return (await r.json()).result;
}

// 0) network check
const chain = parseInt(await rpc("eth_chainId", []), 16);
if (chain !== cfg.chainId) throw new Error(`Wrong network: RPC is ${chain}, expected ${cfg.chainId}`);
console.log(`Network OK (chainId ${chain})`);

// 1) each address must have contract code
const known = new Set();
for (const [name, addr] of Object.entries(cfg)) {
  if (name === "chainId") continue;
  if (!/^0x[a-fA-F0-9]{40}$/.test(addr)) throw new Error(`${name}: invalid address format`);
  const code = await rpc("eth_getCode", [addr, "latest"]);
  if (!code || code === "0x") throw new Error(`${name}: NO contract code at ${addr}`);
  known.add(addr.toLowerCase());
  console.log(`OK  ${name} -> ${addr}`);
}

// 2) no unknown addresses hardcoded in website folders (only if they exist)
const walk = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e =>
  e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]);
for (const dir of ["web3", "ico", "site"]) {
  if (!fs.existsSync(dir)) continue;
  for (const f of walk(dir).filter(f => /\.(js|html|py|json)$/.test(f))) {
    for (const m of fs.readFileSync(f, "utf8").matchAll(/0x[a-fA-F0-9]{40}\b/g)) {
      if (!known.has(m[0].toLowerCase())) throw new Error(`Unknown address ${m[0]} in ${f}`);
    }
  }
  console.log(`OK  no unknown addresses in ${dir}/`);
}
console.log("All address checks passed");
