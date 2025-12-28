// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

interface interface_static {
    
    function  SetTrc100Addr(address addr)external returns(address);

    function addnode(bytes32 s,bytes32 content)external  returns (bool success);
    function addnodes(bytes32[] memory s,bytes32[] memory content)external returns (bool success);

    function delnode(bytes32 s)external returns (bool success);

    function nodeinfo(uint256 begin,uint256 _len)external returns(bool success, bytes32[] memory ss, bytes32[] memory content);

    function SetCoinbase(address coin)external returns(uint256);
    function CoinbaseOf()external view returns(bool,address);
    
}