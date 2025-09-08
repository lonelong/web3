const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

module.exports = buildModule("TokenSwapModule", (m) => {
    // 部署合约
    const token = m.contract("TokenSwap", [process.env.TOKEN_CONTRACT_ADDRESS]);

    // 导出合约实例，供测试或其他模块使用
    return { token };
});

