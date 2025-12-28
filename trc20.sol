// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

contract trc20{
    mapping (address => uint256) private _balances;
    uint256 private _totalSupply;
    address public	InitSender;
    address public	_parent;

    constructor(){
        InitSender=msg.sender;
        _totalSupply=0;
    }
    function Info()public view returns(uint256,address){
        return (_totalSupply,_parent);
    }
    function InitAmount(uint256 amount,address parent)public returns(uint256){
        require(msg.sender == InitSender, "InitAmount Forbidden sender ");
        require(_totalSupply == 0, "InitAmount Forbidden value");
        _balances[msg.sender]=amount;
        _totalSupply+=amount;
        _parent=parent;
        return _totalSupply;
    }

    function transsend(address submit,uint256 amount) public returns (uint256){
        require(msg.sender == _parent, "transsend Forbidden ");
        if (_balances[submit]<amount){
            return 0;
        }
        _balances[submit]-=amount;
        return amount;
    }
    function transrecv(address submit,uint256 amount) public returns (uint256){
        require(msg.sender == _parent, "transrecv Forbidden ");
        _balances[submit]+=amount;
        return amount;
    }

    function balanceOf(address account)public view returns (uint256){
        return _balances[account];
    }

}