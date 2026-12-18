import { getSupabaseEnv } from "@/lib/supabase/env";

type PrivateImageBucket = "avatars" | "person-photos" | "family-memories";

/** Return a same-origin URL whose route checks the current session on every request. */
export function createPrivateImageUrl(
  bucket: PrivateImageBucket,
  storedValue: string | null | undefined
): string | null {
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

  const segments = path.split("/");
  if (
    !path ||
    path.startsWith("/") ||
    segments.some((segment) => !segment || segment === "." || segment === "..")
  ) {
    return null;
  }

  const params = new URLSearchParams({ bucket, path });
  return `/api/private-image?${params.toString()}`;
}
