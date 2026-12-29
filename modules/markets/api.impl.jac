 #Implementation of create_market

impl create_market.create {

    # Step 1: Validate market information
    error = validate_market(
        self.market_name,
        self.market_type,
        self.market_status,
        self.latitude,
        self.longitude
    );

    if error is not None {

        report {
            "message": "Market validation failed",
            "error": error,
            "market": None
        };

    } else {

        # Step 2: Retrieve existing markets
        markets = [root -->][?:Market];

        # Step 3: Check for duplicate names
        duplicate = False;

        for market in markets {

            if market.market_name.strip().lower() == self.market_name.strip().lower() {
                duplicate = True;
                break;
            }
        }

        # Step 4: Handle duplicate registration
        if duplicate {

            report {
                "message": "Market already exists",
                "market": None
            };

        } else {

            # Step 5: Generate a market ID
            new_id = str(uuid.uuid4());

            # Step 6: Create the Market node
            market = Market(
                market_id=new_id,
                market_name=self.market_name.strip(),
                market_type=self.market_type,
                market_status=self.market_status,
                latitude=self.latitude,
                longitude=self.longitude
            );

            # Step 7: Connect Market to root
            root ++> market;

            # Step 8: Report success
            report {
                "message": "Market created successfully",
                "market": market
            };
        }
    }
}

# Implementation of list_markets

impl list_markets.list_all {

    # Find Market nodes connected to root
    markets = [root -->][?:Market];

    # Report the markets
    report markets;
}

# Get market implementation

impl get_market.get {

    # Retrieve Market nodes connected to root
    markets = [root -->][?:Market];

    # Track whether we found the market
    found = False;

    # Search for the matching market
    for market in markets {

        if market.market_id == self.market_id {

            report {
                "message": "Market found",
                "market": market
            };

            found = True;
            break;
        }
    }

    # Handle a market that does not exist
    if not found {
        report {
            "message": "Market not found",
            "market": None
        };
    }
}

# Implementation of update_market

impl update_market.update {

    markets = [root -->][?:Market];
    found = False;

    for market in markets {

        if market.market_id == self.market_id {

            found = True;

            # Combine existing values with supplied updates
            new_name = (
                self.market_name
                if self.market_name is not None
                else market.market_name
            );

            new_type = (
                self.market_type
                if self.market_type is not None
                else market.market_type
            );

            new_status = (
                self.market_status
                if self.market_status is not None
                else market.market_status
            );

            new_latitude = (
                self.latitude
                if self.latitude is not None
                else market.latitude
            );

            new_longitude = (
                self.longitude
                if self.longitude is not None
                else market.longitude
            );

            # Validate before modifying the node
            error = validate_market(
                new_name,
                new_type,
                new_status,
                new_latitude,
                new_longitude
            );

            if error is not None {

                report {
                    "message": "Market validation failed",
                    "error": error,
                    "market": None
                };

            } else {

                # Apply validated changes
                market.market_name = new_name.strip();
                market.market_type = new_type;
                market.market_status = new_status;
                market.latitude = new_latitude;
                market.longitude = new_longitude;

                report {
                    "message": "Market updated successfully",
                    "market": market
                };
            }

            break;
        }
    }

    if not found {
        report {
            "message": "Market not found",
            "market": None
        };
    }
}
# Implementation of delete_market

impl delete_market.delete {

    # Retrieve markets connected to root
    markets = [root -->][?:Market];

    found = False;

    # Search for the matching market
    for market in markets {

        if market.market_id == self.market_id {

            # Save details before deletion
            deleted_id = market.market_id;
            deleted_name = market.market_name;

            # Delete the Market node
            del market;

            # Report successful deletion
            report {
                "message": "Market deleted successfully",
                "market_id": deleted_id,
                "market_name": deleted_name
            };

            found = True;
            break;
        }
    }

    # Handle a market that does not exist
    if not found {
        report {
            "message": "Market not found",
            "market_id": self.market_id
        };
    }
}

# Implementation of filter_markets

impl filter_markets.filter {

    # Step 1: Retrieve all markets connected to root
    markets = [root -->][?:Market];

    # Step 2: Prepare an empty list
    filtered_markets: list[Market] = [];

    # Step 3: Examine each Market node
    for market in markets {

        # Check market type
        if self.market_type is not None {
            if market.market_type != self.market_type {
                continue;
            }
        }

        # Check market status
        if self.market_status is not None {
            if market.market_status != self.market_status {
                continue;
            }
        }

        # Step 4: Add matching market
        filtered_markets.append(market);
    }

    # Step 5: Report matching markets
    report filtered_markets;
}

# Link Market to Ward implementation

# Link an existing Market to a Ward
# Each Market can belong to only one Ward at a time.

impl link_market_to_ward.link {

    # Step 1: Find the Market
    markets = [root -->][?:Market];

    target_market: Market | None = None;

    for market in markets {
        if market.market_id == self.market_id {
            target_market = market;
            break;
        }
    }

    # Step 2: Find the Ward
    counties = [root -->][?:County];

    target_ward: Ward | None = None;

    for county in counties {

        subcounties = [county ->:ContainsSubCounty:->];

        for subcounty in subcounties {

            wards = [subcounty ->:ContainsWard:->];

            for ward in wards {

                if ward.ward_id == self.ward_id {
                    target_ward = ward;
                    break;
                }
            }

            if target_ward is not None {
                break;
            }
        }

        if target_ward is not None {
            break;
        }
    }

    # Step 3: Check whether the Market exists
    if target_market is None {

        report {
            "message": "Market not found",
            "linked": False
        };

    } elif target_ward is None {

        # Step 4: Check whether the Ward exists
        report {
            "message": "Ward not found",
            "linked": False
        };

    } else {

        # Step 5: Find existing Ward assignments
        current_wards = [target_market <-:Hosts:<-];

        # Step 6: Check whether Market already has a Ward
        if len(current_wards) > 0 {

            already_linked = False;

            for ward in current_wards {

                if ward.ward_id == self.ward_id {
                    already_linked = True;
                    break;
                }
            }

            # Step 7: Handle existing relationship
            if already_linked {

                report {
                    "message": "Market is already linked to this Ward",
                    "linked": True
                };

            } else {

                # Prevent conflicting Ward assignment
                report {
                    "message": "Market is already assigned to another Ward",
                    "linked": False
                };
            }

        } else {

            # Step 8: Create relationship only if unassigned
            target_ward +>:Hosts:+> target_market;

            report {
                "message": "Market linked to Ward successfully",
                "market_name": target_market.market_name,
                "ward_name": target_ward.ward_name,
                "linked": True
            };
        }
    }
}

# Implementation of list_markets_by_ward

impl list_markets_by_ward.list_all {

    # Step 1: Retrieve counties connected to root
    counties = [root -->][?:County];

    found = False;

    # Step 2: Examine each County
    for county in counties {

        # Step 3: Retrieve its SubCounties
        subcounties = [county ->:ContainsSubCounty:->];

        for subcounty in subcounties {

            # Step 4: Retrieve its Wards
            wards = [subcounty ->:ContainsWard:->];

            for ward in wards {

                if ward.ward_id == self.ward_id {

                    found = True;

                    # Step 5: Traverse Hosts edges
                    markets = [ward ->:Hosts:->];

                    # Step 6: Report the markets
                    report {
                        "message": "Markets retrieved successfully",
                        "county_name": county.county_name,
                        "subcounty_name": subcounty.subcounty_name,
                        "ward_name": ward.ward_name,
                        "markets": markets
                    };

                    break;
                }
            }

            if found {
                break;
            }
        }

        if found {
            break;
        }
    }

    # Step 7: Handle missing Ward
    if not found {
        report {
            "message": "Ward not found",
            "markets": []
        };
    }
}

# Implementation of list_markets_by_subcounty

impl list_markets_by_subcounty.list_all {

    # Step 1: Retrieve Counties connected to root
    counties = [root -->][?:County];

    found = False;

    # Step 2: Search through Counties
    for county in counties {

        # Step 3: Retrieve SubCounties
        subcounties = [county ->:ContainsSubCounty:->];

        for subcounty in subcounties {

            if subcounty.subcounty_id == self.subcounty_id {

                found = True;

                # Step 4: Prepare an empty list
                markets_list: list[Market] = [];

                # Step 5: Retrieve Wards
                wards = [subcounty ->:ContainsWard:->];

                # Step 6: Retrieve Markets in each Ward
                for ward in wards {

                    markets = [ward ->:Hosts:->];

                    for market in markets {
                        markets_list.append(market);
                    }
                }

                # Step 7: Report the results
                report {
                    "message": "Markets retrieved successfully",
                    "county_name": county.county_name,
                    "subcounty_name": subcounty.subcounty_name,
                    "markets": markets_list
                };

                break;
            }
        }

        if found {
            break;
        }
    }

    # Step 8: Handle missing SubCounty
    if not found {
        report {
            "message": "SubCounty not found",
            "markets": []
        };
    }
}

# Implementation of list_markets_by_county

impl list_markets_by_county.list_all {

    # Step 1: Retrieve Counties connected to root
    counties = [root -->][?:County];

    found = False;

    # Step 2: Search for the requested County
    for county in counties {

        if county.county_id == self.county_id {

            found = True;

            # Step 3: Prepare an empty Market list
            markets_list: list[Market] = [];

            # Step 4: Retrieve SubCounties
            subcounties = [county ->:ContainsSubCounty:->];

            # Step 5: Examine each SubCounty
            for subcounty in subcounties {

                # Step 6: Retrieve Wards
                wards = [subcounty ->:ContainsWard:->];

                # Step 7: Examine each Ward
                for ward in wards {

                    # Step 8: Retrieve Markets
                    markets = [ward ->:Hosts:->];

                    # Step 9: Add Markets to our list
                    for market in markets {
                        markets_list.append(market);
                    }
                }
            }

            # Step 10: Report the results
            report {
                "message": "Markets retrieved successfully",
                "county_name": county.county_name,
                "markets": markets_list
            };

            break;
        }
    }

    # Step 11: Handle missing County
    if not found {
        report {
            "message": "County not found",
            "markets": []
        };
    }
}

# Lesson 29: Controlled Market Reassignment

impl reassign_market_to_ward.reassign {
    

    clean_reason = self.reason.strip();

    if not clean_reason {

        report {
            "message": "Reassignment reason is required",
            "reassigned": False
        };

    } else {

        # Place all existing reassignment logic here.
        # This includes finding the Market,
        # validating Wards, deleting the old edge,
        # and creating the new edge.

    


    # Step 1: Find the Market
    markets = [root -->][?:Market];

    target_market: Market | None = None;

    for market in markets {
        if market.market_id == self.market_id {
            target_market = market;
            break;
        }
    }

    # Step 2: Check whether Market exists
    if target_market is None {

        report {
            "message": "Market not found",
            "reassigned": False
        };

    } else {

        # Step 3: Find current Ward assignments
        current_wards = [target_market <-:Hosts:<-];

        # Step 4: Check assignment count
        if len(current_wards) == 0 {

            report {
                "message": "Market has no Ward assignment",
                "reassigned": False
            };

        } elif len(current_wards) > 1 {

            report {
                "message": "Market has multiple Ward assignments",
                "reassigned": False
            };

        } else {

            # Step 5: Identify current Ward
            old_ward = current_wards[0];

            # Step 6: Verify supplied current Ward
            if old_ward.ward_id != self.current_ward_id {

                report {
                    "message": "Current Ward ID does not match",
                    "reassigned": False
                };

            } elif self.current_ward_id == self.new_ward_id {

                report {
                    "message": "Market is already assigned to this Ward",
                    "reassigned": False
                };

            } else {

                # Step 7: Find proposed new Ward
                counties = [root -->][?:County];

                new_ward: Ward | None = None;

                for county in counties {

                    subcounties = [
                        county ->:ContainsSubCounty:->
                    ];

                    for subcounty in subcounties {

                        wards = [
                            subcounty ->:ContainsWard:->
                        ];

                        for ward in wards {

                            if ward.ward_id == self.new_ward_id {
                                new_ward = ward;
                                break;
                            }
                        }

                        if new_ward is not None {
                            break;
                        }
                    }

                    if new_ward is not None {
                        break;
                    }
                }

                # Step 8: Validate destination Ward
                if new_ward is None {

                    report {
                        "message": "New Ward not found",
                        "reassigned": False
                    };

                } else {

                    # Step 9: Find the old Hosts edge
                    old_edges = [
                        edge old_ward ->:Hosts:-> target_market
                    ];

                    if len(old_edges) != 1 {

                        report {
                            "message": "Existing Hosts edge is inconsistent",
                            "reassigned": False
                        };

                    } else {

                        # Step 10: Remove old relationship
                        for old_edge in old_edges {
                            del old_edge;
                        }

                        # Step 11: Create new relationship
                        new_ward +>:Hosts:+> target_market;
                        
                        
                        # Generate a unique audit ID
                        new_audit_id = str(uuid.uuid4());
                        # Generate UTC timestamp
                        audit_timestamp = datetime.now(timezone.utc).isoformat();

                      # Create audit record
                       audit_record = MarketWardAudit(
                        audit_id=new_audit_id,
                           market_id=target_market.market_id,
                           previous_ward_id=old_ward.ward_id,
                              new_ward_id=new_ward.ward_id,
                            timestamp=audit_timestamp,
                            performed_by="system",
                            reason=clean_reason                                                    );
                            # Connect audit record to graph root
                            root ++> audit_record;
                                                    # Step 12: Report success
                        report {
                            "message": "Market reassigned successfully",
                            "market_id": target_market.market_id,
                            "market_name": target_market.market_name,
                            "previous_ward": old_ward.ward_name,
                            "new_ward": new_ward.ward_name,
                             "timestamp": audit_timestamp,
                            "reassigned": True
                        };
                    }
                }
            }
        }
    }
}
}