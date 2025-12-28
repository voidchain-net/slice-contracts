// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

interface interface_crossProcess {
    function transsend(address submit,uint256 amount) external returns (uint256);
    function transrecv(address submit,uint256 amount) external returns (uint256);
}