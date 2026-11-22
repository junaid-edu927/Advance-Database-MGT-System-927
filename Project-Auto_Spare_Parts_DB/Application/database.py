import mysql.connector

def get_db_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="your_mysql_password", # Change to your actual password
        database="autosparepartsdb"
    )

def fetch_available_parts():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT part_name, category, price, stock_quantity FROM Parts WHERE stock_quantity > 0 ORDER BY part_name ASC")
        return cursor.fetchall()
    finally:
        cursor.close()
        conn.close()

def fetch_sales_with_customers():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT s.sale_id, c.name AS customer_name, s.sale_date, s.total_amount FROM Sales s JOIN Customers c ON s.customer_id = c.customer_id")
        return cursor.fetchall()
    finally:
        cursor.close()
        conn.close()

def fetch_parts_by_manufacturer(manufacturer="Bosch"):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT part_name, category, price, manufacturer FROM Parts WHERE manufacturer = %s", (manufacturer,))
        return cursor.fetchall()
    finally:
        cursor.close()
        conn.close()

def fetch_recent_sales(limit=5):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT sale_id, customer_id, user_id, sale_date, total_amount FROM Sales ORDER BY sale_date DESC LIMIT %s", (limit,))
        return cursor.fetchall()
    finally:
        cursor.close()
        conn.close()

# --- NEW FUNCTION FOR CUSTOM QUERY ---
def execute_sql_file(file_path="query.sql"):
    """Reads and executes a SQL query from a specified file."""
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        with open(file_path, 'r') as file:
            sql_query = file.read().strip()
        
        if sql_query:
            cursor.execute(sql_query)
            # fetchall works for SELECT, for INSERT/UPDATE use conn.commit()
            if cursor.description: 
                return cursor.fetchall()
            return []
        return []
    finally:
        cursor.close()
        conn.close()