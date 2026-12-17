## Data Flow Diagram:

![ACL Functional Architecture](/sections/generic/reference-architectures/ACL/20261008/img/ACL_DataFlow.png)

1. Portfolio data/input data can be sourced directly from the Customers' data warehouse by connecting customer libraries configured in the SAS DataStore configuration table before running data preparation step. The data can be populated in the CDS PostgreSQL schema (riskcirrusacl).

2. The ETL process can also directly populate data into the CDS PostgreSQL schema (riskcirrusacl) from the customer data warehouse (The default DDL can be changed to meet customer data requirements)

3. During the Data Preparation phase, the portfolio data/input data will be read and used to create an Analysis Data Object (PostgreSQL table), making it available for subsequent tasks.

4.  During the data quality adjustment, the process will create new Analysis Data Objects with adjusted data, and these objects will also be loaded into CAS for visualization/reporting.

5. SAS scripts will lift the data into CAS (portfolio data, scenarios, etc.) and make it available for the risk engine to execute models. Scenarios should be loaded into scenario manager before executing models. Only scenario in the scenario manager will be used in the model execution. 

6. All model outputs from the Risk Engine will be populated to CAS for visualization/reporting (ReportMart views), and Analysis Data Objects will be created and stored in CDS PostgreSQL schema (riskdata).

7. Instances of intermediate analysis runs will be stored in the Persistent Volume (PV) mounted to the Compute node. By default, most of the data sets will be removed after processing.

8. All the data required for attribution will be loaded from CDS PostgreSQL to CAS to make it available for attribution analysis. The results of the attribution analysis will be stored as ADO in CDS PostgreSQL schema (riskdata). 

9. Attribution analysis results will also be lifted into CAS for visualization/reporting.
