import type { SupabaseClient } from "@supabase/supabase-js";
import { getSupabaseEnv } from "@/lib/supabase/env";

type PrivateImageBucket = "avatars" | "person-photos" | "family-memories";

/** Resolve a stored object path (or legacy Supabase public URL) to a short-lived URL. */
export async function createPrivateImageUrl(
  client: SupabaseClient,
  bucket: PrivateImageBucket,
  storedValue: string | null | undefined,
  expiresIn = 60 * 60
): Promise<string | null> {
  if (!storedValue) return null;

  let path = storedValue;
  if (/^https?:\/\//i.test(storedValue)) {
    try {
      const parsed = new URL(storedValue);
      const configuredOrigin = new URL(getSupabaseEnv().url).origin;
      const marker = `/storage/v1/object/public/${bucket}/`;
      if (parsed.origin !== configuredOrigin || !parsed.pathname.startsWith(marker)) {
        return null;
      }
      path = decodeURIComponent(parsed.pathname.slice(marker.length));
    } catch {
      return null;
    }
  }

  if (!path || path.startsWith("/") || path.split("/").some((part) => part === "..")) {
    return null;
  }

  const { data, error } = await client.storage
    .from(bucket)
    .createSignedUrl(path, expiresIn);
  if (error) {
    console.error(`createPrivateImageUrl (${bucket}):`, error);
    return null;
  }
  return data.signedUrl;
}
