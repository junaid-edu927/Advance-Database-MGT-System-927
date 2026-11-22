import streamlit as st
import database as db

# Page Configuration
st.set_page_config(page_title="Auto Parts DBMS", page_icon="🚗", layout="wide")

# Sidebar Navigation
st.sidebar.title("Navigation")
menu = st.sidebar.radio("Go to", [
    "Dashboard", 
    "Available Inventory", 
    "Manufacturer Search", 
    "Sales History",
    "Custom SQL Query" # <-- New Menu Option
])

st.title("🚗 Auto Spare Parts Management System")

if menu == "Dashboard":
    st.header("Recent Sales Transactions")
    recent_sales = db.fetch_recent_sales(limit=10)
    st.dataframe(recent_sales, use_container_width=True) if recent_sales else st.info("No recent sales found.")

elif menu == "Available Inventory":
    st.header("Parts Currently in Stock")
    parts = db.fetch_available_parts()
    st.dataframe(parts, use_container_width=True) if parts else st.warning("No parts currently in stock.")

elif menu == "Manufacturer Search":
    st.header("Search Parts by Manufacturer")
    mfr_input = st.text_input("Enter Manufacturer Name:", value="Bosch")
    if st.button("Search"):
        parts = db.fetch_parts_by_manufacturer(mfr_input)
        st.dataframe(parts, use_container_width=True) if parts else st.warning(f"No parts found for: {mfr_input}")

elif menu == "Sales History":
    st.header("All Sales with Customer Details")
    sales = db.fetch_sales_with_customers()
    st.dataframe(sales, use_container_width=True) if sales else st.info("No sales records found.")

# --- NEW SECTION FOR CUSTOM QUERY ---
elif menu == "Custom SQL Query":
    st.header("Execute Custom Query")
    st.info("Write your SQL query inside the `query.sql` file in your project folder, then click the button below to run it.")
    
    if st.button("Run query.sql"):
        try:
            results = db.execute_sql_file("query.sql")
            if results:
                st.success("Query executed successfully!")
                st.dataframe(results, use_container_width=True)
            else:
                st.success("Query executed successfully (no rows returned).")
        except FileNotFoundError:
            st.error("Error: `query.sql` file not found in the project directory.")
        except Exception as e:
            st.error(f"SQL Error: {e}")

# use command
# streamlit run app.py