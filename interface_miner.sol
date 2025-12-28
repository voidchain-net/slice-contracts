// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

interface interface_miner {

    //提交交易能量确认
    function CanSubmitTrans(address sender,address contractaddr,uint256 txlen)external returns(bool);

    //交易能量扣除
    function RunTrans(address sender,uint256 txlen)external returns(bool);

    //配置能量价格
	function SetGasPrice(address sender,uint256 v1,uint256 v2)external returns(bool);

    //配置矿机区块每分钟出块奖励
	function SetMinerPrice(address sender,uint256 v1)external returns(bool);

    //奖励发放
	function AllocMiner(address sender,address[] memory addrs)external  returns(bool);
}