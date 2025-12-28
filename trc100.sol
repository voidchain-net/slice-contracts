// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;
import "./interface_base.sol";
import "./interface_slice.sol";
import "./interface_locktoken.sol";
import "./interface_propose.sol";
import "./interface_static.sol";
import "./interface_cross.sol";

/*
trc100 主分片合约
*/
contract trc100{
    	
    address public	InitSender;
    address public	sliceAddr;			//分片管理合约
    address public	lockAddr;			//代币锁定合约
	address public	proposeAddr;		//提案合约
	address public	trc100Root_addr;	//trc100根合约
	address public	staticAddr;			//静态分片管理合约
	address public	crossAddr;			//跨链流转合约

	interface_base 		base;
    interface_slice 	slice;
    interface_locktoken lock;
	interface_propose	propose;
	interface_static    staticSlice;
	interface_cross     cross;

    constructor(){
        InitSender  =msg.sender;
        sliceAddr   =msg.sender;
        lockAddr    =msg.sender;
		proposeAddr =msg.sender;
		trc100Root_addr =msg.sender;
		crossAddr 	=msg.sender;
    }

	function InitAnyTrc100(address baseaddr,address _sliceAddr,address _lockAddr,address _proposeAddr,address _staticAddr,address _crossAddr)public returns (bool){
		require(InitSender==msg.sender,"access denied");
		
		trc100Root_addr	=baseaddr;
		sliceAddr	=_sliceAddr;
		lockAddr	=_lockAddr;
		proposeAddr	=_proposeAddr;
		staticAddr	=_staticAddr;
		crossAddr	=_crossAddr;
		return true;
	}
	function trc100Addr(address selfaddr)public view returns (address,address,address,address,address,address,address){
		return (trc100Root_addr,selfaddr,sliceAddr,lockAddr,proposeAddr,staticAddr,crossAddr);
	}
	//更新合约地址
	function upateTrc100(address addr) public returns (bool,uint256){
		require(msg.sender == proposeAddr, "upateTrc100 Forbidden access");
		base=interface_base(trc100Root_addr);
		return base.upateTrc100(addr);
	}
	//分片DAO管理接口

	//动态分片申请
	function    applyslice(address submit)public returns (uint256){
		require(sliceAddr != InitSender, "applyslice trc100 Forbidden1 access");
		require(msg.sender == trc100Root_addr, "applyslice trc100 Forbidden2 access");
		slice = interface_slice(sliceAddr);
		return slice.applyslice((submit));
	}
	//静态分片申请
	function    applyStaticSlice(address submit)public returns (uint256){
		require(sliceAddr != InitSender, "applyStaticSlice trc100 Forbidden1 access");
		require(msg.sender == trc100Root_addr, "applyStaticSlice trc100 Forbidden2 access");
		slice = interface_slice(sliceAddr);
		return slice.applyStaticSlice((submit));
	}
	//配置分片矿池权重
    function    setSliceWeight(uint256 no,uint256 weight)public returns (uint256){
		require(msg.sender == trc100Root_addr, "setSliceWeight trc100 Forbidden access");
		slice = interface_slice(sliceAddr);
		return slice.setSliceWeight(no,weight);
	}
    //增加RWA平台
    function    addRwaMiner(address miner)public returns (uint256){
		require(msg.sender == trc100Root_addr, "addRwaMiner trc100 Forbidden access");
		slice = interface_slice(sliceAddr);
		return slice.addRwaMiner(miner);
	}
    //删除RWA平台
    function    removeRwaMiner(address miner)public returns (uint256){
		require(msg.sender == trc100Root_addr, "removeRwaMiner trc100 Forbidden access");
		slice = interface_slice(sliceAddr);
		return slice.removeRwaMiner(miner);
	}
	/*
    检查分片有效性
    */
    function    checkslice(uint256 slicetype,uint256 no)public returns (bool,address){
		require(sliceAddr != InitSender, "checkslice Forbidden1 access");
		require(msg.sender == trc100Root_addr, "checkslice Forbidden2 access");
		slice = interface_slice(sliceAddr);
		return slice.checkslice(slicetype,no);
	}
	function    QuerySliceInfo(uint256 begin ,uint256 _len)public returns(bool success, address[] memory,uint256[] memory,uint256[] memory){
		require(sliceAddr != InitSender, "QuerySliceInfo Forbidden1 access");
		require(msg.sender == trc100Root_addr, "QuerySliceInfo Forbidden2 access");
		slice = interface_slice(sliceAddr);
		return slice.QuerySliceInfo(begin,_len);
	}
	//查询动态分片数量
    function QuerySliceSize()public returns(uint256){
		slice = interface_slice(sliceAddr);
		return slice.QuerySliceSize();
	}
	/*
	锁定平台代币
	可以自愿锁定一定数量的平台代币，在一定时间内线性释放或到期一次性释放
	该接口只有地址本人提交才有效
	begin:启始日期
	nums:代币数量
	days:锁定天数
	type:(逐天释放、到期释放)
	*/
	function  lockToken(address sender,uint256  begin,uint256 nums,uint256 _days, uint256 _type)public returns (bool,uint256){
		require(lockAddr != InitSender, "lockToken Forbidden1 access");
		require(msg.sender == trc100Root_addr, "lockToken Forbidden2 access");
		
        lock = interface_locktoken(lockAddr);
        return lock.lockToken(sender,begin,nums,_days,_type);
    }

	/*
		查询平台代币锁定信息
	*/
	function  lockTokenInfo()public  returns(bool success,address[] memory addrs,uint256[] memory begin,uint256[] memory nums,uint256[] memory _days, uint256[] memory _type){
        if(lockAddr==InitSender){
            uint[] 	    memory 	ret_begin;
            uint[] 		memory 	ret_nums;
            uint[] 		memory  ret_days;
            uint256[] 	memory  ret_type;
            address[]	memory  ret_addrs;
            return (false,ret_addrs,ret_begin,ret_nums,ret_days,ret_type);
        }
        lock = interface_locktoken(lockAddr);
        return lock.lockTokenInfo();
    }
	/*  
		解除锁定
	*/
	function  unlockToken(address sender)public returns(bool,uint256){
		if(lockAddr==InitSender){return (false,1);}
		if(msg.sender!=trc100Root_addr){return (false,2);}

        lock = interface_locktoken(lockAddr);
        return lock.unlockToken(sender);
	}
	//确认权限
	function confirminfo() external returns (uint256,uint256){
		require(proposeAddr != InitSender, "incorporation Forbidden1 access");
		require(msg.sender == trc100Root_addr, "incorporation Forbidden2 access");

		propose = interface_propose(proposeAddr);
		return propose.confirminfo();
	}
	//提交提案
	function submitpropose(address submit,address addr,bytes32 _contentmark,uint256 _days,uint256 _type,uint256 amount)public returns (bool,uint256){
		if (proposeAddr==InitSender){
			return (false,2);
		}
		if (trc100Root_addr!=msg.sender){
			return (false,3);
		}
		// require(proposeAddr != InitSender, "submitpropose Forbidden1 access");
		// require(msg.sender == trc100_addr, "submitpropose Forbidden2 access");

        propose = interface_propose(proposeAddr);
		return propose.submitpropose(submit,addr,_contentmark,_days,_type,amount);
	}
	//投票
	function voteing(uint256 _type,uint256 _op,address voter,uint256 amount)public returns (bool,uint256) {
		require(proposeAddr != InitSender, "voteing Forbidden1 access");
		require(msg.sender == trc100Root_addr, "voteing Forbidden2 access");
		
		propose = interface_propose(proposeAddr);
		return propose.voteing(_type,_op,voter,amount);
	}
	//执行提案
	function runpropose(uint256 _type)public returns(bool success,uint256 result,uint256 _type1,address addr,bytes32 markid){
		require(proposeAddr != InitSender, "runpropose Forbidden1 access");
		require(msg.sender == trc100Root_addr, "runpropose Forbidden2 access");

		propose = interface_propose(proposeAddr);
		return propose.runpropose(_type);
	}
	//查询提案状态
	function QueryPropose(uint256 _type,address sender)public returns(address,bool,uint256,address,bytes32,uint256,uint256,bool){
		propose = interface_propose(proposeAddr);
		return propose.QueryPropose(_type,sender);
	}
	//查询提案投票信息
    function queryVoteInfo(uint256 _type) public returns(uint256,uint256,uint256,uint256){
		propose = interface_propose(proposeAddr);
		return propose.queryVoteInfo(_type);
	}
	//删除提案
    function removepropose(address submit,uint256 _type) public returns(bool){
		require(msg.sender == trc100Root_addr, "removepropose Forbidden access");
		propose = interface_propose(proposeAddr);
		return propose.removepropose(submit,_type);
	}
	
	////////////静态分片个性接口
	function SetCoinbase(address coin)public returns(uint256){
        require(msg.sender == trc100Root_addr, "SetCoinbase Forbidden access");
		staticSlice=interface_static(staticAddr);
		return staticSlice.SetCoinbase(coin);
    }
     //激励合约
    function CoinbaseOf()public returns(bool,address){
		staticSlice=interface_static(staticAddr);
		return staticSlice.CoinbaseOf();
    }
	/*
	增加准入网络节点ID
	*/
	function addnode(bytes32 s,bytes32 content)public returns (bool success){
		require(msg.sender == trc100Root_addr, "addnode Forbidden access");
		staticSlice=interface_static(staticAddr);
		return staticSlice.addnode(s,content);
    }
	function addnodes(bytes32[] memory s,bytes32[] memory content)public returns (bool success){
		require(msg.sender == trc100Root_addr, "addnode Forbidden access");
		staticSlice=interface_static(staticAddr);
		return staticSlice.addnodes(s,content);
    }
		/*
	删除准入网络节点ID
	*/
	function delnode(bytes32 s) public returns (bool success){
		require(msg.sender == trc100Root_addr, "delnode Forbidden access");
		staticSlice=interface_static(staticAddr);
		return staticSlice.delnode(s);
    }
	/*
	网络节点ID信息
	*/
	function nodeinfo(uint256 begin,uint256 _len) public returns(bool success, bytes32[] memory ss, bytes32[] memory content){
        staticSlice=interface_static(staticAddr);
		return staticSlice.nodeinfo(begin,_len);
    }

	//跨链
	function transsend(address submit,address addr,uint256 amount,uint256 destsliceno,uint256 nonce) public returns (uint256){
		require(msg.sender == trc100Root_addr, "transsend Forbidden access");
		cross=interface_cross(crossAddr);
		return cross.transsend(submit,addr,amount,destsliceno,nonce);
	}
    function authsend(address submit,uint256 nonce,address addr,uint256 destsliceno) public returns (uint256){
		require(msg.sender == trc100Root_addr, "authsend Forbidden access");
		cross=interface_cross(crossAddr);
		return cross.authsend(submit,nonce,addr,destsliceno);
	}
    function transrecv(address submit,uint256 nonce,address addr,uint256 amount,uint256 sousliceno) public returns (uint256){
		require(msg.sender == trc100Root_addr, "transrecv Forbidden access");
		cross=interface_cross(crossAddr);
		return cross.transrecv(submit,nonce,addr,amount,sousliceno);
	}
	
}
