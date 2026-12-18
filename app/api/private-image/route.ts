import { NextResponse } from "next/server";

import { createClient } from "@/lib/supabase/server";

type ImageBucket = "avatars" | "person-photos" | "family-memories";
const ALLOWED_BUCKETS: ReadonlySet<string> = new Set([
  "avatars",
  "person-photos",
  "family-memories",
]);

function isImageBucket(value: string): value is ImageBucket {
  return ALLOWED_BUCKETS.has(value);
}

const ALLOWED_IMAGE_TYPES = new Set([
  "image/jpeg",
  "image/png",
  "image/webp",
]);

export async function GET(request: Request) {
  const url = new URL(request.url);
  const bucket = url.searchParams.get("bucket") ?? "";
  const path = url.searchParams.get("path") ?? "";

  if (
    !isImageBucket(bucket) ||
    !path ||
    path.startsWith("/") ||
    path.split("/").some((part) => !part || part === "." || part === "..")
  ) {
    return NextResponse.json({ error: "Invalid image path." }, { status: 400 });
  }

  const supabase = await createClient();
  const {
    data: { user },
    error: authError,
  } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: "Unauthorized." }, { status: 401 });
  }

  if (bucket === "avatars" && path.split("/")[0] !== user.id) {
    return NextResponse.json({ error: "Forbidden." }, { status: 403 });
  }

  const { data: file, error } = await supabase.storage
    .from(bucket)
    .download(path);

  if (error || !file) {
    // Do not disclose whether a path exists to users without storage access.
    return NextResponse.json({ error: "Image not found." }, { status: 404 });
  }

  const contentType = file.type.toLowerCase();
  if (!ALLOWED_IMAGE_TYPES.has(contentType)) {
    return NextResponse.json({ error: "Unsupported image type." }, { status: 415 });
  }

  return new NextResponse(file, {
    status: 200,
    headers: {
      "Content-Type": contentType,
      "Cache-Control": "private, no-store, max-age=0",
      "X-Content-Type-Options": "nosniff",
      "Content-Security-Policy": "default-src 'none'; sandbox",
    },
  });
}
