import { assertEquals } from "jsr:@std/assert@1.0.14";
import { requireUser } from "../_shared/auth.ts";
import { createHandler } from "../_shared/handler.ts";

Deno.test("anon key tanpa bearer JWT ditolak sebelum memanggil Auth", async () => {
  let called = false;
  const request = new Request("https://function.test/chat", { method: "POST", headers: { apikey: "public-anon-key", "content-type": "application/json" }, body: "{}" });
  try {
    await requireUser(request, () => { called = true; return Promise.resolve(new Response("{}")); });
    throw new Error("seharusnya ditolak");
  } catch (error) { assertEquals((error as Error).message, "Silakan masuk kembali untuk melanjutkan."); }
  assertEquals(called, false);
});

Deno.test("handler mengembalikan error 401 yang aman untuk tanpa JWT", async () => {
  const handler = createHandler({ handle: () => Promise.resolve({ shouldNotRun: true }) });
  const response = await handler(new Request("https://function.test/health", { method: "POST", body: "{}" }));
  assertEquals(response.status, 401);
  assertEquals((await response.json()).error.code, "UNAUTHORIZED");
});
