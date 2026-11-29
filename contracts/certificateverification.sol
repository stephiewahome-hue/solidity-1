// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CertificateVerification {
    address public owner;

    struct Certificate {
        bytes32 certificateHash;
        uint256 issueDate;
        address issuer;
        bool isRevoked;
    }

    mapping(uint256 => Certificate) private certificates;
    mapping(uint256 => bool) private certificateExists;

    event CertificateIssued(uint256 certificateId, address issuer);
    event CertificateRevoked(uint256 certificateId, address administrator);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    function issueCertificate(
        uint256 certificateId,
        bytes32 certificateHash
    ) public onlyOwner {
        require(!certificateExists[certificateId], "Certificate already exists");
        require(certificateHash != bytes32(0), "Invalid hash");

        certificates[certificateId] = Certificate(
            certificateHash,
            block.timestamp,
            msg.sender,
            false
        );

        certificateExists[certificateId] = true;
        emit CertificateIssued(certificateId, msg.sender);
    }

    function verifyCertificate(
        uint256 certificateId,
        bytes32 certificateHash
    ) public view returns (bool) {
        if (!certificateExists[certificateId]) {
            return false;
        }

        Certificate memory cert = certificates[certificateId];

        return cert.certificateHash == certificateHash && !cert.isRevoked;
    }

    function revokeCertificate(uint256 certificateId) public onlyOwner {
        require(certificateExists[certificateId], "Certificate does not exist");
        require(!certificates[certificateId].isRevoked, "Already revoked");

        certificates[certificateId].isRevoked = true;
        emit CertificateRevoked(certificateId, msg.sender);
    }

    function getCertificate(uint256 certificateId)
        public
        view
        returns (bytes32, uint256, address, bool)
    {
        require(certificateExists[certificateId], "Certificate does not exist");

        Certificate memory cert = certificates[certificateId];

        return (
            cert.certificateHash,
            cert.issueDate,
            cert.issuer,
            cert.isRevoked
        );
    }
}