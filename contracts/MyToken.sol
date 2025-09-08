// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MyToken is ERC20, Ownable {
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply
    )
        ERC20(name_, symbol_)
        Ownable() // ✅ 传入部署者作为初始管理员
    {
        _mint(msg.sender, initialSupply * 10 ** decimals());
    }

    // 仅管理员可以增发
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount * 10 ** decimals());
    }

    // 仅管理员可以销毁
    function burn(uint256 amount) public onlyOwner {
        _burn(msg.sender, amount * 10 ** decimals());
    }
}
