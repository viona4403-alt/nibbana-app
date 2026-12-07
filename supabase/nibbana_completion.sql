-- NIBBĀNA: pelengkapan biodata Terapis dan jadwal kerja
-- Jalankan sekali di Supabase > SQL Editor sebagai pemilik proyek.

ALTER TABLE public.therapist_profiles
  ADD COLUMN IF NOT EXISTS domicile text,
  ADD COLUMN IF NOT EXISTS massage_experience text,
  ADD COLUMN IF NOT EXISTS availability text,
  ADD COLUMN IF NOT EXISTS photo_url text;

CREATE TABLE IF NOT EXISTS public.therapist_availability (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  therapist_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  day_of_week integer NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
  start_time time NOT NULL,
  end_time time NOT NULL,
  is_available boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT therapist_availability_valid_time CHECK (end_time > start_time)
);

ALTER TABLE public.therapist_availability ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS nibbana_admin_manage_therapist_availability
  ON public.therapist_availability;
CREATE POLICY nibbana_admin_manage_therapist_availability
  ON public.therapist_availability
  FOR ALL TO authenticated
  USING (public.nibbana_is_admin())
  WITH CHECK (public.nibbana_is_admin());

DROP POLICY IF EXISTS nibbana_therapist_read_own_availability
  ON public.therapist_availability;
CREATE POLICY nibbana_therapist_read_own_availability
  ON public.therapist_availability
  FOR SELECT TO authenticated
  USING (auth.uid() = therapist_id);

DROP POLICY IF EXISTS therapist_photos_admin_upload
  ON storage.objects;
CREATE POLICY therapist_photos_admin_upload
  ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'therapist-photos' AND public.nibbana_is_admin());

DROP POLICY IF EXISTS therapist_photos_admin_read
  ON storage.objects;
CREATE POLICY therapist_photos_admin_read
  ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'therapist-photos' AND public.nibbana_is_admin());
