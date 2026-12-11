# Electricity Demand Information

demand_records = [
    {
        "demand_id": "D001",
        "area_id": "A001",
        "area_name": "Mirpur",
        "demand_mw": 150
    },
    {
        "demand_id": "D002",
        "area_id": "A002",
        "area_name": "Uttara",
        "demand_mw": 120
    }
]


# Consumer Information

consumers = [
    {
        "consumer_id": "C001",
        "consumer_name": "Mirpur Residential Area",
        "area_id": "A001",
        "consumer_type": "Residential"
    },
    {
        "consumer_id": "C002",
        "consumer_name": "Uttara Commercial Area",
        "area_id": "A002",
        "consumer_type": "Commercial"
    }
]


# Calculate Total Demand

def get_total_demand():
    total = 0

    for record in demand_records:
        total += record["demand_mw"]

    return total