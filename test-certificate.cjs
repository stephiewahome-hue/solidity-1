const { ethers } = require("ethers");

async function main() {
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");

    const signer = await provider.getSigner(0);

    const address = "0x5FbDB2315678afecb367f032d93F642f64180aa3";

    const abi = [
        "function issueCertificate(uint256,bytes32)",
        "function verifyCertificate(uint256,bytes32) view returns (bool)",
        "function revokeCertificate(uint256)",
        "function getCertificate(uint256) view returns (bytes32,uint256,address,bool)"
    ];

    const contract = new ethers.Contract(address, abi, signer);

    const certificateId = 1001;
    const phrase = "My First Certificate 2026";
    const hash = ethers.keccak256(ethers.toUtf8Bytes(phrase));

    await (await contract.issueCertificate(certificateId, hash)).wait();

    console.log("Certificate issued!");

    const valid = await contract.verifyCertificate(certificateId, hash);

    console.log("Certificate valid:", valid);

    const details = await contract.getCertificate(certificateId);

    console.log("Certificate details:", details);

    await (await contract.revokeCertificate(certificateId)).wait();

    console.log("Certificate revoked!");

    const validAfterRevocation = await contract.verifyCertificate(certificateId, hash);

    console.log("Valid after revocation:", validAfterRevocation);
}

main().catch(console.error);