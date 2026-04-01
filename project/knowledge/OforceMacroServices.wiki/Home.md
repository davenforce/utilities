# Oforce Macro Services (O.M.S) Wiki

Welcome to the Oforce Macro Services technical documentation wiki. This wiki provides comprehensive documentation about the system architecture, domain services, shared libraries, and development practices.

## 🏗️ Architecture Documentation

- [[Architecture Overview]] - System architecture, principles, and patterns
- [[Technology Stack]] - Technologies, frameworks, and tools used
- [[Project Structure]] - Repository organization and conventions

## 🎯 Domain Services

Each microservice represents a distinct business domain with its own interfaces, implementations, and GraphQL API:

- [[Domain Base Service]] - Core/foundational service
- [[Domain User Service]] - User management and operations
- [[Domain Contractor Service]] - Contractor operations
- [[Domain Document Service]] - Document management
- [[Domain Enrollment Service]] - Enrollment processes
- [[Domain Insurance Service]] - Insurance operations
- [[Domain Settlement Service]] - Settlement processing
- [[Domain Integration Service]] - External system integrations
- [[Domain Scheduler Service]] - Scheduled jobs and tasks

## 📦 Shared Libraries

Cross-cutting concerns and reusable components:

- [[Shared UserAuth]] - Authentication & authorization
- [[Shared Culturalization]] - Internationalization (i18n)
- [[Shared FeatureFlag]] - Feature flag management
- [[Shared Caching]] - Caching services
- [[Shared BaseShared]] - Common DTOs and data access
- [[Shared DWHProxy]] - Data warehouse proxy
- [[Shared Auditor]] - Audit logging
- [[Shared Components]] - Reusable Blazor components

## 👨‍💻 Development Guides

- [[Development Setup]] - Getting started with local development
- [[Development Workflow]] - Development practices and processes
- [[Testing Guide]] - Testing standards and practices
- [[Deployment Guide]] - Deployment and operations

## 🚀 Quick Start

1. **Prerequisites**: Install .NET 8 SDK, SQL Server, Visual Studio or VS Code
2. **Clone Repository**: `git clone https://github.com/oforce/OforceMacroServices.git`
3. **Setup**: Follow the [[Development Setup]] guide
4. **Architecture**: Review [[Architecture Overview]] to understand the system
5. **Domain Services**: Explore the domain service you'll be working with

## 📚 Key Concepts

- **Microservices Architecture**: Each service is independent with its own database
- **GraphQL-First API**: All services expose GraphQL endpoints
- **Clean Architecture**: Clear separation of concerns and dependency rules
- **Interface-Driven Design**: Every service implements well-defined interfaces
- **Domain-Driven Design**: Services organized by business domains

## 🔗 External Links

- [Main Repository](https://github.com/oforce/OforceMacroServices)
- [Main README](https://github.com/oforce/OforceMacroServices/blob/main/README.md)
- [Developer Expectations](https://github.com/oforce/OforceMacroServices/blob/main/DEVELOPER_EXPECTATIONS.md)

---

**Last Updated**: November 2025  
**Version**: 1.0
