// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;
import "./interface_miner.sol";
/*
trc100 静态分片合约激励
*/
contract trc100_miner{

    address public	InitSender;
    address public  MinerAddr;

    interface_miner public impl;

    constructor(){
        InitSender = msg.sender;
        MinerAddr= msg.sender;
    }
    function SetMinerContract(address addr)public returns(bool){
        require(InitSender==msg.sender,"access denied");
        MinerAddr=addr;
        return true;
    }

    //提交交易能量确认
	function Trc100_CanSubmitTrans(address contractaddr,uint256 txlen)public returns(bool){
        if(MinerAddr==InitSender){return true;}
        impl = interface_miner(MinerAddr);
        return impl.CanSubmitTrans(msg.sender,contractaddr,txlen);
    }
    //交易能量扣除
	function Trc100_RunTrans(uint256 txlen)public returns(bool){
        if(MinerAddr==InitSender){return true;}
        impl = interface_miner(MinerAddr);
        return impl.RunTrans(msg.sender,txlen);
    }
    //配置能量价格
	function SetGasPrice(uint256 v1,uint256 v2)public returns(bool){
        if(MinerAddr==InitSender){return true;}
        impl = interface_miner(MinerAddr);
        return impl.SetGasPrice(msg.sender,v1,v2);
    }
    //配置矿机区块每分钟出块奖励
	function SetMinerPrice(uint256 v1)public returns(bool){
        if(MinerAddr==InitSender){return true;}
        impl = interface_miner(MinerAddr);
        return impl.SetMinerPrice(msg.sender,v1);
    }          		
    //奖励发放
	function Trc100_AllocMiner(address[] memory addrs)public returns(bool){
        if(MinerAddr==InitSender){return true;}
        impl = interface_miner(MinerAddr);
        return impl.AllocMiner(msg.sender,addrs);
    }
}