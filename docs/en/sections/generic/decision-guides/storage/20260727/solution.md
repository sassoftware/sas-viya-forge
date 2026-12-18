## Decision overview

When making a decision on which storage technologies to use in your Viya platform, you need to take into account multiple requirements.
These requirements are laid down below.

### Requirements

Your storage provider needs to meet a number of different requirements, depending on your specific scenario.
This best-practice defines the following requirements:

- Throughput
- Support for Persistence
- Support for RWX access
- Support for File access
- Support for Block access
- Support for Zone Resiliency

#### Throughput

The ways to configure throughput ranges widely between storage solution, which makes it difficult to capture in a single overview. Some of the storage solutions offer multiple tiers or offerings allowing for different throughput figures to be achieved at the same capacity. The tables below therefore do not include throughput figures. Throughput figures will be included in provider specific Decision Guides as they become available.

#### Support for Persistence

Most of the volumes used by SAS will require persistence, meaning their lifetime is separate from the process by which they are used. For some volumes, persistence is not required. For instance for the SAS Work and CAS Disk Cache locations. 

#### Support for RWX access

Volumes can either require Read/Write Once (RWO), where a single Kubernetes pod access the volume at the same time or Read/Write Many (RWX) access, where multiple Kubernetes pods can access the volume at the same time. All of the mentioned storage providers can support RWO access. Only a subset also support volumes with RWX access.

#### Support for File or Block access

Access to storage can be provided in three different ways, illustrated below.

<figure markdown="1">
![Storage Access](/sections/generic/decision-guides/storage/20260727/img/StorageAccess.png)
</figure>

1. Raw access to the block device

    This is achieved by setting the volumeMode to Block. This tells Kubernetes not to provision a file system on top of the block device before mounting it in a pod.

2. Access to a file system on a block device

    This is the default access type for block storage. Kubernetes will create a file system on top of the block device (defined by the fsType parameter in the storage class) before mounting it in a pod.

3. Access to a shared file system on top of a regular file system

    To provide multiple pods access to the same storage, an additional layer of software is often required, such as NFS or SMB.

SAS Viya requires volumes with access types two and three. These are referred to Block and File storage in the documentation and in the tables below.

#### Support for Zone Resiliency

When running applications across Availability Zones in order to be resilient to zone failures, it is important the storage provider is also resilient to zone failures.


### Providers

#### AWS

| Storage Provider              | Support for Persistence   | Support for RWX Access    | Support for File Access | Support for Block Access | Zone Resiliency        |
|-------------------------------|---------------------------|---------------------------|-------------------------|--------------------------|------------------------|
| EFS - Elastic                 | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :white_check_mark:     |  
| EFS - Provisioned             | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :white_check_mark:     |  
| FSx for NetApp ONTAP          | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :white_check_mark:       | :white_check_mark:     |
| FSx for Lustre                | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :x:^1^                 |
| FSx for OpenZFS               | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :white_check_mark:     |
| EBS                           | :white_check_mark:        | :x:                       | :x:                     | :white_check_mark:       | :x:                    |
| Instance Store                | :x:                       | :x:                       | :x:                     | :white_check_mark:       | :x:                    |

!!! note "Note 1"
    
    FSx for Lustre does not support multi Availability Zone deployments. Even when using Intelligent-Tiering, which replicates data across multiple Availability Zones, the storage endpoint will not be accessible in case of an Availability Zone failure. Note that FSx for Lustre Intelligent-Tiering is not currently supported for dynamic provisioning by the AWS FSx for Lustre CSI driver. An existing Intelligent-Tiering filesystem may be presented to Kubernetes using the driver's static provisioning mechanism.


#### Azure

| Storage Provider              | Support for Persistence   | Support for RWX Access    | Support for File Access | Support for Block Access | Zone Resiliency        |
|-------------------------------|---------------------------|---------------------------|-------------------------|--------------------------|------------------------|
| Azure Files                   | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :white_check_mark:     |  
| Azure NetApp Files Ultra      | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :white_check_mark:       | :yellow_square:^1^     |
| Azure NetApp Files Flexible   | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :white_check_mark:       | :yellow_square:^1^     |
| Azure Managed Lustre          | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :x:^2^                 |
| Azure Disk                    | :white_check_mark:        | :x:                       | :x:                     | :white_check_mark:       | :white_check_mark:     |
| Azure VM Temporary Disk       | :x:                       | :x:                       | :x:                     | :white_check_mark:       | :x:                    |

!!! note "Note 1"
    
    Azure NetApp Files supports [replication of volumes between two zones](https://learn.microsoft.com/en-us/azure/reliability/reliability-netapp-files#resilience-to-availability-zone-failures), but manual intervention is required to perform the failover in case of a zone outage.

!!! note "Note 2"
    
    Azure Managed Lustre supports [exporting data to a connected Blob Storage account](https://learn.microsoft.com/en-us/azure/azure-managed-lustre/amlfs-overview#data-resilience-in-azure-managed-lustre), but manual intervention is required for volume restores.



#### GCP

| Storage Provider              | Support for Persistence   | Support for RWX Access    | Support for File Access | Support for Block Access | Zone Resiliency        |
|-------------------------------|---------------------------|---------------------------|-------------------------|--------------------------|------------------------|
| Filestore                     | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :white_check_mark:     |  
| NetApp Volumes Flex           | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :white_check_mark:       | :yellow_square:^1^     |
| Managed Lustre                | :white_check_mark:        | :white_check_mark:        | :white_check_mark:      | :x:                      | :x:                    |
| Persistent Disk               | :white_check_mark:        | :x:                       | :x:                     | :white_check_mark:       | :white_check_mark:     |
| Titanium SSD                  | :x:                       | :x:                       | :x:                     | :white_check_mark:       | :x:                    |

!!! note "Note 1"
    
    NetApp Volumes support [replication of volumes between two zones](https://docs.cloud.google.com/netapp/volumes/docs/configure-and-use/storage-pools/overview#availability), but manual intervention is required to perform the failover in case of a zone outage.
