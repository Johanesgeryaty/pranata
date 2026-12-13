import { createHandler } from "../_shared/handler.ts";

Deno.serve(createHandler({ handle: () => Promise.resolve({ ok: true }) }));
