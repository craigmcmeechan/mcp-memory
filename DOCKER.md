# Docker Deployment Guide

## Overview

This Docker setup provides containerized deployment of the MCP Memory Server with PostgreSQL and pgvector support.

## Architecture

- **mcp-memory**: Node.js application container running the MCP Memory Server
- **postgres**: PostgreSQL database with pgvector extension (optional, can use existing)

## Quick Start

### Option 1: Full Stack (New PostgreSQL)

```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f mcp-memory

# Stop services
docker-compose down
```

### Option 2: Windows with Existing PostgreSQL

```bash
# Use the Windows-specific compose file
docker-compose -f docker-compose.windows.yml up -d

# This connects to PostgreSQL on host via host.docker.internal
```

## Configuration

### Environment Variables

Key environment variables (can be modified in docker-compose.yml):

- `DATABASE_URL`: PostgreSQL connection string
- `EMBEDDINGS_MODEL`: Model for generating embeddings (default: Xenova/all-MiniLM-L6-v2)
- `SEARCH_DEFAULT_LIMIT`: Default number of search results
- `NODE_ENV`: Node environment (production/development)

### Volumes

- `model-cache`: Stores downloaded embedding models
- `postgres-data`: PostgreSQL data persistence
- `logs`: Application logs (mapped to D:\MyClaudeData\memory-system\logs on Windows)

## Database Initialization

The `init-db.sql` script automatically:

1. Enables pgvector extension
2. Creates memories table with proper schema
3. Creates vector similarity search indexes
4. Sets up triggers for automatic timestamp updates

## Health Checks

PostgreSQL includes health checks to ensure database is ready before starting the memory server.

## Integration with Claude Desktop

To use with Claude Desktop, add to your MCP configuration:

```json
{
  "mcpServers": {
    "memory": {
      "command": "docker",
      "args": [
        "exec",
        "-i",
        "mcp-memory",
        "node",
        "src/server.js"
      ]
    }
  }
}
```

## Maintenance

### View Logs

```bash
docker-compose logs -f mcp-memory
```

### Restart Services

```bash
docker-compose restart mcp-memory
```

### Rebuild After Code Changes

```bash
docker-compose up -d --build
```

### Backup Database

```bash
docker exec mcp-postgres pg_dump -U postgres mcp_memory > backup.sql
```

### Restore Database

```bash
cat backup.sql | docker exec -i mcp-postgres psql -U postgres mcp_memory
```

## Troubleshooting

### Container won't start

Check logs:
```bash
docker-compose logs mcp-memory
```

### Database connection issues

1. Verify PostgreSQL is running: `docker-compose ps`
2. Check DATABASE_URL is correct
3. For Windows with existing PostgreSQL, ensure it's accessible via host.docker.internal

### Model download issues

First run will download embedding models. This can take time depending on connection speed. Check logs to monitor progress.

## Security Notes

- Default PostgreSQL credentials are set to `postgres:postgres` - **change these in production**
- Consider using Docker secrets for sensitive data
- Restrict network access appropriately

## Performance Tuning

### PostgreSQL

Adjust in docker-compose.yml:
- `shared_buffers`
- `effective_cache_size`
- `work_mem`

### Vector Index

The IVFFlat index uses 100 lists by default. Adjust based on dataset size:
- Small (<10K vectors): 50-100 lists
- Medium (10K-100K): 100-500 lists  
- Large (>100K): 500-1000 lists

## Support

For issues specific to Docker deployment, please create an issue in the repository.