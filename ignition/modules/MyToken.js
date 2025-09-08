const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

module.exports = buildModule("MyTokenModule", (m) => {
    // 部署参数
    // const parapms = {
    //     name: "YiDeng",
    //     symbol: "YD",
    //     initialSupply: 1000000
    // }
    const name = m.getParameter("name", "YiDeng");
    const symbol = m.getParameter("symbol", "YD");
    const initialSupply = m.getParameter("initialSupply", 1000000);

    // 部署合约
    const token = m.contract("MyToken", [name, symbol, initialSupply]);

    // 导出合约实例，供测试或其他模块使用
    return { token };
});

