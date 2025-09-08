// // ignition/modules/FundSwap.ts
// const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

// export default buildModule("FundSwap", (m) => {
//   // 需要传入部署时的 Token 地址和 TokenSwap 地址
//   const tokenAddress = m.getParameter("tokenAddress");
//   const swapAddress = m.getParameter("swapAddress");

//   // 要补充的数量（例如 1000 MTY，注意要乘上 10 ** decimals）
//   const amount = m.getParameter("amount");

//   // 加载合约实例
//   const token = m.contractAt("MoYuToken", tokenAddress);
//   const swap = m.contractAt("TokenSwap", swapAddress);

//   // 先批准 TokenSwap 合约支配 MTY
//   const approveTx = m.call(token, "approve", [swapAddress, amount]);

//   // 然后调用 depositTokens
//   m.call(swap, "depositTokens", [amount], { after: [approveTx] });

//   return { token, swap };
// });
