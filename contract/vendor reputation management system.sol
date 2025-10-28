// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Vendor Reputation Management System
 * @dev A decentralized system to manage and rate vendors based on user feedback.
 */
contract VendorReputationManagementSystem {
    struct Vendor {
        string name;
        uint256 totalRatings;
        uint256 numberOfRatings;
        bool exists;
    }

    mapping(address => Vendor) public vendors;
    mapping(address => mapping(address => bool)) public ratedByUser; // user -> vendor -> rated or not

    event VendorRegistered(address indexed vendor, string name);
    event VendorRated(address indexed vendor, address indexed user, uint8 rating, uint256 newAverage);

    /**
     * @dev Register a new vendor.
     * @param _name The name of the vendor.
     */
    function registerVendor(string memory _name) public {
        require(!vendors[msg.sender].exists, "Vendor already registered");
        vendors[msg.sender] = Vendor(_name, 0, 0, true);
        emit VendorRegistered(msg.sender, _name);
    }

    /**
     * @dev Rate a vendor (1–5 stars).
     * @param _vendor The address of the vendor to rate.
     * @param _rating The rating (1–5).
     */
    function rateVendor(address _vendor, uint8 _rating) public {
        require(vendors[_vendor].exists, "Vendor not registered");
        require(_rating >= 1 && _rating <= 5, "Rating must be between 1 and 5");
        require(!ratedByUser[msg.sender][_vendor], "You already rated this vendor");

        vendors[_vendor].totalRatings += _rating;
        vendors[_vendor].numberOfRatings++;
        ratedByUser[msg.sender][_vendor] = true;

        uint256 newAverage = vendors[_vendor].totalRatings / vendors[_vendor].numberOfRatings;
        emit VendorRated(_vendor, msg.sender, _rating, newAverage);
    }

    /**
     * @dev View average rating of a vendor.
     * @param _vendor The vendor address.
     * @return average rating (1–5).
     */
    function getVendorReputation(address _vendor) public view returns (uint256) {
        require(vendors[_vendor].exists, "Vendor not registered");
        if (vendors[_vendor].numberOfRatings == 0) return 0;
        return vendors[_vendor].totalRatings / vendors[_vendor].numberOfRatings;
    }
}
