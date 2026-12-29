# Locations API implementations

# Create County with duplicate prevention

impl create_county.create {

    # Step 1: Clean the County name
    clean_name = self.county_name.strip();

    # Step 2: Validate the name
    if not clean_name {

        report {
            "message": "County validation failed",
            "error": "County name cannot be empty",
            "county": None
        };

    } else {

        # Step 3: Retrieve existing Counties
        counties = [root -->][?:County];

        duplicate = False;

        # Step 4: Check for duplicate names
        for county in counties {

            if county.county_name.strip().lower() == clean_name.lower() {
                duplicate = True;
                break;
            }
        }

        # Step 5: Reject duplicates
        if duplicate {

            report {
                "message": "County already exists",
                "county": None
            };

        } else {

            # Step 6: Generate County ID
            new_id = str(uuid.uuid4());

            # Step 7: Create County node
            county = County(
                county_id=new_id,
                county_name=clean_name,
                county_status=self.county_status
            );

            # Step 8: Connect County to root
            root ++> county;

            # Step 9: Report success
            report {
                "message": "County created successfully",
                "county": county
            };
        }
    }
}

# Create sub-county implementation

# Create SubCounty with duplicate prevention

impl create_subcounty.create {

    # Step 1: Clean the SubCounty name
    clean_name = self.subcounty_name.strip();

    # Step 2: Validate the name
    if not clean_name {

        report {
            "message": "SubCounty validation failed",
            "error": "SubCounty name cannot be empty",
            "subcounty": None
        };

    } else {

        # Step 3: Retrieve Counties connected to root
        counties = [root -->][?:County];

        found = False;

        # Step 4: Find the parent County
        for county in counties {

            if county.county_id == self.county_id {

                found = True;

                # Step 5: Retrieve existing SubCounties
                subcounties = [county ->:ContainsSubCounty:->];

                duplicate = False;

                # Step 6: Check for duplicate names
                for subcounty in subcounties {

                    if subcounty.subcounty_name.strip().lower() == clean_name.lower() {
                        duplicate = True;
                        break;
                    }
                }

                # Step 7: Reject duplicates
                if duplicate {

                    report {
                        "message": "SubCounty already exists in this County",
                        "subcounty": None
                    };

                } else {

                    # Step 8: Generate SubCounty ID
                    new_id = str(uuid.uuid4());

                    # Step 9: Create SubCounty node
                    subcounty = SubCounty(
                        subcounty_id=new_id,
                        subcounty_name=clean_name,
                        subcounty_status=self.subcounty_status
                    );

                    # Step 10: Connect County to SubCounty
                    county +>:ContainsSubCounty:+> subcounty;

                    # Step 11: Report success
                    report {
                        "message": "SubCounty created successfully",
                        "county_name": county.county_name,
                        "subcounty": subcounty
                    };
                }

                break;
            }
        }

        # Step 12: Handle missing parent County
        if not found {

            report {
                "message": "Parent County not found",
                "subcounty": None
            };
        }
    }
}

# List sub-counties implementation

impl list_subcounties.list_all {

    # Step 1: Find County nodes connected to root
    counties = [root -->][?:County];

    found = False;

    # Step 2: Find the requested county
    for county in counties {

        if county.county_id == self.county_id {

            found = True;

            # Step 3: Traverse ContainsSubCounty edges
            subcounties = [county ->:ContainsSubCounty:->];

            # Step 4: Report connected sub-counties
            report {
                "message": "SubCounties retrieved successfully",
                "county_name": county.county_name,
                "subcounties": subcounties
            };

            break;
        }
    }

    # Step 5: Handle a missing parent county
    if not found {
        report {
            "message": "County not found",
            "subcounties": []
        };
    }
}

# Implementation of create_ward

# Create Ward with duplicate prevention

impl create_ward.create {

    # Step 1: Clean the Ward name
    clean_name = self.ward_name.strip();

    # Step 2: Validate the name
    if not clean_name {

        report {
            "message": "Ward validation failed",
            "error": "Ward name cannot be empty",
            "ward": None
        };

    } else {

        # Step 3: Retrieve Counties
        counties = [root -->][?:County];

        found = False;

        # Step 4: Search through Counties
        for county in counties {

            # Retrieve SubCounties
            subcounties = [county ->:ContainsSubCounty:->];

            for subcounty in subcounties {

                # Step 5: Find the parent SubCounty
                if subcounty.subcounty_id == self.subcounty_id {

                    found = True;

                    # Step 6: Retrieve existing Wards
                    wards = [subcounty ->:ContainsWard:->];

                    duplicate = False;

                    # Step 7: Check for duplicate names
                    for ward in wards {

                        if ward.ward_name.strip().lower() == clean_name.lower() {
                            duplicate = True;
                            break;
                        }
                    }

                    # Step 8: Reject duplicates
                    if duplicate {

                        report {
                            "message": "Ward already exists in this SubCounty",
                            "ward": None
                        };

                    } else {

                        # Step 9: Generate Ward ID
                        new_id = str(uuid.uuid4());

                        # Step 10: Create Ward node
                        ward = Ward(
                            ward_id=new_id,
                            ward_name=clean_name,
                            ward_status=self.ward_status
                        );

                        # Step 11: Connect SubCounty to Ward
                        subcounty +>:ContainsWard:+> ward;

                        # Step 12: Report success
                        report {
                            "message": "Ward created successfully",
                            "county_name": county.county_name,
                            "subcounty_name": subcounty.subcounty_name,
                            "ward": ward
                        };
                    }

                    break;
                }
            }

            if found {
                break;
            }
        }

        # Step 13: Handle missing parent SubCounty
        if not found {

            report {
                "message": "Parent SubCounty not found",
                "ward": None
            };
        }
    }
}

# Implementation of list_wards

impl list_wards.list_all {

    # Step 1: Retrieve counties connected to root
    counties = [root -->][?:County];

    found = False;

    # Step 2: Examine each County
    for county in counties {

        # Step 3: Retrieve its SubCounties
        subcounties = [county ->:ContainsSubCounty:->];

        # Step 4: Find the requested SubCounty
        for subcounty in subcounties {

            if subcounty.subcounty_id == self.subcounty_id {

                found = True;

                # Step 5: Traverse ContainsWard edges
                wards = [subcounty ->:ContainsWard:->];

                # Step 6: Report the Wards
                report {
                    "message": "Wards retrieved successfully",
                    "county_name": county.county_name,
                    "subcounty_name": subcounty.subcounty_name,
                    "wards": wards
                };

                break;
            }
        }

        # Stop searching once SubCounty is found
        if found {
            break;
        }
    }

    # Step 7: Handle missing SubCounty
    if not found {
        report {
            "message": "SubCounty not found",
            "wards": []
        };
    }
}