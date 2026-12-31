[![tests](https://github.com/janopl/ddev-kibana/actions/workflows/tests.yml/badge.svg)](https://github.com/janopl/ddev-kibana/actions/workflows/tests.yml)
[![last commit](https://img.shields.io/github/last-commit/janopl/ddev-kibana)](https://github.com/janopl/ddev-kibana/commits)
[![release](https://img.shields.io/github/v/release/janopl/ddev-kibana)](https://github.com/janopl/ddev-kibana/releases/latest)
[![add-on registry](https://img.shields.io/badge/DDEV-Add--on_Registry-blue)](https://addons.ddev.com)

## Installation

Uses the [Kibana official image](https://registry.hub.docker.com/_/kibana).

Requires DDEV v1.24.10 or above and the [ddev-elasticsearch](https://github.com/ddev/ddev-elasticsearch) add-on.

```sh
ddev add-on get ddev/ddev-elasticsearch
ddev add-on get janopl/ddev-kibana
ddev restart
```

## Pull the Kibana image before starting

The Kibana image is large, so you can download it before the project starts:

```sh
docker pull kibana:9.6.0
```

If you use a different [Kibana version](#kibana-version), pull the matching tag:

```sh
docker pull kibana:8.19.26
```

Then start the project:

```sh
ddev start
```

If you change the version later and need to rebuild the service, run the following command. It also restarts the service.

```sh
ddev utility rebuild -s kibana
```

## Configuration

From within the containers, Kibana is reachable at hostname `kibana`, port `5601`.

### Kibana version

The default version is `9.6.0`. To use another one, set `KIBANA_TAG_VERSION`:

```sh
ddev dotenv set .ddev/.env.kibana --kibana-tag-version=8.19.26
ddev restart
```

Elasticsearch and Kibana versions must be compatible, so change the Elasticsearch version too.

For Elasticsearch 8, enable the compose file provided by the Elasticsearch add-on:

```sh
cp .ddev/elasticsearch/docker-compose.elasticsearch8.yaml .ddev/
ddev restart
```

For Elasticsearch 7, use `docker-compose.elasticsearch7.yaml` instead. This file changes only Elasticsearch, so the Kibana version still has to be set as shown above.

To pick a specific Elasticsearch release:

```sh
ddev dotenv set .ddev/.env.elasticsearch --elasticsearch-docker-image=elasticsearch:8.19.26
ddev restart
```

### Configuration file

You can configure Kibana in `.ddev/kibana/config.yml`.

## Non-root container

The Kibana container runs as the non-root `kibana` user. The [Dockerfile](kibana/Dockerfile) switches to `root` only during the image build, to install `jq` and add the healthcheck script, and then switches back to `USER kibana`.

This is not the same as [Docker rootless mode](https://docs.docker.com/engine/security/rootless/), which runs the Docker daemon itself without root.

## Connection

You can access the Kibana server directly from the host by visiting:

- `https://<projectname>.ddev.site:5601`
- `http://<projectname>.ddev.site:5600`

## Contribution

First off, thanks for taking the time to contribute! Contributions are what make the open-source community such an amazing place to learn, inspire, and create. Any contributions you make will benefit everybody else and are **greatly appreciated**.


Please read [our contribution guidelines](./docs/CONTRIBUTING.md), and thank you for being involved!

## License

This project is licensed under the **APACHE license**.

See [LICENSE](LICENSE) for more information.
