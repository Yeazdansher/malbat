import { createClient } from "@/lib/supabase/server";
import { createPrivateImageUrl } from "@/lib/storage/private-image-url";

export async function getCurrentProfile() {
  const supabase = await createClient();

  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    return null;
  }

  const { data: profile, error } = await supabase
    .from("profiles")
    .select("*")
    .eq("id", user.id)
    .single();

  if (error) {
    return null;
  }

  return {
    ...profile,
    avatar_url: await createPrivateImageUrl(
      supabase,
      "avatars",
      profile.avatar_url
    ),
  };
}