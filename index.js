const Arena = require("bull-arena");

let config;
try {
  config = require("./index.json");
} catch (err) {
  if (err.code !== "MODULE_NOT_FOUND") {
    throw err;
  }
}

let Bee, BullMQ;

Arena({
  ...config,
  get Bee() {
    return Bee || (Bee = require("bee-queue"));
  },
  get BullMQ() {
    if (!BullMQ) {
      const { Queue } = require("bullmq");
      // bull-arena 5 passes a queue's `url` as the whole connection, but BullMQ only reads it from `connection.url`
      BullMQ = class extends Queue {
        constructor(name, opts) {
          const { connection } = opts;
          super(
            name,
            typeof connection === "string" ? { ...opts, connection: { url: connection } } : opts,
          );
        }
      };
    }
    return BullMQ;
  },
});
