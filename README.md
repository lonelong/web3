# Sample Hardhat Project

This project demonstrates a basic Hardhat use case. It comes with a sample contract, a test for that contract, and a Hardhat Ignition module that deploys that contract.

Try running some of the following tasks:

```shell
npx hardhat help
npx hardhat test
REPORT_GAS=true npx hardhat test
npx hardhat node
npx hardhat ignition deploy ./ignition/modules/Lock.js
```

<!-- 基础 增发和销毁  mint  burn  -->
<!-- # MyTokenModule#MyToken - 0x1Ed8F70892d02f6f5ec6208BC393fBbc97DdcD5e -->
<!-- 核心功能说明
🏦 总供应量管理

totalSupply: 追踪代币总供应量
💸 转账功能
transfer(): 基础转账功能
transferFrom(): 代理转账（使用授权额度）
batchTransfer(): 批量转账功能
🔐 授权机制
approve(): 授权指定数量给其他地址使用
increaseAllowance(): 增加授权额度
decreaseAllowance(): 减少授权额度
allowance 映射记录授权关系
🪙 增发/销毁功能
mint(): 增发代币（仅所有者）
burn(): 销毁自己的代币
burnFrom(): 销毁指定地址的代币（仅所有者） -->
<!-- MoYuTokenModule#MoYuToken - 0x6DCBD270183f49f50e459c943B4Cbf0E8AE1B99f -->
<!-- 兑换 -->
<!-- TokenSwapModule#TokenSwap - 0x49829eDC700AA22634C63334B4c10bc0286c41f6 -->

<!-- 课程管理 -->
<!-- CoursePlatform#CoursePlatform - 0xA1056eaEb45690215C43EE2844B9Ab97C2d32615 -->
