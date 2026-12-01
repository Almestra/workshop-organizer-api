# Workshop Organizer Web API

Welcome to the Workshop Organizer Web API! This application is designed to facilitate workshops open to the public. Whether you’re organizing coding bootcamps, art classes, or any other type of workshop, this API will help manage registrations, schedules, and resources.

## Table of Contents

1. Context
2. Technical Overview
3. Building and Running
4. Configuration
5. Testing
6. Packaging
7. Continuous Integration
8. Versions and Releases
9. Known Limitations
10. Publishing to GitLab Registry

## Context

Workshops play a crucial role in fostering learning and collaboration. Our application aims to streamline the workshop organization process, making it easier for organizers to manage participants, sessions, and materials. Whether you're a seasoned workshop host or just starting out, this API has got you covered!

## Technical Overview

- **Java Development Kit (JDK):** We use **JDK 21**, tested with **Adoptium**, to power our application.
- **Database:** Our backend relies on a **PostgreSQL 13** database for data storage.
- **Build Tool:** We leverage **Gradle 8.7** for managing dependencies and building the project.
- **Spring Boot:** Our application is based on **Spring Boot 3.2.4**, which provides a robust framework for creating RESTful APIs.
- **Application Server:** Our application can run on Tomcat server that require version 10.1.24.

## Building and Running

To compile and run the application locally, follow these steps:

1. Ensure you have JDK 21 installed.
2. Clone this repository.
3. Navigate to the project root directory.
4. Execute the following command to compile the Java code :
   ```bash
   ./gradlew clean compileJava
   ```
5. To run the application locally, either:
   Execute the main method in the Application class from your IDE.
   Use the Spring Boot Gradle Plugin :
   ```bash
   ./gradlew bootRun
   ```
   For production, package the application as WAR and use a tomcat server, or use the Docker image, which embeds one.

### With Docker

Docker Compose builds the image, then starts the API and its PostgreSQL database:

```bash
docker compose up -d
```

The API answers on `http://localhost:8080`, for example `http://localhost:8080/api/notions`. Add `--build` to take a change into account. The database is kept in a volume: `docker compose down` keeps it, `docker compose down -v` deletes it.

Each version is also published on the GitHub Container Registry:

```bash
docker pull ghcr.io/almestra/workshop-organizer-api:1.0.0
```

## Configuration

You can configure the application with these environment variables

- SPRING_DATASOURCE_URL: JDBC URI for DB access (ex. jdbc:postgresql://db:5432/mydatabase)
- SPRING_DATASOURCE_USERNAME: Database user name used by the application
- SPRING_DATASOURCE_PASSWORD: Database user password used by the application

With Docker Compose, these variables are already set, with development credentials. To use your own, copy `.env.example` to `.env` (ignored by Git) and edit it.

## Testing

We take testing seriously! To verify the correctness of our application, run the following command:

```bash
./gradlew clean test
```

During execution junit reports are generated in the `build/test-results/test` folder.

The CI runs the tests with a script, which also works locally:

```bash
./run-tests.sh
```

It detects the project type, runs the tests and copies the JUnit reports to `test-results/`. Exit codes: `0` tests passed, `1` tests failed or no report, `2` unknown project type, `3` missing dependency.

## Packaging

When you’re ready to package the application for deployment, create a deployable WAR file:

```bash
./gradlew bootWar
```

The generated war file can be used with many application servers such as Tomcat, Wildfly...

## Continuous Integration

`.github/workflows/ci.yml` is the same file in this repository and in [olympic-tracker](https://github.com/Almestra/olympic-tracker): it finds out the project type from the files present.

| Job | Runs on | What it does |
| --- | --- | --- |
| Commit messages | pull requests | checks the message of each commit with commitlint |
| Test | pull requests, `main` | runs `run-tests.sh` and publishes the JUnit reports (artifact and job summary) |
| Build | pull requests, `main` | builds the Docker image; on `main`, publishes it as `main-<short SHA>` |
| Release | `main` | works out the next version with semantic-release and publishes it |
| Release image | `main`, after a release | builds the image from the release tag and publishes it as `1.2.3` and `latest` |

### Versions of the GitHub Actions

The workflow refers to the actions by their major tag (`actions/checkout@v7`): it stays readable, and fixes arrive without any change here.

A tag can be moved, though. In March 2025, the tags of `tj-actions/changed-files` were redirected to code that printed CI secrets in the logs (CVE-2025-30066). The risk is accepted here: the repository stores no secret, and each job only gets the rights it needs, for the duration of the run.

In a company, the code would be locked. GitHub recommends a [lockfile](https://docs.github.com/en/actions/concepts/security/workflow-dependency-lockfiles), generated by `gh actions-lock`. Without it, an action can be pinned to a full commit SHA:

```yaml
uses: mikepenz/action-junit-report@a16be3a69023e9bd7e748ede768b3282ea7b30ce # v6.7.1
```

To find the SHA of a version:

```shell
gh api repos/mikepenz/action-junit-report/commits/v6.7.1 --jq .sha
# or, without gh (for an annotated tag, take the line ending with ^{}):
git ls-remote https://github.com/mikepenz/action-junit-report "v6.7.1*"
```

## Versions and Releases

Commits follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), and the CI checks their messages. To check them before each commit too, turn on the hook, once per clone: `git config core.hooksPath .githooks`. Pull requests are merged with "Rebase and merge", so their commits land on `main` as they are. The commits since the last tag decide the next version:

| Commit | Rule type | Next version |
| --- | --- | --- |
| `build:` | custom | patch |
| `fix:`, `perf:` | default | patch |
| `revert:` with `This reverts commit <sha>.` | default | patch |
| `feat:` | default | minor |
| Other types, such as `ci:`, `docs:` and `refactor:` | none | no release |

Whatever its type, a commit with `!` after the type or a `BREAKING CHANGE:` footer makes a major version. This default rule is repeated in `.releaserc.yml`: otherwise the custom `build` rule would win, and a breaking build change would only be a patch.

The release job then updates `build.gradle` and `CHANGELOG.md`, commits them, adds the Git tag `v1.2.3` and publishes the GitHub release. Its settings are in `.releaserc.yml`.

Its tools are downloaded with `npx`: only their major version is fixed, and the versions published less than seven days ago are ignored. A lock file would freeze them all, at the cost of a `package.json` in a Java project.

## Known Limitations

These versions come with the application. They are kept on purpose: the goal was to package it and automate its delivery, not to change it.

| Component | Status in December 2026 |
| --- | --- |
| Spring Boot 3.2.4 | open source support ended on 31 December 2024 |
| PostgreSQL 13 | end of life on 13 November 2025 |
| Gradle 8.7 | active support of Gradle 8 ended on 31 July 2025; the build uses features incompatible with Gradle 9 |
| JDK 21 | required, but only declared in this README: the build does not check it |

The CI builds the Docker image without a cache: all the dependencies are downloaded each time, and Maven Central may refuse (HTTP 429). Re-running the failed jobs is enough.

## Publishing to GitLab Registry

To publish your application to a GitLab registry, follow these steps:

1. Set up your GitLab project.
2. Ensure you have the following environment variables configured:

   - GITLAB_PROJECT_ID: The ID of your GitLab project.
   - GITLAB_TOKEN_NAME: The name of the GitLab access token.
   - GITLAB_TOKEN: Your GitLab access token.

3. Execute the following command to publish your application:
   ```bash
   ./gradlew publish
   ```
   Remember to replace placeholders with actual values specific to your project.

Feel free to enhance this README with additional details, such as API endpoints, security considerations, and deployment instructions. Happy organizing! 🚀
