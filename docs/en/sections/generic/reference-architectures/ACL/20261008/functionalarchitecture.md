<!-- Provide a short introduction into this reference architecture. See the example below -->
## Functional Architecture:

![ACL Functional Architecture](/sections/generic/reference-architectures/ACL/20261008/img/ACL_Functional.png)


The SAS ACL functional architecture is built on SAS Viya and separates data management, analytical processing, and user-facing services into distinct layers to provide scalability, performance, and operational control.

**Data Management Layer**

- Source systems provide transaction, account, and customer data.
- The ACL solution provides a built-in, standardized data ingestion workflow that easily scales or adapts to customer requirements.
- Data is ingested, governed, and persisted in the Common Data Store (CDS), establishing a centralized and auditable system of record.
- Standardized data structures support consistent downstream processing and analytics.

**Computation/Processing Layer**

- SAS Compute Services perform ETL, data transformation, data quality validation, and scheduled batch execution.
- Processing workflows prepare and enrich data for analytical consumption while maintaining governance and traceability.

**Analytics Layer**

- SAS Cloud Analytic Services (CAS) delivers distributed, in-memory processing for computationally intensive workloads.
- Supports model execution, calculation of expected credit losses, post-model adjustments, and attribution analysis.
- Dedicated CAS resources enable scalable analytical performance for large data volumes.
- CASLIBs provide a common data access framework between compute and analytics services.
- Minimize data movement and duplication by enabling shared access to managed datasets.

**Application & Presentation Layer**

- Stateless application services provide workflow management, configuration, monitoring, visualization, and reporting capabilities.
- Delivers a unified interface for analysts, business users, and administrators.
- Ensures users operate on a consistent, governed view of ACL data, models, and results.

**Data Tier**

- Input data for ACL cycle execution is stored as an Analysis Data Object (ADO) and saved under riskcirrusacl schema
- ADO is essentially the Risk Cirrus managed representation of a specific dataset/table that participates in an analysis. ADO represents a specific instance of that data, such as a particular portfolio dataset or the output of an analysis run.
- Output data is persisted in the riskdata schema of the CDS database

