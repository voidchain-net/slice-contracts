// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

interface interface_locktoken {

	function  SetTrc100Addr(address addr)external returns(address);
    /*
	锁定平台代币
	可以自愿锁定一定数量的平台代币，在一定时间内线性释放或到期一次性释放
	该接口只有地址本人提交才有效
	begin:启始日期
	nums:代币数量
	days:锁定天数
	type:(逐天释放、到期释放)
	*/
	function  lockToken(address sender,uint256  begin,uint256 nums,uint256 _days, uint256 _type)external returns (bool,uint256);

    /*
		查询平台代币锁定信息
	*/
	function  lockTokenInfo()external returns (bool success,address[] memory addrs,uint256[] memory begin,uint256[] memory nums,uint256[] memory _days, uint256[] memory _type);

	/*
		解除锁定
	*/
	function  unlockToken(address sender)external returns(bool,uint256);
}