// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

interface interface_cross {
    function transsend(address submit,address addr,uint256 amount,uint256 destsliceno,uint256 nonce) external returns (uint256);
    function authsend(address submit,uint256 nonce,address addr,uint256 destsliceno) external returns (uint256);
    function transrecv(address submit,uint256 nonce,address addr,uint256 amount,uint256 sousliceno) external returns (uint256);
}