-- Switch personal/family image buckets to private access.
-- Public URLs already issued remain usable only while buckets are public;
-- after this migration, all application reads must use signed URLs.
update storage.buckets
set public = false
where id in ('avatars', 'person-photos', 'family-memories');

drop policy if exists "person_photos_public_read" on storage.objects;
drop policy if exists "family_memories_public_read" on storage.objects;
drop policy if exists "avatars_public_read" on storage.objects;
drop policy if exists "avatars_owner_read" on storage.objects;
create policy "avatars_owner_read"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- Enforce exact family directory and image-object ownership.
drop policy if exists "person_photos_member_read" on storage.objects;
create policy "person_photos_member_read"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'person-photos'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.is_family_member(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "person_photos_editor_insert" on storage.objects;
create policy "person_photos_editor_insert"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'person-photos'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "person_photos_editor_update" on storage.objects;
create policy "person_photos_editor_update"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'person-photos'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
)
with check (
  bucket_id = 'person-photos'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "person_photos_editor_delete" on storage.objects;
create policy "person_photos_editor_delete"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'person-photos'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "family_memories_member_read" on storage.objects;
create policy "family_memories_member_read"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'family-memories'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.is_family_member(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "family_memories_editor_insert" on storage.objects;
create policy "family_memories_editor_insert"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'family-memories'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "family_memories_editor_update" on storage.objects;
create policy "family_memories_editor_update"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'family-memories'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
)
with check (
  bucket_id = 'family-memories'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
);

drop policy if exists "family_memories_editor_delete" on storage.objects;
create policy "family_memories_editor_delete"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'family-memories'
  and case
    when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then public.can_edit_family(((storage.foldername(name))[1])::uuid)
    else false
  end
);
