
## Scenario

The Viya platform requires four different kind of storage:

1. Persistent Shared Storage for System Data
2. Persistent Non-Shared Storage for System Data
3. Persistent Shared Storage for Business Data
4. Ephemeral Non-Shared Storage for Business Data

### Persistent Shared Storage for System Data
Persistent shared storage for system data is required for SAS Viya platform services that need a shared storage layer on which these services can store data which needs to be accessible by multiple instances of a service or by different services. Examples include persistent storage for storing model deployment files, shared between design and execution services and persistent storage for storing CAS library management privileges shared between the primary and backup CAS controller.

This storage needs to be provided in the form of a ReadWriteMany (RWX) StorageClass in the Kubernetes cluster.

### Persistent Non-Shared Storage for System Data
Other services in the platform need to store persistent data as well, but have no need for it to be shared between instances or different services. Examples include persistent storage for Consul, which uses a dedicated replica of the configuration data for each of its instances and persistent storage for Redis, which also uses dedicated replicas of the distributed cache.

This storage needs to be provided in the form of block storage using a ReadWriteOnce (RWO) Storage class in the Kubernetes cluster.

### Persistent Shared Storage for Business Data
Business data can be provided to the Viya platform in a multitude of ways such as using database access, streaming data, API calls and of course using flat files. To provide access to flat files, a shared storage layer needs to be made available to the platform where these files can be stored. The storage layer needs to be accessible by multiple pods within the Kubernetes cluster to allow multiple SAS sessions to access the data simultaneously.

The two main locations where you want to make persistent shared storage available are:

- CAS: [Mount persistentVolumeClaims for the CAS Server](https://go.documentation.sas.com/doc/en/itopscdc/default/dplyml0phy0dkr/n08u2yg8tdkb4jn18u8zsi6yfv3d.htm#p04621fwoqi0k2n1cls8yhrx7ksb)
- Compute: [Mount Persistent Storage for the SAS Programming Run-Time Environment](https://go.documentation.sas.com/doc/en/itopscdc/default/dplyml0phy0dkr/n08u2yg8tdkb4jn18u8zsi6yfv3d.htm#n1c3tgj69yiuv5n1rvbmpswes2wy)

#### Home Directories
A specific piece of storage is required for the user's home directories. Even in environments where all business data is provided through connections to external data sources, a piece of shared storage is still required where the user's home directories can be stored.

This can be done in different ways. For compute the following two ways are documented:

- NFS: [Using NFS Server to Mount Home Directory](https://go.documentation.sas.com/doc/en/sasadmincdc/default/calsrvpgm/p13s80dnwif55xn1tzhp55mrxit4.htm#n17qldvx6usbpin17dpm6fyaqlnx)
- Kubernetes Volume: [Using Kubernetes Volumes for User Home Directories](https://go.documentation.sas.com/doc/en/sasadmincdc/default/calsrvpgm/p13s80dnwif55xn1tzhp55mrxit4.htm#n17qldvx6usbpin17dpm6fyaqlnx)

!!! note
    As highlighted by the documentation linked above, the use of direct NFS mounts in Kubernetes is not considered secure. If possible, opt for using Kubernetes volumes for the user's home directories.

### Ephemeral Non-Shared Storage for Business Data
During the processing of data, intermediate results often need to be saved in order for them to be accessible in later stages of an overall process. This data does not need to be stored long-term and is often only required for the lifetime of the process producing it. This particular storage need can therefore be addressed by using ephemeral storage.

#### SASWORK
The SASWORK location stores temporary files for SAS Compute sessions. The SASWORK location is by default made available through an emptyDir volume called "viya".
It is highly recommended to change the storage provider for this volume:

- [Mount Ephemeral Storage for the SAS Programming Run-Time Environment](https://go.documentation.sas.com/doc/en/itopscdc/default/dplyml0phy0dkr/n08u2yg8tdkb4jn18u8zsi6yfv3d.htm#n1rvp1gzc1fqjin12prebnpv2hih)

#### CAS Disk Cache
The CAS Disk Cache location is the ephemeral storage location for CAS. As data is loaded into memory, it is organized in blocks. Each time a block reaches the default block size of 16Mb, the block is copied to the CAS Disk Cache. The copied block can be re-read back into memory quickly if memory use becomes high and the original data must be freed from memory. For a distributed CAS server (MPP), copies of the blocks are transferred to CAS worker pod for fault tolerance. Those copies are also stored in the CAS Disk Cache of the receiving CAS Worker.

By default, like SASWORK, the CAS Disk Cache location is provisioned as a Kubernetes emptyDir volume.
It is highly recommended to change the storage provider for this volume:

- [Mount Ephemeral Storage to Store CAS Cache](https://go.documentation.sas.com/doc/en/sasadmincdc/default/dplyml0phy0dkr/n08u2yg8tdkb4jn18u8zsi6yfv3d.htm#p0wtwirnp4uayln19psyon1rkkr9)

!!! note
    The documentation referenced above documents the use of hostPath volumes. Although hostPath mounts provide an easy way to access local storage, they also introduce [security risks](https://kubernetes.io/docs/reference/storage/volume-types/#hostpath). If you have a storage class available to you that supports [generic ephemeral volumes](https://kubernetes.io/docs/concepts/storage/ephemeral-volumes/#generic-ephemeral-volumes), it is recommended to use that instead.

#### ECE Cache
The ECE Cache location is used for storing temporary files used by a SAS Compute session when executing CAS actions withing the SAS Compute process. This functionality, where CAS actions can be executed without requiring the data to be loaded into a CAS server first, is one of the improvements in the [Enhanced SAS Compute Server Environment](https://go.documentation.sas.com/doc/en/pgmsascdc/default/lepg/n09pm6c6ycpbbln10gbwmz876cqh.htm#p0co5z5gcxdfwxn1kb7o3apv8dfl) or ECE. 

By default, the ECE Cache location is made available through an emptyDir volume called "tmp". Like the previous two volumes, it is recommended to change the storage provider for this volume.
You can use exactly the same instructions as you would for the SASWORK volume, except you use the volume name "tmp" instead of "viya".

### Project Mountpoint
[Project Mountpoint](https://github.com/sassoftware/project-mountpoint) a SAS initiative that provides tools and guidance to streamline storage configuration for the SAS Viya platform in Kubernetes environments. You can use it as an alternative way to configure the various storage needs of the Viya platform as detailed above. Instead of changing the storage class for each of the required volumes, you define three storage classes for RWX, RWO and Ephemeral volumes and use the transformers included in Project Mountpoint to make the required adjustments to the deployment assets.