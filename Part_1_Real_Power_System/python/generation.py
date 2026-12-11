# Electricity Generation Records

generation_records = [
    {
        "record_id": "G001",
        "unit_id": "U001",
        "generated_mw": 220
    },
    {
        "record_id": "G002",
        "unit_id": "U002",
        "generated_mw": 210
    }
]


def get_total_generation():
    total = 0

    for record in generation_records:
        total += record["generated_mw"]

    return total