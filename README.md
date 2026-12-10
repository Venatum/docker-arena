Docker image for [bee-queue arena]. Allow you to monitor your BullMQ and Bee-Queue queues without any coding!

### Quick start with Docker

```
docker run -p 4567:4567 -v ./index.json:/home/node/arena/index.json:ro venatum/arena
```

will run arena interface on `localhost:4567` and connect to the redis instances declared in `index.json`.

### Quick start with docker-compose

```yaml
services:
  arena:
    container_name: arena
    image: venatum/arena:latest
    restart: unless-stopped
    volumes:
      - ./index.json:/home/node/arena/index.json:ro
    ports:
      - "4567:4567"
```

will run arena interface on `localhost:4567` and connect to the redis instances declared in `index.json`.

### Configuration

`index.json` lists the queues to monitor. Each queue needs a `name`, a `hostId`, a `type` (`bullmq` or `bee`) and its redis connection:

```json
{
  "queues": [
    {
      "name": "my_queue",
      "hostId": "my_redis",
      "type": "bullmq",
      "prefix": "bull",
      "url": "redis://redis:6379"
    }
  ]
}
```

See [the docs][usage] for every option, such as `readReplica` to send read-only operations to a replica.

### Upgrading to v5 (arena v5)

Arena v5 dropped [Bull] support: a queue with `"type": "bull"`, or with no `type`, now stops the container at startup
with `bull-arena requires that the queue constructors be provided to Arena`. Migrate these queues to [BullMQ] and set
`"type": "bullmq"`, or keep the previous major of this image to monitor Bull queues.

[bee-queue arena]: https://github.com/bee-queue/arena
[usage]: https://github.com/bee-queue/arena/#usage
[Bull]: https://github.com/OptimalBits/bull
[BullMQ]: https://docs.bullmq.io/
