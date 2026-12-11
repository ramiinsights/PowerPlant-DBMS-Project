# Main Power System Program

from power_plant import power_plant, generating_units, fuel
from generation import generation_records, get_total_generation
from transmission import transmission_line
from substation import grid_substation, distribution_substation
from distribution import feeders, areas
from demand import demand_records, consumers, get_total_demand


# Calculate total generation and demand

total_generation = get_total_generation()
total_demand = get_total_demand()

available_power = total_generation - total_demand


# Power Plant Information

print("=" * 50)
print("POWER PLANT INFORMATION")
print("=" * 50)

print("Plant ID:", power_plant["plant_id"])
print("Plant Name:", power_plant["plant_name"])
print("Location:", power_plant["location"])
print("Fuel Type:", power_plant["fuel_type"])
print("Capacity:", power_plant["capacity_mw"], "MW")
print("Status:", power_plant["status"])


# Generation Information

print("\n" + "=" * 50)
print("POWER GENERATION")
print("=" * 50)

for record in generation_records:
    print(
        record["unit_id"],
        "Generated:",
        record["generated_mw"],
        "MW"
    )

print("Total Generation:", total_generation, "MW")


# Transmission Information

print("\n" + "=" * 50)
print("TRANSMISSION")
print("=" * 50)

print("Voltage:", transmission_line["voltage_kv"], "kV")
print("Distance:", transmission_line["distance_km"], "km")
print("Status:", transmission_line["status"])


# Substation Information

print("\n" + "=" * 50)
print("SUBSTATION")
print("=" * 50)

print(
    "Grid Substation:",
    grid_substation["name"]
)

print(
    "Voltage:",
    grid_substation["voltage_in_kv"],
    "kV ->",
    grid_substation["voltage_out_kv"],
    "kV"
)

print(
    "Distribution Substation:",
    distribution_substation["name"]
)

print(
    "Voltage:",
    distribution_substation["voltage_in_kv"],
    "kV ->",
    distribution_substation["voltage_out_kv"],
    "kV"
)


# Distribution Information

print("\n" + "=" * 50)
print("DISTRIBUTION")
print("=" * 50)

for feeder in feeders:
    print(
        feeder["feeder_id"],
        "->",
        feeder["area"],
        "|",
        feeder["voltage_kv"],
        "kV"
    )


# Demand Information

print("\n" + "=" * 50)
print("ELECTRICITY DEMAND")
print("=" * 50)

for record in demand_records:
    print(
        record["area_name"],
        "Demand:",
        record["demand_mw"],
        "MW"
    )

print("Total Demand:", total_demand, "MW")


# Power Balance

print("\n" + "=" * 50)
print("POWER BALANCE")
print("=" * 50)

print("Total Generation:", total_generation, "MW")
print("Total Demand:", total_demand, "MW")

if available_power >= 0:
    print("Available Power:", available_power, "MW")
    print("System Status: SUPPLY AVAILABLE")
else:
    print("Power Shortage:", abs(available_power), "MW")
    print("System Status: POWER SHORTAGE")


# Plant Utilization

utilization = (
    total_generation / power_plant["capacity_mw"]
) * 100

print("Plant Utilization:", round(utilization, 2), "%")

print("\n" + "=" * 50)
print("POWER SYSTEM FLOW COMPLETED")
print("=" * 50)