# Domain: Document Service

The Document service manages document storage, retrieval, metadata, versioning, and access control within the Oforce Macro Services system.

## Table of Contents

- [Overview](#overview)
- [Service Responsibilities](#service-responsibilities)
- [Interfaces](#interfaces)
- [GraphQL Schema](#graphql-schema)
- [Configuration](#configuration)
- [Dependencies](#dependencies)

## Overview

**Port**: 7004 (Development), 8080 (Production)  
**Database**: DocumentService DB  
**Purpose**: Document management and storage

The Document service provides:
- Document upload and storage
- Document metadata management
- Version control
- Access control and permissions
- Document search and retrieval
- Document categorization and tagging

## Service Responsibilities

### Primary Functions

1. **Document Storage**
   - Upload and store documents securely
   - Support multiple file formats
   - Manage file storage lifecycle
   - Handle large file uploads

2. **Metadata Management**
   - Store and manage document metadata
   - Track document properties
   - Manage custom metadata fields
   - Index documents for search

3. **Version Control**
   - Track document versions
   - Maintain version history
   - Support version rollback
   - Compare versions

4. **Access Control**
   - Manage document permissions
   - Control read/write access
   - Audit document access
   - Share documents securely

5. **Search & Retrieval**
   - Full-text search
   - Metadata-based search
   - Filter and sort documents
   - Advanced query capabilities

## Interfaces

### IHttpService

**Namespace**: `Document.Interfaces.Services`

```csharp
namespace Document.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

### Additional Service Interfaces

- `IDocumentService` - Core document operations
- `IDocumentStorageService` - File storage operations
- `IVersionService` - Version control
- `IDocumentSearchService` - Search functionality
- `IAccessControlService` - Permission management

## GraphQL Schema

### Queries

```graphql
query {
  # Get all documents
  documents(
    where: { category: { eq: "Contracts" } }
    order: { uploadedAt: DESC }
    take: 20
  ) {
    id
    fileName
    fileSize
    mimeType
    category
    tags
    uploadedAt
    uploadedBy {
      name
      email
    }
  }
  
  # Get specific document
  document(id: "guid-here") {
    id
    fileName
    fileSize
    metadata {
      key
      value
    }
    versions {
      version
      uploadedAt
      uploadedBy {
        name
      }
    }
    permissions {
      userId
      accessLevel
    }
  }
  
  # Search documents
  searchDocuments(query: "contract", limit: 50) {
    id
    fileName
    matchScore
    snippet
  }
}
```

### Mutations

```graphql
mutation {
  # Upload document
  uploadDocument(input: {
    file: "base64-encoded-file"
    fileName: "contract.pdf"
    category: "Contracts"
    tags: ["legal", "2025"]
  }) {
    id
    fileName
    downloadUrl
  }
  
  # Update document metadata
  updateDocumentMetadata(
    id: "guid-here"
    input: {
      category: "Legal"
      tags: ["reviewed", "approved"]
    }
  ) {
    id
    category
    tags
  }
  
  # Grant access
  grantDocumentAccess(
    documentId: "guid-here"
    userId: "guid-here"
    accessLevel: READ_WRITE
  ) {
    success
    message
  }
  
  # Delete document
  deleteDocument(id: "guid-here") {
    success
    message
  }
}
```

## Configuration

### appsettings.json

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=DocumentService;...",
    "ReadOnlyConnection": "Server=localhost;Database=DocumentService;..."
  },
  "DocumentStorage": {
    "Provider": "AzureBlobStorage",
    "ConnectionString": "...",
    "ContainerName": "documents",
    "MaxFileSizeMB": 100,
    "AllowedFileTypes": [".pdf", ".docx", ".xlsx", ".png", ".jpg"]
  },
  "Search": {
    "Provider": "ElasticSearch",
    "Endpoint": "https://elasticsearch:9200",
    "IndexName": "documents"
  }
}
```

## Dependencies

### Shared Library Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared FeatureFlag]] - Feature flags
- [[Shared Auditor]] - Audit logging
- [[Shared Caching]] - Caching document metadata

## Storage Integration

### Supported Storage Providers

- Azure Blob Storage
- AWS S3
- Local File System (development)

### Document Processing

- PDF generation
- Image resizing and optimization
- Document conversion
- OCR capabilities (optical character recognition)

## Security

- All documents encrypted at rest
- Virus scanning on upload
- Access control via Auth0 permissions
- Audit trail for all document operations
- Secure download links with expiration

## Related Pages

- [[Architecture Overview]] - System architecture
- [[Domain Base Service]] - Base service pattern
- [[Shared Auditor]] - Audit logging

---

**Last Updated**: November 2025  
**Version**: 1.0
