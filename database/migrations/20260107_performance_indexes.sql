-- Profiles
create index if not exists idx_profiles_role on profiles(role);

-- Kelas
create index if not exists idx_kelas_dosen_id on kelas(dosen_id);
create unique index if not exists idx_kelas_kode_unique on kelas(kode);

-- Kelas Mahasiswa
create index if not exists idx_km_kelas_id on kelas_mahasiswa(kelas_id);
create index if not exists idx_km_mahasiswa_id on kelas_mahasiswa(mahasiswa_id);

-- Materi
create index if not exists idx_materi_kelas_id on materi(kelas_id);
create index if not exists idx_materi_dosen_id on materi(dosen_id);

-- Kuis
create index if not exists idx_kuis_dosen_id on kuis(dosen_id);

-- Tugas
create index if not exists idx_tugas_kelas_id on tugas(kelas_id);
create index if not exists idx_tugas_dosen_id on tugas(dosen_id);

-- Tugas Submission
create index if not exists idx_ts_tugas_id on tugas_submission(tugas_id);
create index if not exists idx_ts_mahasiswa_id on tugas_submission(mahasiswa_id);

-- Praktikum Submission
create index if not exists idx_ps_mahasiswa_id on praktikum_submission(mahasiswa_id);

-- Notes
create index if not exists idx_notes_owner_id on notes(owner_id);
