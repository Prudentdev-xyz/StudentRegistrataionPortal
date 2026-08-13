// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract StudentRegistrationPortal {
    struct Student {
        uint256 id;
        string name;
        string course;
        uint256 age;
        bool isRegistered;
    }

    address public admin;
    uint256 public studentCount;

    mapping(address => Student) private students;
    mapping(uint256 => address) private idToAddress;

    error NotAdmin();
    error AlreadyRegistered();
    error NotRegistered();
    error InvalidAge();
    error EmptyName();

    event StudentRegistered(
        address indexed studentAddress,
        uint256 indexed id,
        string name,
        string course
    );
    event StudentUpdated(address indexed studentAddress, string name, string course);
    event StudentRemoved(address indexed studentAddress, uint256 indexed id);

    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin();
        _;
    }

    modifier onlyRegistered() {
        if (!students[msg.sender].isRegistered) revert NotRegistered();
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function registerStudent(
        string calldata _name,
        string calldata _course,
        uint256 _age
    ) external {
        if (students[msg.sender].isRegistered) revert AlreadyRegistered();
        if (bytes(_name).length == 0) revert EmptyName();
        if (_age == 0 || _age > 120) revert InvalidAge();

        studentCount += 1;
        uint256 newId = studentCount;

        students[msg.sender] = Student({
            id: newId,
            name: _name,
            course: _course,
            age: _age,
            isRegistered: true
        });

        idToAddress[newId] = msg.sender;

        emit StudentRegistered(msg.sender, newId, _name, _course);
    }

    function updateStudent(
        string calldata _name,
        string calldata _course,
        uint256 _age
    ) external onlyRegistered {
        if (bytes(_name).length == 0) revert EmptyName();
        if (_age == 0 || _age > 120) revert InvalidAge();

        Student storage s = students[msg.sender];
        s.name = _name;
        s.course = _course;
        s.age = _age;

        emit StudentUpdated(msg.sender, _name, _course);
    }

    function removeStudent(address _studentAddress) external onlyAdmin {
        Student memory s = students[_studentAddress];
        if (!s.isRegistered) revert NotRegistered();

        delete idToAddress[s.id];
        delete students[_studentAddress];

        emit StudentRemoved(_studentAddress, s.id);
    }

    function getStudent(address _studentAddress)
        external
        view
        returns (uint256 id, string memory name, string memory course, uint256 age, bool isRegistered)
    {
        Student memory s = students[_studentAddress];
        return (s.id, s.name, s.course, s.age, s.isRegistered);
    }

    function getStudentById(uint256 _id) external view returns (address) {
        return idToAddress[_id];
    }

    function isStudentRegistered(address _studentAddress) external view returns (bool) {
        return students[_studentAddress].isRegistered;
    }
}