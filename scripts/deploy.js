// scripts/deploy.js
const { ethers } = require("hardhat");

async function main() {
    // 配置代币参数
    const name = "YiDeng";       // 代币名称
    const symbol = "YD";         // 代币符号
    const initialSupply = 1000000; // 初始发行量（1,000,000）

    // 获取合约工厂
    const MyToken = await ethers.getContractFactory("MyToken");

    // 部署合约
    const token = await MyToken.deploy(name, symbol, initialSupply);

    // 等待部署完成
    await token.waitForDeployment();

    console.log(`✅ MyToken 部署成功！`);
    console.log(`📜 合约地址: ${token.target}`);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
