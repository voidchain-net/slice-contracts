// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;
/*
trc100 主分片合约 分片管理部分
*/
contract trc100_slice{
    uint256 SliceNo;
    uint256 Static_SliceNo;
    address public	InitSender;
    address public	trc100_addr;
    address public	propose_addr;

    struct MapPos{
      uint pos;
      bool isVaild;
    }
    struct Slices{
        address submit;         //申请人
        uint256 timeval;        
        uint256 sliceno;        //分片号
        uint256 weight;         //分片权重
    }
    mapping(uint256 => MapPos) dyPosMap;
    mapping(uint256 => MapPos) staticPosMap;
    Slices          []DySlices;
    Slices          []StaticSlices;

    address         []miners;       //RWA 公司地址
    mapping(address => MapPos) minermap;
 

    constructor(){
        SliceNo=2;
        Static_SliceNo=1000000;
        InitSender=msg.sender;
        trc100_addr=msg.sender;
        propose_addr=msg.sender;
	}

    function  SetTrc100Addr(address addr,address proaddr)public returns(address){
        if(msg.sender!=trc100_addr)return trc100_addr;
        trc100_addr=addr;
        propose_addr=proaddr;
        return trc100_addr;
    }
     function trc100Addr()public view returns (address,address){
		return (trc100_addr,propose_addr);
	}
    //配置分片矿池权重
    function setSliceWeight(uint256 no,uint256 weight)public returns (uint256){
        require(trc100_addr==msg.sender,"setSliceWeight access denied");
        MapPos storage item=dyPosMap[no];
        require(item.isVaild,"setSliceWeight isVaild access denied");
        DySlices[item.pos].weight=weight;
        return 0;
    }
     //增加RWA平台
    function addRwaMiner(address miner)public returns (uint256){
        require(trc100_addr==msg.sender,"addRwaMiner3 access denied");

        miners.push(miner);
        
        minermap[miner].pos=miners.length-1;
		minermap[miner].isVaild=true;
        return 0;
    }
    //删除RWA平台
    function removeRwaMiner(address miner)public returns (uint256){
        require(trc100_addr==msg.sender,"removeRwaMiner access denied");
        MapPos storage item=minermap[miner];
        if(!item.isVaild){
            return 100;
        }
        if(item.pos!=(miners.length-1)){
		    miners[item.pos]=miners[miners.length-1];
            minermap[miners[item.pos]].pos=item.pos;
		}
        miners.pop();
        delete minermap[miner];
        return 0;
    }
    //申请静态分片
    function applyStaticSlice(address submit)public returns (uint256){
        require(trc100_addr==msg.sender,"applyStaticSlice access denied");
        uint256 no=0;
        
        no=Static_SliceNo++;
        StaticSlices.push(Slices(submit,block.timestamp,no,1));
        
        staticPosMap[no].pos=StaticSlices.length-1;
		staticPosMap[no].isVaild=true;
        return no;
    }
    function applyslice(address submit)public returns (uint256){
        require(trc100_addr==msg.sender,"propose_addr access denied");
        uint256 no=0;
        
        no=SliceNo++;
        DySlices.push(Slices(submit,block.timestamp,no,1));
        
        dyPosMap[no].pos=DySlices.length-1;
		dyPosMap[no].isVaild=true;
        return no;
    }
    /*
    检查分片有效性
    */
    function checkslice(uint256 slicetype,uint256 no)view public returns (bool,address){
        uint pos=0;
        if (slicetype==1){
            if(dyPosMap[no].isVaild){
                pos=dyPosMap[no].pos;
                if(pos<DySlices.length){
                    return (true,DySlices[pos].submit);
                }
            }
            
        }else{
            if(staticPosMap[no].isVaild){
                pos=staticPosMap[no].pos;
                if(pos<StaticSlices.length){
                    return (true,StaticSlices[pos].submit);
                }    
            }
        }
        return (false,msg.sender);
    }
    //查询动态分片数量
    function QuerySliceSize()public view returns(uint256){
        return DySlices.length;
    }    

    //查询动态分片信息
    function QuerySliceInfo(uint256 begin ,uint256 _len)view public returns(bool success, address[]memory,uint256[]memory,uint256[]memory){
        uint l=DySlices.length;
        uint end=begin+_len;
        require(l>=begin,"access denied");
        if(end>l){
            end=l;
        }
        address[] memory result_addr=new address[](end-begin);
        uint256[] memory result_no=new uint256[](end-begin);
        uint256[] memory result_weight=new uint256[](end-begin);
        uint count=0;
        for(uint i=begin;i<end;i++){
            result_addr[count]=DySlices[i].submit;
            result_no[count]=DySlices[i].sliceno;
            result_weight[count]=DySlices[i].weight;
            count++;
        }
		return (true,result_addr,result_no,result_weight);
    }
    //查询RWA平台
    function QueryRWAInfo(uint256 begin ,uint256 _len)view public returns(address[]memory){
        uint l=miners.length;
        uint end=begin+_len;
        require(l>=begin,"access denied");
        if(end>l){
            end=l;
        }
        address[] memory result_addr=new address[](end-begin);
        uint count=0;
        for(uint i=begin;i<end;i++){
            result_addr[count]=miners[i];
            count++;
        }
		return (result_addr);
    }

}