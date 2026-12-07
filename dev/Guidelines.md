# Guidelines

Version: 1.0

Projects following these guidelines should include near the top of their `README.md`:

> Guidelines: 1.0

## Project Layout

Recommended for all projects

> Example layout: directories are optional. Where applicable, reuse these names
> for the same purposes to keep project structures consistent.

```
project or component root
├── .local/              # gitignored; local project data, e.g.:
│   ├── data/            # application data
│   ├── cache/           # cached files
│   └── backups/         # local backups
├── adl/                 # architecture decision log
├── build/               # gitignored; final and intermediate build artifacts
├── compose/             # Docker Compose sets spanning multiple components
├── deploy/              # deployment configuration and files
├── docs/                # project documentation
├── examples/            # usage examples, configurations and other samples
├── out/                 # gitignored; process outputs, exports and reports
├── resources/           # external resources that cannot be fetched or built
├── scripts/             # scripts for building and maintaining the project
├── testdata/            # shared test data, recommended:
│   ├── http/            # manual HTTP requests
│   ├── samples/         # shared examples and fixtures
│   ├── scenarios/       # manual or automated test scenarios
│   ├── scripts/         # test data preparation scripts
│   ├── generated/       # gitignored; generated test data
│   └── local/           # gitignored; local test data
├── Dockerfile           # default image build
├── Jenkinsfile          # default CI pipeline
├── documentation-map.md # entry point for complex project documentation
├── mise.toml            # project tools, environment and tasks
├── README.md            # human-readable project description
├── TODO.md              # tasks, ideas and technical debt
└── AGENTS.md            # instructions for agents
```

### File Variants

Add a descriptive prefix to the default filename:

```text
├── release.Jenkinsfile
├── service-a.Dockerfile
└── postgres.compose.yml
```

### Versioning Control Files

- `package.env` defines the package and container image name, target package
  version, and package metadata. See [Package versions](#packages-versions).
- `versions.env` records versions of external components used by the build,
  such as base images.

Both files are optional. Projects that use mise can define the same
environment variables under `[env]` in `mise.toml`.

### Docker Runtime

Use either layout for bind mounts.

- **Grouped.** Put service configuration in `config/<service>/` and service data in `volumes/<service>_<mount>/`.
- **Flat.** Put bind mount entries at the runtime root. Name them `<service>_<mount>`, for example `service-a_config/`, `service-a_data/`, or `service-a_lib/`.

Test runtimes use the grouped layout with a dedicated `volumes/` directory for bind-mounted service data. Use `config/` for configuration as needed.

Exclude runtime data directories from the Docker build context using `.dockerignore` when they are inside the context.

Grouped layout example:

```text
runtime/
├── .Caddyfile               # gitignored; local runtime configuration
├── .env                     # gitignored; Compose project settings and shared values
├── .local/                  # gitignored; local runtime configuration
│   └── config/
│       └── <service>/       # local service configuration files
├── compose.yml
├── <service>.env            # environment for one service
├── <scope>.env              # environment shared by a group of services
├── Caddyfile                # single configuration file mounted into a service
├── config/                  # configuration directory mounted into a service
│   └── <service>/           # service config files mounted individually or as a directory
└── volumes/                 # bind-mounted service data; not copied
    ├── service-a_data/
    ├── service-b_data/
    └── service-b_db/
```

## .gitignore

Extend these rules in the root or component-level `.gitignore` files as needed.

```gitignore
.local/
.env
/build/
/out/
/testdata/generated/
/testdata/local/
/volumes/
```

## .dockerignore

Place `.dockerignore` at the root of the Docker build context. Exclude
`volumes` and `.cache` at the context root by default.

```text
volumes
.cache
```

## Artifact Versions and Build Metadata

### Versions

- `X.Y.Z` is the release version (major, minor, patch). Releases use Git tags `vX.Y.Z`.
- Derivative number `n` uses Git tag `vX.Y.Z_n`, Docker tag `X.Y.Z_n`, and package version base `X.Y.Z.n`. Use positive integers for `n` without leading zeros.

### Channels (ephemeral)

- **`stable`** includes fixed releases, derivatives, and moving production tags.
- **`current`** includes moving Docker tags for `main` and test branches. DEB, APK, Arch, and RPM use the target release version and the build run number.

### Container tags

Derive the Docker tag solely from the Git ref.

| Git ref                                                 | Docker tag                                       | channel | Purpose                                                         |
| ------------------------------------------------------- | ------------------------------------------------ | ------- | --------------------------------------------------------------- |
| Branch `main`                                           | `latest`                                         | current | Moving tag for builds from `main`                               |
| Branch `vX`                                             | `X`                                              | stable  | Moving production tag for a major series                        |
| Branch `vX.Y`                                           | `X.Y`                                            | stable  | Moving production tag for a minor series                        |
| Branch `dev/X` or `devel/X`                             | `X-latest`                                       | current | Moving test tag for a major series                              |
| Branch `dev/X.Y` or `devel/X.Y`                         | `X.Y-latest`                                     | current | Moving test tag for a minor series                              |
| Branch `release/X.Y.Z` or `hotfix/X.Y.Z`                | `X.Y.Z-latest`                                   | current | Moving test tag for an upcoming release                         |
| Branch `feat/<slug>`, `feature/<slug>`, or `fix/<slug>` | `feat-<slug>`, `feature-<slug>`, or `fix-<slug>` | current | Moving test tag. The slug is one segment matching `[a-z0-9-]+`. |
| Git tag `vX.Y.Z`                                        | `X.Y.Z`                                          | stable  | Fixed release tag                                               |
| Git tag `vX.Y.Z_n`                                      | `X.Y.Z_n`                                        | stable  | Fixed derivative tag                                            |

Each moving production tag follows its corresponding branch. For example,
pushing _tag_ `v7.1.3` publishes `7.1.3`. Updating the `v7.1` _branch_ moves `7.1`.

### Packages versions

For branch builds, use `PKG_VERSION` as the target release version.
For release builds, derive the version from the Git tag.

Example `package.env`:

```dotenv
PKG_NAME=my-tool
PKG_VERSION=1.7.2
PKG_MAINTAINER="Human Name <mail@domain.com>"
PKG_HOMEPAGE=https://example.org/docs/
```

- `PKG_NAME` is the optional name used for both the package and the container image.
- `PKG_VERSION` is the target release version for branch builds.
- `PKG_MAINTAINER` is the package maintainer's name and email.
- `PKG_HOMEPAGE` is the project website or documentation URL. If unset,
  use the full repository URL.

Explicit job environment values override values from `package.env`.

`N` is the repository-wide build number. It increases with each new run
across branches and workflows. Reruns reuse the original number.

For target release `X.Y.Z`, build run number `N`, and derivative number `n`:

| Package | `dev`           | `stable` release | `stable` derivative |
| ------- | --------------- | ---------------- | ------------------- |
| DEB     | `X.Y.Z~dev.N-1` | `X.Y.Z-1`        | `X.Y.Z.n-1`         |
| APK     | `X.Y.Z_preN-r0` | `X.Y.Z-r0`       | `X.Y.Z.n-r0`        |
| Arch    | `X.Y.ZpreN-1`   | `X.Y.Z-1`        | `X.Y.Z.n-1`         |
| RPM     | `X.Y.Z~dev.N-1` | `X.Y.Z-1`        | `X.Y.Z.n-1`         |

Within a target release, increasing `N` increases the package version. Package versions sort in this order: dev builds, the release, its derivatives in order of `n`, then the next patch release.

Tag the release commit while `PKG_VERSION` still contains the version being
released. After tagging, advance `PKG_VERSION` on the branch where development
continues. For example, tag `v1.7.1`, then set
`PKG_VERSION=1.7.2` on `main`. If that branch has already moved to a higher
target version, keep it.

### Metadata

| Key            | Value                                                       |
| -------------- | ----------------------------------------------------------- |
| `buildDate`    | Actual build time in UTC (RFC 3339)                         |
| `buildCommit`  | Full Git SHA of the source used for the build               |
| `buildRef`     | Full Git ref that triggered the build                       |
| `buildVersion` | `ref_name` without the leading `v`, only for `ref_type=tag` |
| `homepage`     | Project website or documentation URL. Defaults to the repository URL. |
| `author`       | `Victor Chu <chu@vchu.net>`                                 |

### Build Metadata

| Key            | Startup `BuildInfo` | Docker label                        | Package `build-info.json` | Package field                                                               |
| -------------- | ------------------- | ----------------------------------- | ------------------------- | --------------------------------------------------------------------------- |
| `buildDate`    | `buildDate`         | `org.opencontainers.image.created`  | `build_date`              |                                                                             |
| `buildCommit`  | `buildCommit`       | `org.opencontainers.image.revision` | `build_commit`            |                                                                             |
| `buildRef`     | `buildRef`          | `net.vchu.dev.build.ref`            | `build_ref`               |                                                                             |
| `buildVersion` | `buildVersion`      | `org.opencontainers.image.version`  | `build_version`           |                                                                             |
| `homepage`     |                     | `org.opencontainers.image.url`      |                           | `Homepage` (DEB), `url` (APK, Arch), `URL` (RPM)                            |
| `author`       |                     | `org.opencontainers.image.authors`  |                           | `Maintainer` (DEB), `maintainer` (APK), `packager` (Arch), `Packager` (RPM) |

- Report `BuildInfo` on binary startup. CI includes `/usr/share/<package-name>/build-info.json` in every package.
- The build run URL is optional artifact metadata (`build_url` in package JSON or `net.vchu.dev.build.url` on the image).
- [OCI image annotations](https://github.com/opencontainers/image-spec/blob/main/annotations.md)

### Actions Variables

| Context key         | Environment variable | Use                                                   |
| ------------------- | -------------------- | ----------------------------------------------------- |
| `github.sha`        | `GITHUB_SHA`         | Commit that triggered the run                         |
| `github.ref`        | `GITHUB_REF`         | Full Git ref, such as `refs/heads/main`               |
| `github.ref_type`   | `GITHUB_REF_TYPE`    | `branch` or `tag` for builds published by these rules |
| `github.ref_name`   | `GITHUB_REF_NAME`    | Branch or tag name, such as `main` or `v1.5.0_2`      |
| `github.run_number` | `GITHUB_RUN_NUMBER`  | Build run number used in development package versions |

Use these names in GitHub Actions and Forgejo Actions. [GitHub Actions variables](https://docs.github.com/en/actions/reference/workflows-and-actions/variables), [Forgejo Actions reference](https://forgejo.org/docs/latest/user/actions/reference/)

## Toolkit

Use mise for tool versions, environment management and project tasks, replacing `Makefile`, `Justfile`, `.env`, `.envrc` and `.tool-versions` where applicable.
