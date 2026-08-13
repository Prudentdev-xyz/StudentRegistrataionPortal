import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("StudentRegistrationPortalModule", (m) => {
  const portal = m.contract("StudentRegistrationPortal");

  return { portal };
});
