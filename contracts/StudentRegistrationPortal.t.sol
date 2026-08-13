// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "./StudentRegistrationPortal.sol";

contract StudentRegistrationPortalTest is Test {
    StudentRegistrationPortal portal;

    address admin = address(this);
    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function setUp() public {
        portal = new StudentRegistrationPortal();
    }

    function test_AdminIsDeployer() public view {
        assertEq(portal.admin(), admin);
    }

    function test_RegisterStudent() public {
        vm.prank(alice);
        portal.registerStudent("Alice", "Computer Science", 21);

        (uint256 id, string memory name, string memory course, uint256 age, bool registered) =
            portal.getStudent(alice);

        assertEq(id, 1);
        assertEq(name, "Alice");
        assertEq(course, "Computer Science");
        assertEq(age, 21);
        assertTrue(registered);
        assertEq(portal.studentCount(), 1);
    }

    function test_RevertWhen_DoubleRegister() public {
        vm.startPrank(alice);
        portal.registerStudent("Alice", "CS", 21);

        vm.expectRevert(StudentRegistrationPortal.AlreadyRegistered.selector);
        portal.registerStudent("Alice", "CS", 21);
        vm.stopPrank();
    }

    function test_RevertWhen_EmptyName() public {
        vm.prank(alice);
        vm.expectRevert(StudentRegistrationPortal.EmptyName.selector);
        portal.registerStudent("", "CS", 21);
    }

    function test_RevertWhen_InvalidAge() public {
        vm.prank(alice);
        vm.expectRevert(StudentRegistrationPortal.InvalidAge.selector);
        portal.registerStudent("Alice", "CS", 0);
    }

    function test_UpdateStudent() public {
        vm.startPrank(alice);
        portal.registerStudent("Alice", "CS", 21);
        portal.updateStudent("Alice K.", "Data Science", 22);
        vm.stopPrank();

        (, string memory name, string memory course, uint256 age,) = portal.getStudent(alice);
        assertEq(name, "Alice K.");
        assertEq(course, "Data Science");
        assertEq(age, 22);
    }

    function test_RevertWhen_UpdateNotRegistered() public {
        vm.prank(bob);
        vm.expectRevert(StudentRegistrationPortal.NotRegistered.selector);
        portal.updateStudent("Bob", "CS", 20);
    }

    function test_AdminCanRemoveStudent() public {
        vm.prank(alice);
        portal.registerStudent("Alice", "CS", 21);

        portal.removeStudent(alice);

        assertFalse(portal.isStudentRegistered(alice));
    }

    function test_RevertWhen_NonAdminRemoves() public {
        vm.prank(alice);
        portal.registerStudent("Alice", "CS", 21);

        vm.prank(bob);
        vm.expectRevert(StudentRegistrationPortal.NotAdmin.selector);
        portal.removeStudent(alice);
    }

    function test_GetStudentById() public {
        vm.prank(alice);
        portal.registerStudent("Alice", "CS", 21);

        assertEq(portal.getStudentById(1), alice);
    }
}