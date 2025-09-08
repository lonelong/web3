const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MyToken", function () {
    let Token, token, owner, addr1, addr2;

    beforeEach(async function () {
        [owner, addr1, addr2] = await ethers.getSigners();

        Token = await ethers.getContractFactory("MyToken");
        token = await Token.deploy("MyToken", "MTK", 1000); // 初始 1000
        await token.waitForDeployment();
    });

    it("部署后应该有正确的名字和符号", async function () {
        expect(await token.name()).to.equal("MyToken");
        expect(await token.symbol()).to.equal("MTK");
    });

    it("部署者应该持有初始供应量", async function () {
        const decimals = await token.decimals();
        const totalSupply = 1000n * 10n ** BigInt(decimals);
        expect(await token.totalSupply()).to.equal(totalSupply);
        expect(await token.balanceOf(owner.address)).to.equal(totalSupply);
    });

    it("应该能在账户间转账", async function () {
        const decimals = await token.decimals();
        const amount = 100n * 10n ** BigInt(decimals);

        await token.transfer(addr1.address, amount);
        expect(await token.balanceOf(addr1.address)).to.equal(amount);
    });

    it("应该支持授权并转账 (approve + transferFrom)", async function () {
        const decimals = await token.decimals();
        const amount = 50n * 10n ** BigInt(decimals);

        await token.approve(addr1.address, amount);

        await token.connect(addr1).transferFrom(owner.address, addr2.address, amount);

        expect(await token.balanceOf(addr2.address)).to.equal(amount);
    });

    it("只有管理员可以增发代币", async function () {
        const decimals = await token.decimals();
        const amount = 200;

        await token.mint(owner.address, amount);

        const expected = (1000n + BigInt(amount)) * 10n ** BigInt(decimals);
        expect(await token.totalSupply()).to.equal(expected);

        // 非管理员调用应失败
        await expect(
            token.connect(addr1).mint(addr1.address, amount)
        ).to.be.revertedWithCustomError(token, "OwnableUnauthorizedAccount")
            .withArgs(addr1.address);
    });

    it("管理员可以销毁代币", async function () {
        const decimals = await token.decimals();
        const amount = 100;

        await token.burn(amount);

        const expected = (1000n - BigInt(amount)) * 10n ** BigInt(decimals);
        expect(await token.totalSupply()).to.equal(expected);
    });
});
