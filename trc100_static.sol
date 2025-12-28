// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;
/*
trc100 静态分片管理模块
*/
contract trc100_static{
    address public	InitSender;
    address public	trc100_addr;
    address public  Coin;

    struct MapPos{
      uint pos;
      bool isVaild;
    }
    struct Node{
      bytes32 markid;
      bytes32 cotnent;
    }
    Node  []nodes;              
	mapping(bytes32 => MapPos) nodePosMap;

    constructor(){
        InitSender=msg.sender;
        trc100_addr=msg.sender;
        Coin=msg.sender;
    }
    function  SetTrc100Addr(address addr)public returns(address){
        if(msg.sender!=InitSender)return trc100_addr;
        trc100_addr=addr;
        return addr;
    }
    function SetCoinbase(address coin)public returns(uint256){
        require(InitSender==msg.sender,"SetCoinbase access denied");
        Coin=coin;
        return 0;
    }
    //激励合约
    function CoinbaseOf()public view returns(bool,address){
        if(Coin==InitSender){
            return (false,Coin);
        }
        return (true,Coin);
    }
	/*
	  增加准入网络节点ID
	*/
	function addnode(bytes32 s,bytes32 content)public  returns (bool success){
        require(InitSender==msg.sender,"addnode access denied");
        require(!nodePosMap[s].isVaild,"addnode rec exist");
        nodes.push(Node(s,content));
		nodePosMap[s].pos=nodes.length-1;
		nodePosMap[s].isVaild=true;
        return true;
    }
    function addnodes(bytes32[] memory s,bytes32[] memory content)public  returns (bool success){
        require(InitSender==msg.sender,"addnodes access denied");
        uint i=0;
        for(i=0;i<s.length;i++){
            if (!nodePosMap[s[i]].isVaild){
                nodes.push(Node(s[i],content[i]));
		        nodePosMap[s[i]].pos=nodes.length-1;
		        nodePosMap[s[i]].isVaild=true;
            }
        }
        return true;
    }
	/*
	删除准入网络节点ID
	*/
	function delnode(bytes32 s) public returns (bool success){
        require(InitSender==msg.sender,"delnode access denied");
        require(nodePosMap[s].isVaild,"rec find fail");

        uint pos=nodePosMap[s].pos;
		delete nodePosMap[s];
		if(pos==(nodes.length-1)){
			nodes.pop();
		}else{
			nodes[pos]=nodes[nodes.length-1];
			nodePosMap[nodes[nodes.length-1].markid].pos=pos;
			nodes.pop();
		}
        return true;
    }
    /*
    批删除准入节点ID
    */
    function delnodes(bytes32[] memory ss) public returns (bool success){
        require(InitSender==msg.sender,"delnodes access denied");
        
        uint    i=0;
        uint    len=ss.length;
        uint256 pos=0;
        for(i=0;i<len;i++){
            if(nodePosMap[ss[i]].isVaild){
                pos=nodePosMap[ss[i]].pos;
                delete nodePosMap[ss[i]];
                if(pos==(nodes.length-1)){
                    nodes.pop();
                }else{
                    nodes[pos]=nodes[nodes.length-1];
                    nodePosMap[nodes[nodes.length-1].markid].pos=pos;
                    nodes.pop();
                }
            }
        }
        return true;
    }
	/*
	网络节点ID信息
	*/
	function nodeinfo(uint256 begin,uint256 _len) public view returns(bool success, bytes32[] memory ss, bytes32[] memory content){
        uint l=nodes.length;
        uint end=begin+_len;
        require(l>=begin,"access denied");
        if(end>l){
            end=l;
        }
        bytes32[] memory result_markid=new bytes32[](end-begin);
        bytes32[] memory result_content=new bytes32[](end-begin);
        uint count=0;
        for(uint i=begin;i<end;i++){
            result_markid[count]=nodes[i].markid;
            result_content[count]=nodes[i].cotnent;
            count++;
        }
		return (true,result_markid,result_content);
    }
   
}
