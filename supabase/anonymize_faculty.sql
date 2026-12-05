-- ═══════════════════════════════════════════════════════════════════════════
-- FacultyTrack — Replace real faculty names and photos with made-up ones
-- 2026-10-17; American names and stock photos since 2026-11-24
--
-- Faculty may not be shown by their real name or photo without their consent.
-- Every faculty account gets a made-up American name and a stock photo of
-- someone else from the list in step 1, in the order the accounts were
-- created. Titles (Prof., Dr. …) are cleared, since a title can identify
-- someone on its own.
--
-- The photos are free Unsplash portraits (Unsplash License: free to use,
-- no permission or credit needed), cropped to 256×256 and shipped with the
-- app in public/faculty/. Each one's photographer and source page are noted
-- beside its name in step 1.
--
-- What changes, for faculty accounts only (role = 'faculty'):
--   * profiles: the made-up name and its photo; title cleared
--   * the login account's metadata (auth.users), where the sign-up form kept
--     its own copy of the name and title
--   * notifications that quote a faculty name:
--       - an earlier placeholder ("Faculty Member 03") is rewritten to the
--         new name, so those notifications stay
--       - a real name: the notification is deleted. It was written from the
--         real name ("Dr. … accepted your meeting request") and would keep
--         showing it.
-- What does not change:
--   * logins: email addresses and passwords stay exactly as they are
--   * students and admins
--   * statuses, requests, submissions, announcements, classrooms: they still
--     belong to the same accounts and now show the new names
--   * text people typed themselves (messages, notes, feedback)
--
-- BEFORE RUNNING
--   1. Deploy the app with the photos first (push to main; Vercel builds it).
--      The photo links point at public/faculty/, and until those files are
--      live the photos show as broken images.
--   2. Take a backup with supabase/backup_snapshot.sql (step 2) and keep the
--      result. It covers profiles and notifications, the two tables changed
--      here; real names cannot be brought back without it.
--
-- AFTER RUNNING
--   * The Android app shows the photos once it is rebuilt
--     (npm run android:apk), since it carries its own copy of the site.
--   * Real photos uploaded earlier are still in the public `avatars` bucket,
--     and anyone with a link can still open them. The result of this script
--     lists them: delete those in Supabase Dashboard → Storage → avatars.
--
-- Safe to re-run: a faculty member who already has a name from the list
-- keeps it, and accounts without one take the next unused names. If there
-- are more faculty accounts than names, it stops without changing anything.
--
-- HOW TO RUN
--   Supabase Dashboard → SQL Editor → New query → paste this file → Run
-- ═══════════════════════════════════════════════════════════════════════════

BEGIN;

-- ── 1. The made-up names and their photos ──────────────────────────────────
-- Each photo is public/faculty/<name>.jpg. To add names, add rows here and a
-- matching 256×256 photo there.
CREATE TEMP TABLE faculty_names (
  n         INT  PRIMARY KEY,
  full_name TEXT NOT NULL UNIQUE,
  photo     TEXT NOT NULL
) ON COMMIT DROP;

INSERT INTO faculty_names (n, full_name, photo) VALUES
  ( 1, 'Margaret Ellis',   '/faculty/margaret-ellis.jpg'),        -- Abigail Boone, unsplash.com/photos/U12B9AzPuqg
  ( 2, 'Richard Dalton',   '/faculty/richard-dalton.jpg'),        -- Vitaly Gariev, unsplash.com/photos/kF_54A8qDuE
  ( 3, 'Patricia Morgan',  '/faculty/patricia-morgan.jpg'),       -- Md Ishak Rahman, unsplash.com/photos/WpY9Bh0vTDU
  ( 4, 'Thomas Avery',     '/faculty/thomas-avery.jpg'),          -- Vitaliy Shevchenko, unsplash.com/photos/ZNeJb9qaKcQ
  ( 5, 'Karen Sullivan',   '/faculty/karen-sullivan.jpg'),        -- Tony Luginsland, unsplash.com/photos/OswNOXPNU1k
  ( 6, 'Daniel Brooks',    '/faculty/daniel-brooks.jpg'),         -- David Mumma, unsplash.com/photos/aChQUTPMhkI
  ( 7, 'Susan Holloway',   '/faculty/susan-holloway.jpg'),        -- Tony Luginsland, unsplash.com/photos/ODrd-02Q6JI
  ( 8, 'Marcus Bennett',   '/faculty/marcus-bennett.jpg'),        -- tekimax, unsplash.com/photos/0OczC2-oFsA
  ( 9, 'Diane Liu',        '/faculty/diane-liu.jpg'),             -- Centre for Ageing Better, unsplash.com/photos/Qk5kmiXJjYE
  (10, 'Michael Ferris',   '/faculty/michael-ferris.jpg'),        -- Jurica Koletić, unsplash.com/photos/7YVZYZeITc8
  (11, 'Elena Ramirez',    '/faculty/elena-ramirez.jpg'),         -- Christina @ wocintechchat.com M, unsplash.com/photos/SJvDxw0azqw
  (12, 'Steven Mercer',    '/faculty/steven-mercer.jpg'),         -- Greg Edwards, unsplash.com/photos/oz2wj86hGxA
  (13, 'Angela Price',     '/faculty/angela-price.jpg'),          -- Christina @ wocintechchat.com M, unsplash.com/photos/50TkCaP8M3A
  (14, 'Kevin Wallace',    '/faculty/kevin-wallace.jpg'),         -- Olawale Munna, unsplash.com/photos/qpyR0WKV_Cs
  (15, 'Laura Fleming',    '/faculty/laura-fleming.jpg'),         -- Vitaly Gariev, unsplash.com/photos/4OXYH7b8PKk
  (16, 'Andrew Collins',   '/faculty/andrew-collins.jpg'),        -- Jeppe Mønster, unsplash.com/photos/qIZNyuZe638
  (17, 'Katherine Ward',   '/faculty/katherine-ward.jpg'),        -- DarceyStone Photography, unsplash.com/photos/KmRM8RkL2ZI
  (18, 'Mark Ellison',     '/faculty/mark-ellison.jpg'),          -- LinkedIn Sales Solutions, unsplash.com/photos/pAtA8xe_iVM
  (19, 'Deborah Hayes',    '/faculty/deborah-hayes.jpg'),         -- Gill Ramsay, unsplash.com/photos/Ya85swr-Hhs
  (20, 'Paul Granger',     '/faculty/paul-granger.jpg'),          -- The Connected Narrative, unsplash.com/photos/N8lRH2uxih4
  (21, 'Monica Jenkins',   '/faculty/monica-jenkins.jpg'),        -- Christina @ wocintechchat.com M, unsplash.com/photos/kXmKqYOGA4Y
  (22, 'Ryan Mitchell',    '/faculty/ryan-mitchell.jpg'),         -- Tony Luginsland, unsplash.com/photos/bbOOTiq-EPA
  (23, 'Rachel Dunn',      '/faculty/rachel-dunn.jpg'),           -- Vitaly Gariev, unsplash.com/photos/V-naKURdcxw
  (24, 'Eric Chen',        '/faculty/eric-chen.jpg'),             -- Dalton Ngangi, unsplash.com/photos/QWS5ingwMh0
  (25, 'Emily Sawyer',     '/faculty/emily-sawyer.jpg'),          -- amirreza momennia, unsplash.com/photos/QuDxxWypu9U
  (26, 'Christopher Hale', '/faculty/christopher-hale.jpg'),      -- Danny Postma, unsplash.com/photos/zNxOw2JFNKs
  (27, 'Michelle Kim',     '/faculty/michelle-kim.jpg'),          -- Tai Ngo, unsplash.com/photos/vVIq9vb7RvI
  (28, 'Robert Lawson',    '/faculty/robert-lawson.jpg'),         -- Jadon Johnson, unsplash.com/photos/wyIs3Qd0r6o
  (29, 'Allison Reed',     '/faculty/allison-reed.jpg'),          -- PodMatch, unsplash.com/photos/2mMhaoBGjCs
  (30, 'Brian Foster',     '/faculty/brian-foster.jpg'),          -- PodMatch, unsplash.com/photos/C_3bm-xHsrQ
  (31, 'Sofia Alvarez',    '/faculty/sofia-alvarez.jpg'),         -- Philip White, unsplash.com/photos/O3D-teBz0Bg
  (32, 'Gregory Shaw',     '/faculty/gregory-shaw.jpg'),          -- steffen wienberg, unsplash.com/photos/ml-pxK0Ovmw
  (33, 'Denise Carter',    '/faculty/denise-carter.jpg'),         -- Christina @ wocintechchat.com M, unsplash.com/photos/_5_CBVCLBsY
  (34, 'Jonathan Pierce',  '/faculty/jonathan-pierce.jpg'),       -- Filip Rankovic Grobgaard, unsplash.com/photos/tmwHp7-5LP4
  (35, 'Amy Tran',         '/faculty/amy-tran.jpg'),              -- Christina @ wocintechchat.com M, unsplash.com/photos/PlikkWB79qs
  (36, 'Jason Porter',     '/faculty/jason-porter.jpg'),          -- itay verchik, unsplash.com/photos/YmQ8TrsieE4
  (37, 'Nicole Barnes',    '/faculty/nicole-barnes.jpg'),         -- Compagnons, unsplash.com/photos/jzz_3jWMzHA
  (38, 'Matthew Bradley',  '/faculty/matthew-bradley.jpg'),       -- Jeremy McGilvrey, unsplash.com/photos/Mum-4dB0VsE
  (39, 'Melissa Grant',    '/faculty/melissa-grant.jpg'),         -- Kawê Rodrigues, unsplash.com/photos/ERbgk96BOGg
  (40, 'David Nguyen',     '/faculty/david-nguyen.jpg');          -- Redd Francisco, unsplash.com/photos/v6771a4avV4

-- ── 2. Who gets which name ─────────────────────────────────────────────────
-- A faculty member who already has a name from the list keeps it (if two
-- accounts somehow share one, the older keeps it). The rest take the unused
-- names in list order, oldest account first.
CREATE TEMP TABLE faculty_rename ON COMMIT DROP AS
WITH faculty AS (
  SELECT p.id, p.full_name AS old_name, p.created_at,
         CASE WHEN ROW_NUMBER() OVER (PARTITION BY l.n ORDER BY p.created_at, p.id) = 1
              THEN l.n END AS kept
    FROM public.profiles p
    LEFT JOIN faculty_names l ON l.full_name = p.full_name
   WHERE p.role = 'faculty'
),
waiting AS (
  SELECT id, old_name, ROW_NUMBER() OVER (ORDER BY created_at, id) AS k
    FROM faculty
   WHERE kept IS NULL
),
unused AS (
  SELECT n, ROW_NUMBER() OVER (ORDER BY n) AS k
    FROM faculty_names
   WHERE n NOT IN (SELECT kept FROM faculty WHERE kept IS NOT NULL)
)
SELECT f.id, f.old_name, l.full_name AS new_name, l.photo
  FROM faculty f
  JOIN faculty_names l ON l.n = f.kept
UNION ALL
SELECT w.id, w.old_name, l.full_name, l.photo
  FROM waiting w
  LEFT JOIN unused u        ON u.k = w.k
  LEFT JOIN faculty_names l ON l.n = u.n;

DO $$
DECLARE
  short INT := (SELECT COUNT(*) FROM faculty_rename WHERE new_name IS NULL);
BEGIN
  IF short > 0 THEN
    RAISE EXCEPTION 'There are % more faculty accounts than names, so nothing was changed. Add at least % rows to step 1, with their photos in public/faculty/, and run again.', short, short;
  END IF;
END $$;

-- ── 3. Notifications that quote a faculty name ─────────────────────────────
-- A real name: deleted while the name is still known.
DELETE FROM public.notifications n
 USING faculty_rename f
 WHERE f.old_name !~ '^Faculty Member [0-9]+$'
   AND f.old_name NOT IN (SELECT full_name FROM faculty_names)
   AND position(f.old_name IN n.body) > 0;

-- An earlier placeholder: rewritten to the new name, one name at a time so a
-- notification quoting two faculty members gets both.
DO $$
DECLARE
  r RECORD;
BEGIN
  FOR r IN SELECT old_name, new_name
             FROM faculty_rename
            WHERE old_name ~ '^Faculty Member [0-9]+$'
  LOOP
    UPDATE public.notifications
       SET body = replace(body, r.old_name, r.new_name)
     WHERE position(r.old_name IN body) > 0;
  END LOOP;
END $$;

-- ── 4. Profiles ────────────────────────────────────────────────────────────
UPDATE public.profiles p
   SET full_name  = f.new_name,
       honorific  = NULL,
       avatar_url = f.photo
  FROM faculty_rename f
 WHERE p.id = f.id;

-- ── 5. The login account's own copy of the name ────────────────────────────
-- In its own block so that, if this project does not allow editing auth.users
-- from the SQL Editor, the steps above still go through and a notice says so.
DO $$
BEGIN
  UPDATE auth.users u
     SET raw_user_meta_data = (COALESCE(u.raw_user_meta_data, '{}'::jsonb) - 'honorific')
                              || jsonb_build_object('full_name', f.new_name)
    FROM faculty_rename f
   WHERE u.id = f.id;
EXCEPTION WHEN insufficient_privilege THEN
  RAISE NOTICE 'Login metadata left unchanged (%). Names and photos in the app were still replaced.', SQLERRM;
END $$;

COMMIT;

-- ── 6. Result: every faculty account, and old photo files to delete ────────
SELECT p.full_name  AS faculty,
       p.email      AS login_email,
       p.avatar_url AS photo,
       CASE WHEN p.avatar_url = '/faculty/' || lower(replace(p.full_name, ' ', '-')) || '.jpg'
             AND p.honorific IS NULL
            THEN 'OK' ELSE 'CHECK' END AS profile,
       COALESCE((SELECT string_agg(o.name, ', ' ORDER BY o.name)
                   FROM storage.objects o
                  WHERE o.bucket_id = 'avatars' AND o.name LIKE p.id::text || '.%'),
                '—') AS delete_in_storage
  FROM public.profiles p
 WHERE p.role = 'faculty'
 ORDER BY p.created_at, p.id;
