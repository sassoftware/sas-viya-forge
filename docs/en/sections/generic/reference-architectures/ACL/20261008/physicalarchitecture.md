<!-- Provide a short introduction into this reference architecture. See the example below -->
### Physical Architecture :
![ACL Physical Architecture](/sections/generic/reference-architectures/ACL/20261008/img/ACL_Physical.png)


The ACL deployment architecture is designed to provide scalability, performance isolation, and operational resilience through dedicated infrastructure tiers. By separating application, compute, analytics, infrastructure, and data services, the platform delivers predictable performance and enterprise-grade reliability.

**Stateless Node Pool**

1. Hosts ACL microservices and web applications.
2. Supports user interactions, web interfaces, and API services.
3. Enables independent horizontal scaling of application workloads.
4. Ensures application performance remains isolated from analytics and compute processing.

**Compute Node Pool**

1. Runs SAS Compute Services and Supports ETL and data integration workloads.
2. Executes data preparation and data quality processes.
3. Provides dedicated compute resources to run end user jobs.
4. Handles batch orchestration and workflow execution.

**CAS Node Pool**

1. Sized specifically for high-performance in-memory analytics.
2. Supports model execution, post-model adjustments and overlays.
3. Isolates analytical workloads from application services to ensure consistent performance.

**Stateful Node Pool**

1. Hosts SAS infrastructure services requiring persistent storage.
2. Supports service coordination and platform management functions.
3. Provides stability for services that maintain state and operational metadata.

**Data Tier and Storage**

1. PostgreSQL databases serve as the systems of record for Infrastructure Data Server (IDS) and Common Data Store (CDS).
2. IDS Primarily supports the operation of the SAS Viya platform. For SAS Risk Cirrus solutions such as ACL, the IDS PostgreSQL schema stores Cirrus core objects and their relationships/links.
3. CDS serves as the persistent data store for ACL solution data, supporting the storage of analysis inputs and outputs across calculation cycles.
4. Ephemeral storage for SASWORK and CASCACHE is provisioned along with Persistent volumes to store data.

**Key Architectural Benefits**

1. ACL architecture aligns with the standard SAS Viya deployment architecture and supports independent scaling of Compute, CAS, and stateful resources based on workload requirements.
2. Performance Isolation by separating user-facing services, compute workloads, and analytical processing.
3. Data Durability with dedicated database and persistent storage services.
4. Operational Stability through clear separation of stateful and stateless components.
5. Resiliency, High Availability and fault-tolerance.
