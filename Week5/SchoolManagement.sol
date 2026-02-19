// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

contract SchoolManagement {
    address public owner;
    uint256 public studentCount;
    uint256 public staffCount;

    struct Student {
        uint256 id;
        uint256 level;
        uint256 paymentTimestamp;
        string name;
        bool paidFees;
    }

    struct Staff {
        uint256 id;
        uint256 salary;
        address payable wallet;
        uint256 paymentTimestamp;
        string name;
        bool paidSalary;
    }

    mapping(uint256 => Student) private students;
    mapping(uint256 => Staff) private staffs;
    mapping(uint256 => uint256) public levelFees;

    modifier isOwner() {
        require(msg.sender == owner, "Invalid owner");
        _;
    } 

    constructor() {
        owner = msg.sender;

        // Default fees
        levelFees[100] = 1 ether;
        levelFees[200] = 2 ether;
        levelFees[300] = 3 ether;
        levelFees[400] = 4 ether;
    }

    function registerStudent(string calldata _name, uint256 _level) external payable {
        require(levelFees[_level] > 0, "Invalid level");
        require(msg.value == levelFees[_level], "Incorrect fee");

        studentCount++;

        students[studentCount] = Student({
            id: studentCount,
            level: _level,
            paymentTimestamp: block.timestamp,
            name: _name,
            paidFees: true
        });
    }

    function getStudent(uint256 _id) external view returns (Student memory) {
        require(_id > 0 && _id <= studentCount, "Student ID does not exist");
        return students[_id];
    }

    function registerStaff(string calldata _name, address payable _wallet, uint256 _salary) external isOwner {
        require(_wallet != address(0), "Invalid wallet address");

        staffCount++;
        staffs[staffCount] = Staff({
            id: staffCount,
            salary: _salary,
            wallet: _wallet,
            name: _name,
            paidSalary: false,
            paymentTimestamp: 0
        });
    }

    function payStaff(uint256 _id) external isOwner {
        require(_id > 0 && _id <= staffCount, "Invalid staff ID");
        require(!staffs[_id].paidSalary, "Salary already paid");
        require(address(this).balance >= staffs[_id].salary, "Insufficient fund");

        (bool success, ) = staffs[_id].wallet.call{value: staffs[_id].salary}("");
        require(success, "Payment failed.");

        staffs[_id].paidSalary = true;
        staffs[_id].paymentTimestamp = block.timestamp;
    }

    function getStaff(uint256 _id) external view returns (Staff memory) {
        require(_id > 0 && _id <= staffCount, "Staff ID does not exist");
        return staffs[_id];
    }
}