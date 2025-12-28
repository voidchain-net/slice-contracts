// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;
import "./interface_crossProcess.sol";

/*
trc100 分片合约 跨链部分
*/
contract trc100_cross{
    address public	InitSender;
	address public	trc100_addr;
	struct Trans {
		bool    avail;
        address conaddr;
		uint256 amount;
    }
	//目的分片=>操作地址=>交易序号=>交易内容
	mapping(uint256 => mapping(address=>mapping(uint256=>Trans))) public sender;		//转出记录
	//源分片=>操作地址=>交易序号=>交易内容
	mapping(uint256 => mapping(address=>mapping(uint256=>Trans))) public recv;			//转入记录

	constructor(){
        InitSender = msg.sender;
		trc100_addr= msg.sender;
	}
	function  SetTrc100Addr(address addr)public returns(address){
        if(msg.sender!=trc100_addr)return trc100_addr;
        trc100_addr=addr;
        return trc100_addr;
    }
     function trc100Addr()public view returns (address){
		return (trc100_addr);
	}
	////////////跨链资产流转
	/*
		转出
	*/
	function transsend(address submit,address addr,uint256 amount,uint256 destsliceno,uint256 nonce) public returns (uint256){
		require(msg.sender == trc100_addr, "transsend Forbidden  cross");
		mapping(address=>mapping(uint256=>Trans)) storage item=sender[destsliceno];
		mapping(uint256=>Trans) storage senderitem=item[submit];
		Trans storage transitem=senderitem[nonce];
		require(transitem.avail ==false, "transsend already process");

		if(addr!=submit){
			uint256 ret=0;
			interface_crossProcess cross=interface_crossProcess(addr);
			ret=cross.transsend(submit,amount);
			require(ret==amount, "transsend process fail");
		}
		transitem.avail=true;
		transitem.conaddr=addr;
		transitem.amount=amount;
		sender[destsliceno][submit][nonce]=transitem;
		return nonce;
	}
	/*
		确认转出记录
	*/
	function authsend(address submit,uint256 nonce,address addr,uint256 destsliceno) public view returns (uint256){	
		require(msg.sender == trc100_addr, "transsend Forbidden  cross");
		Trans storage transitem=sender[destsliceno][submit][nonce];
		require(transitem.avail==true, "transsend find fail1");
		require(transitem.conaddr==addr, "transsend find fail2");

		return transitem.amount;
	}
	/*
		转入
	*/
	function transrecv(address submit,uint256 nonce,address addr,uint256 amount,uint256 sousliceno) public returns (uint256){
		require(msg.sender == trc100_addr, "transsend Forbidden  cross");
		mapping(address=>mapping(uint256=>Trans)) storage item=recv[sousliceno];
		mapping(uint256=>Trans) storage senderitem=item[submit];
		Trans storage transitem=senderitem[nonce];
		require(transitem.avail ==false, "transrecv already process");
		
		if(addr!=submit){
			uint256 ret=0;
			interface_crossProcess cross=interface_crossProcess(addr);
			ret=cross.transrecv(submit,amount);
			require(ret==amount, "transsend process fail");
		}

		transitem.avail=true;
		transitem.conaddr=addr;
		transitem.amount=amount;
		recv[sousliceno][submit][nonce]=transitem;
		return (0);
	}

}

