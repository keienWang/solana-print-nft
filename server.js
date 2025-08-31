import express from "express";

import { Keypair,  PublicKey } from "@solana/web3.js";


import { createUmi } from "@metaplex-foundation/umi-bundle-defaults";
import { generateSigner, signerIdentity } from "@metaplex-foundation/umi";
import {
  mplTokenMetadata, 
  fetchMasterEditionFromSeeds,
  printV1,
  TokenStandard,
} from "@metaplex-foundation/mpl-token-metadata";
import { createSignerFromKeypair } from "@metaplex-foundation/umi";
import { readFileSync } from "fs";


const app = express();
// ✅ 解析 JSON
app.use(express.json());

// 读取 Master NFT 钱包
const umi = createUmi('https://api.devnet.solana.com')
  
  // 2) 使用本地私钥
  const userKeypair = Keypair.fromSecretKey(
    Buffer.from(JSON.parse(readFileSync('./nftPriv.json', 'utf-8')))
  )
  const userWallet = umi.eddsa.createKeypairFromSecretKey(userKeypair.secretKey)
  const userWalletSigner = createSignerFromKeypair(umi, userWallet)
  
  // 3) 配置 UMI 身份与元数据插件
  umi.use(signerIdentity(userWalletSigner)).use(mplTokenMetadata())
  

// ===== 健康检查路由 =====
app.get("/health", (req, res) => {
  res.status(200).json({ 
    status: "healthy", 
    timestamp: new Date().toISOString(),
    service: "solana-print-server"
  });
});

// ===== 路由：/print =====
app.post("/print", async (req, res) => {
  try {
    const { userAddress, masterMint } = req.body;
    if (!userAddress || !masterMint) {
      return res.status(400).json({ error: "缺少参数 userAddress/masterMint" });
    }

    const userPubkey = new PublicKey(userAddress);
    const masterMintPubkey = new PublicKey(masterMint);



    // 获取 Master Edition
    const masterEdition = await fetchMasterEditionFromSeeds(umi, {
      mint: masterMintPubkey,
    });

    // 生成新的 edition mint
    const editionMint = generateSigner(umi);
    console.log("editionMint:", editionMint.publicKey);


// 1️⃣ 调用 printV1 并发送交易
const txSig = await printV1(umi, {
    masterTokenAccountOwner: userWallet.publicKey,    
    masterEditionMint: masterMintPubkey,
    editionMint,
    editionTokenAccountOwner: userPubkey,
    editionNumber: masterEdition.supply + 1n,
    tokenStandard: TokenStandard.NonFungible,
  }).sendAndConfirm(umi);
  
  // 2️⃣ 打印信息
  console.log("✅ NFT edition minted:", editionMint);
//   console.log("Transaction signature:", txSig.signature.toBase58());
  
  // 3️⃣ 返回给前端
  res.json({
    success: true,
    // txSig: txSig.signature.toBase58(), // 交易签名
    editionMint: editionMint.publicKey, // 新 edition mint 地址
  });

  } catch (e) {
    console.error(e);
    res.status(500).json({ error: e.message });
  }
});

// ===== 启动服务 =====
app.listen(3000, () => {
  console.log("🚀 Print server running at http://localhost:3000");
});



