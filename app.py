
import os
import csv
import io
from datetime import date
from functools import wraps

from flask import (
    Flask, render_template, request, redirect,
    url_for, flash, session, Response
)

from dotenv import load_dotenv
from werkzeug.security import (
    check_password_hash,
    generate_password_hash
)

from db import get_connection


# -------------------------------
# Application Configuration
# -------------------------------

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY")

if not app.secret_key:
    raise RuntimeError("FLASK_SECRET_KEY is missing from .env file")


# -------------------------------
# Prevent Browser Page Caching
# -------------------------------

@app.after_request
def prevent_cache(response):
    response.headers["Cache-Control"] = (
        "no-store, no-cache, must-revalidate, private"
    )
    response.headers["Pragma"] = "no-cache"
    response.headers["Expires"] = "0"
    return response


# -------------------------------
# Database Helper Functions
# -------------------------------

def query_all(sql, params=()):
    conn = get_connection()

    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            return cur.fetchall()
    finally:
        conn.close()


def query_one(sql, params=()):
    rows = query_all(sql, params)
    return rows[0] if rows else {}


# -------------------------------
# Authentication Decorators
# -------------------------------

def login_required(function):
    @wraps(function)
    def wrapper(*args, **kwargs):

        if "user_id" not in session and "admin_id" not in session:
            flash("Please login first.")
            return redirect(url_for("login"))

        return function(*args, **kwargs)

    return wrapper


def admin_required(function):
    @wraps(function)
    def wrapper(*args, **kwargs):

        if "admin_id" not in session:
            flash("Please login as admin first.")
            return redirect(url_for("admin_login"))

        return function(*args, **kwargs)

    return wrapper


# -------------------------------
# User Registration
# -------------------------------

@app.route("/register", methods=["GET", "POST"])
def register():

    if "user_id" in session or "admin_id" in session:
        return redirect(url_for("dashboard"))

    if request.method == "POST":

        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        confirm_password = request.form.get("confirm_password", "")

        if len(username) < 3 or len(username) > 50:
            flash("Username must be between 3 and 50 characters.")
            return render_template("register.html")

        if len(password) < 8:
            flash("Password must contain at least 8 characters.")
            return render_template("register.html")

        if password != confirm_password:
            flash("Passwords do not match.")
            return render_template("register.html")

        existing_user = query_one(
            "SELECT user_id FROM users WHERE username = %s",
            (username,)
        )

        if existing_user:
            flash("This username is already registered.")
            return render_template("register.html")

        password_hash = generate_password_hash(password)

        conn = get_connection()

        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO users (username, password_hash)
                    VALUES (%s, %s)
                    """,
                    (username, password_hash)
                )

            conn.commit()

            flash("Registration successful. Please login.")
            return redirect(url_for("login"))

        except Exception:
            conn.rollback()
            app.logger.exception("User registration failed.")
            flash("Registration failed. Please try another username.")

        finally:
            conn.close()

    return render_template("register.html")


# -------------------------------
# User Login
# -------------------------------

@app.route("/login", methods=["GET", "POST"])
def login():

    if "user_id" in session or "admin_id" in session:
        return redirect(url_for("dashboard"))

    if request.method == "POST":

        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        user = query_one(
            """
            SELECT user_id, username, password_hash
            FROM users
            WHERE username = %s
            """,
            (username,)
        )

        if user and check_password_hash(
            user["password_hash"], password
        ):

            session.clear()
            session["user_id"] = user["user_id"]
            session["username"] = user["username"]

            flash("Login successful!")
            return redirect(url_for("dashboard"))

        flash("Invalid username or password.")

    return render_template("login.html")


# -------------------------------
# User Logout
# -------------------------------

@app.route("/logout", methods=["POST"])
@login_required
def logout():

    session.clear()

    flash("You have logged out successfully.")
    return redirect(url_for("login"))


# -------------------------------
# Admin Login
# -------------------------------

@app.route("/admin/login", methods=["GET", "POST"])
def admin_login():

    if "admin_id" in session:
        return redirect(url_for("admin_panel"))

    if request.method == "POST":

        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        admin = query_one(
            """
            SELECT admin_id, username, password_hash
            FROM admin_users
            WHERE username = %s
            """,
            (username,)
        )

        if admin and check_password_hash(
            admin["password_hash"], password
        ):

            session.clear()

            session["admin_id"] = admin["admin_id"]
            session["admin_username"] = admin["username"]

            flash("Admin login successful!")
            return redirect(url_for("admin_panel"))

        flash("Invalid admin username or password.")

    return render_template("admin_login.html")


# -------------------------------
# Admin Logout
# -------------------------------

@app.route("/admin/logout", methods=["POST"])
@admin_required
def admin_logout():

    session.clear()

    flash("Admin logged out successfully.")
    return redirect(url_for("admin_login"))


# -------------------------------
# Record ID Generator
# -------------------------------

def get_next_record_id(cursor, table_name, id_column, prefix):

    sql = f"""
        SELECT MAX(CAST(SUBSTRING({id_column}, 2) AS UNSIGNED)) AS max_id
        FROM {table_name}
        WHERE {id_column} REGEXP %s
    """

    cursor.execute(sql, (f"^{prefix}[0-9]+$",))
    result = cursor.fetchone()

    next_number = (result["max_id"] or 0) + 1

    return f"{prefix}{next_number:03d}"


# -------------------------------
# Save or Update Daily Records
# -------------------------------

def save_daily_record(
    cursor,
    table_name,
    id_column,
    prefix,
    reference_column,
    reference_id,
    value,
    entry_date,
    value_column
):

    sql = f"""
        SELECT {id_column}
        FROM {table_name}
        WHERE {reference_column} = %s
          AND {value_column.replace('demand_mw', 'demand_date').replace('generation_mw', 'generation_date')} = %s
        LIMIT 1
    """

    cursor.execute(sql, (reference_id, entry_date))
    existing = cursor.fetchone()

    if existing:

        cursor.execute(
            f"""
            UPDATE {table_name}
            SET {value_column} = %s
            WHERE {id_column} = %s
            """,
            (value, existing[id_column])
        )

    else:

        new_id = get_next_record_id(
            cursor,
            table_name,
            id_column,
            prefix
        )

        if table_name == "generation_record":
            cursor.execute(
                """
                INSERT INTO generation_record
                    (generation_id, unit_id, generation_mw, generation_date)
                VALUES (%s, %s, %s, %s)
                """,
                (new_id, reference_id, value, entry_date)
            )

        elif table_name == "demand_record":
            cursor.execute(
                """
                INSERT INTO demand_record
                    (demand_id, area_id, demand_mw, demand_date)
                VALUES (%s, %s, %s, %s)
                """,
                (new_id, reference_id, value, entry_date)
            )


# -------------------------------
# Admin Daily Data Entry
# -------------------------------

@app.route("/admin/panel", methods=["GET", "POST"])
@admin_required
def admin_panel():

    if request.method == "POST":

        entry_date_text = request.form.get("entry_date", "").strip()

        fields = [
            "u001_generation",
            "u002_generation",
            "mirpur_demand",
            "uttara_demand"
        ]

        try:

            entry_date = date.fromisoformat(entry_date_text)

            values = {}

            for field in fields:

                raw_value = request.form.get(field, "").strip()

                if not raw_value:
                    raise ValueError("All four values are required.")

                number = int(raw_value)

                if number < 0:
                    raise ValueError("Values cannot be negative.")

                values[field] = number

            conn = get_connection()

            try:

                with conn.cursor() as cur:

                    # U001 Generation
                    save_daily_record(
                        cur,
                        "generation_record",
                        "generation_id",
                        "G",
                        "unit_id",
                        "U001",
                        values["u001_generation"],
                        entry_date,
                        "generation_mw"
                    )

                    # U002 Generation
                    save_daily_record(
                        cur,
                        "generation_record",
                        "generation_id",
                        "G",
                        "unit_id",
                        "U002",
                        values["u002_generation"],
                        entry_date,
                        "generation_mw"
                    )

                    # Mirpur Demand
                    save_daily_record(
                        cur,
                        "demand_record",
                        "demand_id",
                        "D",
                        "area_id",
                        "A001",
                        values["mirpur_demand"],
                        entry_date,
                        "demand_mw"
                    )

                    # Uttara Demand
                    save_daily_record(
                        cur,
                        "demand_record",
                        "demand_id",
                        "D",
                        "area_id",
                        "A002",
                        values["uttara_demand"],
                        entry_date,
                        "demand_mw"
                    )

                conn.commit()

                flash("Daily generation and demand data saved successfully.")

            except Exception:
                conn.rollback()
                raise

            finally:
                conn.close()

        except ValueError as error:
            flash(str(error))

        except Exception:
            app.logger.exception("Daily data save failed.")
            flash("Could not save daily data. Please check the database.")

        return redirect(url_for("admin_panel"))

    return render_template("admin_panel.html")


# -------------------------------
# Main Dashboard
# -------------------------------

@app.route("/")
@login_required
def dashboard():

    kpis = {
        "plants": query_one(
            "SELECT COUNT(*) AS n FROM power_plant"
        ).get("n", 0),

        "capacity": query_one(
            "SELECT COALESCE(SUM(capacity_mw), 0) AS n FROM power_plant"
        ).get("n", 0),

        "demand": query_one(
            "SELECT COALESCE(SUM(demand_mw), 0) AS n FROM demand_record"
        ).get("n", 0),

        "units": query_one(
            "SELECT COUNT(*) AS n FROM generating_unit"
        ).get("n", 0),

        "lines": query_one(
            "SELECT COUNT(*) AS n FROM transmission_line"
        ).get("n", 0),

        "substations": query_one(
            "SELECT COUNT(*) AS n FROM substation"
        ).get("n", 0),
    }

    latest_generation = query_all("""
        SELECT gr.generation_id, gu.unit_name, pp.plant_name,
               gr.generation_mw, gr.generation_date
        FROM generation_record gr
        JOIN generating_unit gu ON gr.unit_id = gu.unit_id
        JOIN power_plant pp ON gu.plant_id = pp.plant_id
        ORDER BY gr.generation_date DESC, gr.generation_id DESC
        LIMIT 8
    """)

    demand_by_area = query_all("""
        SELECT a.area_name,
               COALESCE(SUM(dr.demand_mw), 0) AS demand_mw
        FROM area a
        LEFT JOIN demand_record dr ON a.area_id = dr.area_id
        GROUP BY a.area_id, a.area_name
        ORDER BY a.area_name
    """)

    generation_by_date = query_all("""
        SELECT generation_date,
               SUM(generation_mw) AS recorded_mw
        FROM generation_record
        GROUP BY generation_date
        ORDER BY generation_date
    """)

    return render_template(
        "dashboard.html",
        kpis=kpis,
        latest_generation=latest_generation,
        demand_by_area=demand_by_area,
        generation_by_date=generation_by_date
    )


# -------------------------------
# Plants
# -------------------------------

@app.route("/plants")
@login_required
def plants():

    rows = query_all("""
        SELECT plant_id, plant_name, location,
               fuel_type, capacity_mw, status
        FROM power_plant
        ORDER BY plant_name
    """)

    return render_template("plants.html", rows=rows)


# -------------------------------
# Generation
# -------------------------------

@app.route("/generation")
@login_required
def generation():

    rows = query_all("""
        SELECT gr.generation_id, gr.unit_id,
               gu.unit_name, gr.generation_mw,
               gr.generation_date
        FROM generation_record gr
        JOIN generating_unit gu ON gr.unit_id = gu.unit_id
        ORDER BY gr.generation_date DESC, gr.generation_id DESC
    """)

    return render_template("generation.html", rows=rows)


# -------------------------------
# Distribution
# -------------------------------

@app.route("/distribution")
@login_required
def distribution():

    rows = query_all("""
        SELECT a.area_id, a.area_name,
               df.feeder_name, s.substation_name,
               COALESCE(SUM(dr.demand_mw), 0) AS demand_mw
        FROM area a
        JOIN distribution_feeder df
            ON a.feeder_id = df.feeder_id
        JOIN substation s
            ON df.substation_id = s.substation_id
        LEFT JOIN demand_record dr
            ON a.area_id = dr.area_id
        GROUP BY a.area_id, a.area_name,
                 df.feeder_name, s.substation_name
        ORDER BY a.area_name
    """)

    return render_template("distribution.html", rows=rows)


# -------------------------------
# Maintenance and Outage
# -------------------------------

@app.route("/maintenance")
@login_required
def maintenance():

    maintenance_rows = query_all("""
        SELECT m.maintenance_id, gu.unit_name,
               m.maintenance_type, m.start_date,
               m.end_date, m.status
        FROM maintenance m
        JOIN generating_unit gu
            ON m.unit_id = gu.unit_id
        ORDER BY m.start_date DESC
    """)

    outage_rows = query_all("""
        SELECT o.outage_id, gu.unit_name,
               o.outage_reason, o.start_time,
               o.end_time, o.status
        FROM outage o
        JOIN generating_unit gu
            ON o.unit_id = gu.unit_id
        ORDER BY o.start_time DESC
    """)

    return render_template(
        "maintenance.html",
        maintenance_rows=maintenance_rows,
        outage_rows=outage_rows
    )


# -------------------------------
# Admin-only Audit History
# -------------------------------

@app.route("/audit")
@admin_required
def audit():

    rows = query_all("""
        SELECT log_id, generation_id, unit_id,
               generation_mw, action_type
        FROM generation_audit_log
        ORDER BY log_id DESC
    """)

    return render_template("audit.html", rows=rows)


# -------------------------------
# Export Generation CSV
# -------------------------------

@app.route("/export/generation.csv")
@admin_required
def export_generation():

    rows = query_all("""
        SELECT generation_id, unit_id,
               generation_mw, generation_date
        FROM generation_record
        ORDER BY generation_date DESC, generation_id DESC
    """)

    output = io.StringIO()
    writer = csv.writer(output)

    writer.writerow([
        "generation_id",
        "unit_id",
        "generation_mw",
        "generation_date"
    ])

    for row in rows:
        writer.writerow([
            row["generation_id"],
            row["unit_id"],
            row["generation_mw"],
            row["generation_date"]
        ])

    return Response(
        output.getvalue(),
        mimetype="text/csv",
        headers={
            "Content-Disposition":
            "attachment; filename=generation_records.csv"
        }
    )


# -------------------------------
# Error Handler
# -------------------------------

@app.errorhandler(Exception)
def handle_error(error):

    app.logger.exception("Dashboard error: %s", error)

    return render_template(
        "error.html",
        message=str(error)
    ), 500


# -------------------------------
# Run Application
# -------------------------------

if __name__ == "__main__":
    app.run(debug=True)
