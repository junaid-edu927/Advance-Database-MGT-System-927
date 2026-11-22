import streamlit as st
import pandas as pd
import database as db

# Page Configuration
st.set_page_config(page_title="Auto Parts DBMS", page_icon="🚗", layout="wide")

# Title
st.title("🚗 Auto Spare Parts Management System")
st.markdown("---")

# Sidebar Navigation
menu = st.sidebar.selectbox("Select a Query", [
    "1. Available Parts",
    "2. Sales with Customers",
    "3. Parts by Manufacturer",
    "4. Recent Sales"
])

# --- Query 1: Available Parts ---
if menu == "1. Available Parts":
    st.header("Parts with Stock > 0")
    data = db.fetch_available_parts()
    if data:
        st.dataframe(pd.DataFrame(data), use_container_width=True, hide_index=True)
    else:
        st.info("No available parts found.")

# --- Query 2: Sales with Customers ---
elif menu == "2. Sales with Customers":
    st.header("Sales Details & Customer Names")
    data = db.fetch_sales_with_customers()
    if data:
        st.dataframe(pd.DataFrame(data), use_container_width=True, hide_index=True)
    else:
        st.info("No sales records found.")

# --- Query 3: Parts by Manufacturer ---
elif menu == "3. Parts by Manufacturer":
    st.header("Parts by Manufacturer")
    manufacturer = st.text_input("Enter Manufacturer Name:", value="Bosch")
    if st.button("Search Parts"):
        data = db.fetch_parts_by_manufacturer(manufacturer)
        if data:
            st.dataframe(pd.DataFrame(data), use_container_width=True, hide_index=True)
        else:
            st.warning(f"No parts found for manufacturer: {manufacturer}")

# --- Query 4: Recent Sales ---
elif menu == "4. Recent Sales":
    st.header("Recent Sales Transactions")
    limit = st.number_input("Number of recent sales to show:", min_value=1, max_value=100, value=5)
    if st.button("Fetch Sales"):
        data = db.fetch_recent_sales(limit)
        if data:
            st.dataframe(pd.DataFrame(data), use_container_width=True, hide_index=True)
        else:
            st.info("No recent sales found.")


#    use command
#   streamlit run app.py