# Datenbank

MALBAT nutzt Supabase (Auth + PostgreSQL) mit Row Level Security.

## Kern-Tabellen

| Tabelle | Zweck |
| --- | --- |
| `profiles` | Anzeigename und Benutzername |
| `families` | Stammbäume (`plan_locked` bei Free-Downgrade) |
| `family_members` | Mitgliedschaft und Rolle |
| `persons` | Personen eines Stammbaums |
| `relationships` | Beziehungen zwischen Personen |
| `family_invitations` | Einmalige Einladungslinks |
| `plans` / `user_plans` | Tarifkatalog und Benutzer-Tarif |

## Rollen

| Rolle | Rechte |
| --- | --- |
| `owner` | Volle Verwaltung, Einladungen, Löschen |
| `editor` | Personen und Beziehungen bearbeiten |
| `viewer` | Nur lesen |

## Tarife

- **Free:** max. 1 eigener Stammbaum, max. 50 Personen je eigenem Baum
- **Premium:** unbegrenzt (aktuell bewusst kostenlos aktivierbar)
- Mitarbeit in fremden Bäumen ist in beiden Tarifen unbegrenzt
- Limits richten sich nach dem **Besitzer** des Baums

## Migrationen

Im Supabase SQL Editor **streng nacheinander** ausführen. Für bestehende Installationen mit bereits ausgeführten Migrationen `023_private_image_storage.sql` als neue Migration anwenden. Sie stellt bestehende Bild-Buckets auf privat um und entfernt öffentlichen Lesezugriff; bestehende Bild-URLs werden danach von der Anwendung als kurzlebige signierte URLs ausgegeben.

| Datei | Inhalt |
| --- | --- |
| `001_families.sql` | families, persons, relationships |
| `002_profiles.sql` | profiles |
| `003_family_members.sql` | family_members |
| `004_profile_auth_trigger.sql` | Profil bei Registrierung |
| `005_delete_complete_family.sql` | Stammbaum vollständig löschen |
| `006_delete_own_account.sql` | Eigenes Konto löschen |
| `007_update_family_details.sql` | Name/Beschreibung (Policy) |
| `008_family_invitations_and_roles.sql` | Einladungen, Rollen, RLS |
| `009_user_plans.sql` | Free/Premium, Limits, Trigger |
| `010_full_data_reset.sql` | **Nur Entwicklung** — löscht alle Daten |
| `011_downgrade_to_free.sql` | Free-Wechsel und Baumsperren |
| `012_update_family_details.sql` | RPC zum Speichern von Baumdetails |
| `013_editor_can_invite.sql` | Bearbeiter dürfen Einladungen erstellen |
| `015_avatars_storage.sql` | Avatar-Storage |
| `016_person_photos.sql` | Personenfotos |
| `017_family_layout_overrides.sql` | Manuelle Baumpositionen |
| `018_profile_notifications.sql` | Benachrichtigungseinstellung |
| `019_profile_theme.sql` | Theme-Einstellung |
| `020_family_memories.sql` | Familienfotos / Timeline |
| `021_family_photos_timeline.sql` | Timeline-Erweiterung |
| `022_family_photos_10mb.sql` | Upload-Limit für Familienfotos |
| `023_private_image_storage.sql` | Private Buckets und Mitglieds-/Besitzerzugriff |

## Sicherheitshinweise

- `010_full_data_reset.sql` niemals in Produktion mit echten Nutzern ausführen.
- Nach dem Go-Live nur noch vorwärts gerichtete Migrationen (`013+`) ergänzen.
- Auth-Redirects in Supabase auf die jeweilige Site-URL beschränken.
- Bild-Buckets (`avatars`, `person-photos`, `family-memories`) sind privat. Nach Migration `023` nur noch kurzlebige signierte URLs über die App verwenden; keine `getPublicUrl()`-Links ausgeben.
- Signierte Bild-URLs sind zeitlich begrenzte Zugriffstokens. URLs nicht dauerhaft in öffentlichen Logs, E-Mails oder externen Seiten speichern.
