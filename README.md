# DevBoard

> **My contribution to this project was the DevOps work: Docker containerization and the CI/CD pipeline.** I worked on packaging the frontend and backend, automating checks and Docker Hub image publishing, and wiring the deployment workflow to a Linux server. The application itself is a React frontend, Go API, and PostgreSQL database.

## Project overview

DevBoard is a project and task dashboard. Its services communicate as follows:

```text
Browser → React frontend → Go API → PostgreSQL
```

The frontend serves the built UI and proxies `/api` requests to the backend. PostgreSQL is initialized with the schema and sample data in `init/postgres/` when its data volume is first created.

## DevOps work

### Docker

- `frontend/Dockerfile` builds the React application and serves the built files with Vite Preview on container port `4173`.
- `backend/Dockerfile` builds and runs the Go API on container port `8080`.
- `docker-compose.yml` defines the frontend, backend, and PostgreSQL services, their shared network, database health check, and persistent database volume.
- Compose publishes the frontend at host port `8080`. PostgreSQL and the backend are available to the other Compose services; the current Compose file does not publish their ports to the host.

### Continuous integration and image publishing

`.github/workflows/ci.yml` runs on pushes to the `advanced` branch. The frontend job installs dependencies, runs lint and tests, then builds and pushes `devboard-frontend:latest`. The backend job runs formatting, `go vet`, and Go tests, then builds and pushes `devboard-backend:latest`. Once both jobs succeed, the workflow calls the CD workflow.

Configure these GitHub repository settings for the workflow:

| Kind | Name | Purpose |
| --- | --- | --- |
| Variable | `DOCKERHUB_USERNAME` | Docker Hub account and image namespace |
| Secret | `DOCKERHUB_TOKEN` | Docker Hub token used to authenticate image pushes |
| Variable | `SERVER_HOST` | Deployment server hostname or IP |
| Variable | `SERVER_USERNAME` | SSH account on the deployment server |
| Secret | `SERVER_SSH_KEY` | Private SSH key for that account |

### Continuous deployment

`.github/workflows/cd.yml` connects to the configured server over SSH and runs `deploy.sh`. The intended server-side deployment sequence is to pull the latest images, start or update the Compose services, and prune unused images.

Before enabling this workflow, make sure the deployment checkout, Compose file, and `.env` are present on the server. The deployment path must be consistent between the CD workflow and `deploy.sh`. **The current `deploy.sh` still contains a `${{ vars.SERVER_USERNAME }}` GitHub Actions expression inside a Bash script. GitHub does not expand expressions in a separately executed server script, so that `cd` command must be replaced with a valid server path before CD can complete.**

## Run locally with Docker Compose

Requirements: Docker Engine or Docker Desktop with the Docker Compose plugin.

1. Create local settings from the example:

   ```bash
   cp .env.example .env
   ```

2. Build and start the services:

   ```bash
   docker compose up --build
   ```

3. Open [http://localhost:8080](http://localhost:8080).

Stop the services with `docker compose down`. Add `-v` to remove the PostgreSQL data volume too: `docker compose down -v`.

The default local settings are in `.env.example`. Keep real credentials in `.env` or the server's environment; `.env` is intended to stay out of version control.

## Repository layout

```text
├── .github/workflows/  CI and reusable CD workflows
├── backend/            Go API and Dockerfile
├── frontend/           React application and Dockerfile
├── init/postgres/      Database schema and sample data
├── deploy.sh           Server-side image pull and Compose startup
├── docker-compose.yml  Local and server service definitions
└── Makefile            Shortcuts for common local Compose commands
```
