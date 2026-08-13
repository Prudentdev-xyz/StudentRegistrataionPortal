import { describe, it, before } from "node:test";
import assert from "node:assert/strict";
import { network } from "hardhat";
import { getAddress } from "viem";

describe("StudentRegistrationPortal", async function () {
  const { viem } = await network.connect();
  const publicClient = await viem.getPublicClient();
  const [admin, alice, bob] = await viem.getWalletClients();

  async function deployPortal() {
    return viem.deployContract("StudentRegistrationPortal");
  }

  it("sets deployer as admin", async function () {
    const portal = await deployPortal();
    assert.equal(
      getAddress(await portal.read.admin()),
      getAddress(admin.account.address)
    );
  });

  it("registers a student", async function () {
    const portal = await deployPortal();
    const asAlice = await viem.getContractAt(
      "StudentRegistrationPortal",
      portal.address,
      { client: { wallet: alice } }
    );

    const hash = await asAlice.write.registerStudent(["Alice", "Computer Science", 21n]);
    await publicClient.waitForTransactionReceipt({ hash });

    const student = await portal.read.getStudent([alice.account.address]);
    assert.equal(student[1], "Alice");
    assert.equal(student[2], "Computer Science");
    assert.equal(student[3], 21n);
    assert.equal(student[4], true);
    assert.equal(await portal.read.studentCount(), 1n);
  });

  it("reverts on double registration", async function () {
    const portal = await deployPortal();
    const asAlice = await viem.getContractAt(
      "StudentRegistrationPortal",
      portal.address,
      { client: { wallet: alice } }
    );

    const hash = await asAlice.write.registerStudent(["Alice", "CS", 21n]);
    await publicClient.waitForTransactionReceipt({ hash });

    await assert.rejects(
      asAlice.write.registerStudent(["Alice", "CS", 21n]),
      /AlreadyRegistered/
    );
  });

  it("reverts on empty name", async function () {
    const portal = await deployPortal();
    const asAlice = await viem.getContractAt(
      "StudentRegistrationPortal",
      portal.address,
      { client: { wallet: alice } }
    );

    await assert.rejects(
      asAlice.write.registerStudent(["", "CS", 21n]),
      /EmptyName/
    );
  });

  it("allows a registered student to update their info", async function () {
    const portal = await deployPortal();
    const asAlice = await viem.getContractAt(
      "StudentRegistrationPortal",
      portal.address,
      { client: { wallet: alice } }
    );

    let hash = await asAlice.write.registerStudent(["Alice", "CS", 21n]);
    await publicClient.waitForTransactionReceipt({ hash });

    hash = await asAlice.write.updateStudent(["Alice K.", "Data Science", 22n]);
    await publicClient.waitForTransactionReceipt({ hash });

    const student = await portal.read.getStudent([alice.account.address]);
    assert.equal(student[1], "Alice K.");
    assert.equal(student[2], "Data Science");
    assert.equal(student[3], 22n);
  });

  it("only admin can remove a student", async function () {
    const portal = await deployPortal();
    const asAlice = await viem.getContractAt(
      "StudentRegistrationPortal",
      portal.address,
      { client: { wallet: alice } }
    );
    const asBob = await viem.getContractAt(
      "StudentRegistrationPortal",
      portal.address,
      { client: { wallet: bob } }
    );

    const hash = await asAlice.write.registerStudent(["Alice", "CS", 21n]);
    await publicClient.waitForTransactionReceipt({ hash });

    await assert.rejects(
      asBob.write.removeStudent([alice.account.address]),
      /NotAdmin/
    );

    const removeHash = await portal.write.removeStudent([alice.account.address]);
    await publicClient.waitForTransactionReceipt({ hash: removeHash });

    assert.equal(await portal.read.isStudentRegistered([alice.account.address]), false);
  });
});