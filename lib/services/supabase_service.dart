import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // =====================
  // NOTIFICATIONS / DASHBOARD
  // =====================

  Future<List<Map<String, dynamic>>> getStudentUpcomingDeadlines() async {
    final user = currentUser;
    if (user == null) return [];

    try {
      // 1. Get enrolled classes
      final enrolled = await _client
          .from('kelas_mahasiswa')
          .select('kelas_id')
          .eq('mahasiswa_id', user.id);

      if (enrolled.isEmpty) return [];

      final classIds = (enrolled as List).map((e) => e['kelas_id']).toList();

      // 2. Get Tugas
      final now = DateTime.now().toUtc().toIso8601String();

      final tugasData = await _client
          .from('tugas')
          .select(
            'id, judul, deadline, deskripsi, tipe, file_url, link_url, kelas(nama)',
          )
          .filter('kelas_id', 'in', classIds)
          .gt('deadline', now)
          .order('deadline', ascending: true)
          .limit(10); // Fetch more initially to allow filtering

      // 3. Get Kuis
      final kuisData = await _client
          .from('kuis')
          .select(
            'id, judul, deadline, deskripsi, durasi_total_menit, kode, tipe, kelas(nama)',
          )
          .filter('kelas_id', 'in', classIds)
          .gt('deadline', now)
          .order('deadline', ascending: true)
          .limit(10);

      // 4. Check submissions/completions
      // Get IDs of submitted tugas
      final submittedTugasRes = await _client
          .from('tugas_submission')
          .select('tugas_id')
          .eq('mahasiswa_id', user.id);
      final submittedTugasIds = (submittedTugasRes as List)
          .map((e) => e['tugas_id'])
          .toSet();

      // Get IDs of completed kuis
      final completedKuisRes = await _client
          .from('hasil_kuis')
          .select('kuis_id')
          .eq('mahasiswa_id', user.id);
      final completedKuisIds = (completedKuisRes as List)
          .map((e) => e['kuis_id'])
          .toSet();

      // 5. Combine and Filter
      final List<Map<String, dynamic>> combined = [];

      for (var t in tugasData) {
        if (!submittedTugasIds.contains(t['id'])) {
          combined.add({
            'type': 'Tugas',
            'id': t['id'],
            'judul': t['judul'],
            'deadline': t['deadline'],
            'deskripsi': t['deskripsi'],
            'tipe': t['tipe'],
            'file_url': t['file_url'],
            'link_url': t['link_url'],
            'kelas_nama': t['kelas']?['nama'] ?? '-',
          });
        }
      }

      for (var k in kuisData) {
        if (!completedKuisIds.contains(k['id'])) {
          combined.add({
            'type': 'Kuis',
            'id': k['id'],
            'judul': k['judul'],
            'deadline': k['deadline'],
            'deskripsi': k['deskripsi'],
            'durasi_total_menit': k['durasi_total_menit'],
            'kode': k['kode'],
            'tipe': k['tipe'],
            'kelas_nama': k['kelas']?['nama'] ?? '-',
          });
        }
      }

      // Sort again by deadline
      combined.sort((a, b) {
        final da = DateTime.parse(a['deadline']);
        final db = DateTime.parse(b['deadline']);
        return da.compareTo(db);
      });

      return combined.take(5).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching deadlines: $e');
      return [];
    }
  }

  // =====================
  // AUTH
  // =====================

  User? get currentUser => _client.auth.currentUser;

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  Future<String?> getUserRoleOptimistic() async {
    final user = currentUser;
    if (user == null) return null;
    final Map<String, dynamic>? meta = user.userMetadata;
    final dynamic roleMeta = meta?['role'];
    if ((user.email ?? '').toLowerCase() == 'adminlabmedin@gmail.com') {
      return 'admin';
    }
    if (roleMeta is String && roleMeta.isNotEmpty) {
      return roleMeta;
    }
    try {
      return await getUserRole();
    } catch (_) {
      return null;
    }
  }

  Future<void> ensureProfileRow({String? role}) async {
    final user = currentUser;
    if (user == null) return;
    final Map<String, dynamic>? meta = user.userMetadata;
    final dynamic roleMeta = role ?? meta?['role'];
    final String finalRole = (roleMeta is String && roleMeta.isNotEmpty)
        ? roleMeta
        : ((user.email ?? '').toLowerCase() == 'adminlabmedin@gmail.com'
              ? 'admin'
              : 'mahasiswa');
    await _client.from('profiles').upsert({
      'id': user.id,
      'email': user.email,
      'role': finalRole,
    });
  }

  // =====================
  // ROLE
  // =====================

  Future<String?> getUserRole() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;
    return data['role'];
  }

  // =====================
  // MATERI
  // =====================

  Future<void> insertMateri({
    required String judul,
    required String deskripsi,
    required String kelasId,
    String tipe = 'teks', // teks, file, link
    String? fileUrl,
    String? linkUrl,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    await _client.from('materi').insert({
      'judul': judul,
      'deskripsi': deskripsi,
      'kelas_id': kelasId,
      'dosen_id': user.id,
      'tipe': tipe,
      'file_url': fileUrl,
      'link_url': linkUrl,
    });
  }

  Future<String> uploadFile(
    String bucket,
    String path,
    List<int> bytes, {
    String? contentType,
  }) async {
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    final url = _client.storage.from(bucket).getPublicUrl(path);
    return url;
  }

  Future<List<Map<String, dynamic>>> getMateriByDosen() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final data = await _client
        .from('materi')
        .select()
        .eq('dosen_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Stream<List<Map<String, dynamic>>> streamMateriByDosen() {
    final user = currentUser;
    if (user == null) {
      return Stream.value(const []);
    }
    return _client
        .from('materi')
        .stream(primaryKey: ['id'])
        .eq('dosen_id', user.id)
        .order('created_at', ascending: false)
        .map((e) => List<Map<String, dynamic>>.from(e));
  }

  Future<void> updateMateri({
    required String id,
    String? judul,
    String? deskripsi,
    String? tipe,
    String? fileUrl,
    String? linkUrl,
  }) async {
    final payload = <String, dynamic>{};
    if (judul != null) payload['judul'] = judul;
    if (deskripsi != null) payload['deskripsi'] = deskripsi;
    if (tipe != null) payload['tipe'] = tipe;
    if (fileUrl != null) payload['file_url'] = fileUrl;
    if (linkUrl != null) payload['link_url'] = linkUrl;
    await _client.from('materi').update(payload).eq('id', id);
  }

  Future<void> deleteMateri(String id) async {
    await _client.from('materi').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> getMateri() async {
    final data = await _client
        .from('materi')
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  // =====================
  // PRAKTIKUM
  // =====================

  Future<void> submitPraktikum({
    required String praktikumId,
    required String hasil,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    await _client.from('praktikum_submission').insert({
      'praktikum_id': praktikumId,
      'mahasiswa_id': user.id,
      'hasil': hasil,
    });
  }

  Future<void> createPraktikumSubmission({
    required String kelasId,
    required String judul,
    required String modul,
    required int kotak1,
    required int kotak2,
    required int kotak3,
    required int kotak4,
    required int totalSel,
    required double faktorPengenceran,
    required double volumeKamarHitung,
    required double hasilAkhir,
    String? fotoUrl,
    String? screenshotUrl,
    String? catatan,
    String? kesimpulan,
    String status = 'draft',
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    await _client.from('praktikum_submission').insert({
      'mahasiswa_id': user.id,
      'kelas_id': kelasId,
      'judul': judul,
      'modul': modul,
      'status': status,
      'kotak_1': kotak1,
      'kotak_2': kotak2,
      'kotak_3': kotak3,
      'kotak_4': kotak4,
      'total_sel': totalSel,
      'faktor_pengenceran': faktorPengenceran,
      'volume_kamar_hitung': volumeKamarHitung,
      'hasil_akhir': hasilAkhir,
      'foto_mikroskop_url': fotoUrl,
      'screenshot_simulator_url': screenshotUrl,
      'catatan': catatan,
      'kesimpulan': kesimpulan,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      if (status == 'submitted')
        'submitted_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getPraktikumSubmission() async {
    final data = await _client
        .from('praktikum_submission')
        .select()
        .order('updated_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getPraktikumSubmissionByKelas(
    String kelasId,
  ) async {
    final data = await _client
        .from('praktikum_submission')
        .select('*, mahasiswa:profiles(full_name, email)')
        .eq('kelas_id', kelasId)
        .eq('status', 'submitted')
        .order('submitted_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getPraktikumSubmissionByMahasiswa() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final data = await _client
        .from('praktikum_submission')
        .select('*, kelas(nama)')
        .eq('mahasiswa_id', user.id)
        .eq(
          'status',
          'submitted',
        ) // Only show submitted ones in gradebook usually? Or all? User said "hasil... yang sudah di submit... nilainya tertera". So show submitted ones with their grades.
        .order('submitted_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> updatePraktikumSubmission({
    required String id,
    String? hasil,
    num? nilai,
    String? feedback,
  }) async {
    final payload = <String, dynamic>{};
    if (hasil != null) payload['hasil'] = hasil;
    if (nilai != null) payload['nilai'] = nilai;
    if (feedback != null) payload['feedback'] = feedback;
    await _client.from('praktikum_submission').update(payload).eq('id', id);
  }

  Future<void> updateStudentPraktikumSubmission({
    required String id,
    required String judul,
    required String modul,
    required int kotak1,
    required int kotak2,
    required int kotak3,
    required int kotak4,
    required int totalSel,
    required double faktorPengenceran,
    required double volumeKamarHitung,
    required double hasilAkhir,
    String? fotoUrl,
    String? screenshotUrl,
    String? catatan,
    String? kesimpulan,
    String status = 'draft',
  }) async {
    final payload = <String, dynamic>{
      'judul': judul,
      'modul': modul,
      'status': status,
      'kotak_1': kotak1,
      'kotak_2': kotak2,
      'kotak_3': kotak3,
      'kotak_4': kotak4,
      'total_sel': totalSel,
      'faktor_pengenceran': faktorPengenceran,
      'volume_kamar_hitung': volumeKamarHitung,
      'hasil_akhir': hasilAkhir,
      'catatan': catatan,
      'kesimpulan': kesimpulan,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (fotoUrl != null) payload['foto_mikroskop_url'] = fotoUrl;
    if (screenshotUrl != null) {
      payload['screenshot_simulator_url'] = screenshotUrl;
    }
    if (status == 'submitted') {
      payload['submitted_at'] = DateTime.now().toIso8601String();
    }

    await _client.from('praktikum_submission').update(payload).eq('id', id);
  }

  Future<void> deletePraktikumSubmission(String id) async {
    await _client.from('praktikum_submission').delete().eq('id', id);
  }

  // =====================
  // KELAS
  // =====================

  Future<List<Map<String, dynamic>>> getKelasByDosen() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final data = await _client
        .from('kelas')
        .select()
        .eq('dosen_id', user.id)
        .order('id');
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> insertKelas({required String nama, String? jadwal}) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    await _client.from('kelas').insert({
      'nama': nama,
      'jadwal': jadwal,
      'dosen_id': user.id,
    });
  }

  Future<void> deleteKelas(String id) async {
    await _client.from('kelas').delete().eq('id', id);
  }

  // =====================
  // KUIS & SOAL (GAMIFICATION)
  // =====================

  Future<List<Map<String, dynamic>>> getKuisByDosen() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final data = await _client
        .from('kuis')
        .select('*, kelas(nama)')
        .eq('dosen_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getAllKuis() async {
    final data = await _client
        .from('kuis')
        .select('*, kelas(nama), profiles(full_name)')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<Map<String, dynamic>> insertKuis({
    required String judul,
    String? tipe,
    String? deskripsi,
    int? durasi,
    String? kelasId,
    DateTime? deadline,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    // Generate simple 6-char code
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final now = DateTime.now().millisecondsSinceEpoch;
    var kode = '';
    for (var i = 0; i < 6; i++) {
      kode += chars[(now + i) % chars.length];
    }

    final res = await _client
        .from('kuis')
        .insert({
          'judul': judul,
          'tipe': tipe,
          'deskripsi': deskripsi,
          'durasi_total_menit': durasi ?? 60,
          'dosen_id': user.id,
          'kode': kode,
          'kelas_id': kelasId,
          'deadline': deadline?.toUtc().toIso8601String(),
        })
        .select()
        .single();

    return res;
  }

  Future<void> updateKuis({
    required String id,
    String? judul,
    String? tipe,
    String? deskripsi,
    int? durasi,
    String? kelasId,
    DateTime? deadline,
  }) async {
    final payload = <String, dynamic>{};
    if (judul != null) payload['judul'] = judul;
    if (tipe != null) payload['tipe'] = tipe;
    if (deskripsi != null) payload['deskripsi'] = deskripsi;
    if (durasi != null) payload['durasi_total_menit'] = durasi;
    if (kelasId != null) payload['kelas_id'] = kelasId;
    if (deadline != null) {
      payload['deadline'] = deadline.toUtc().toIso8601String();
    }

    await _client.from('kuis').update(payload).eq('id', id);
  }

  Future<void> deleteKuis(String id) async {
    final response = await _client.from('kuis').delete().eq('id', id).select();
    if (response.isEmpty) {
      throw Exception(
        'Gagal menghapus kuis. Mungkin Anda bukan pemiliknya atau kuis tidak ditemukan.',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getHasilKuisByKelas(String kelasId) async {
    // Mengambil hasil kuis yang kuisnya memiliki kelas_id sesuai
    final data = await _client
        .from('hasil_kuis')
        .select(
          '*, kuis!inner(id, judul, kelas_id), mahasiswa:profiles!hasil_kuis_mahasiswa_id_fkey(full_name, email)',
        )
        .eq('kuis.kelas_id', kelasId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  // --- SOAL ---

  Future<List<Map<String, dynamic>>> getSoalByKuis(String kuisId) async {
    final data = await _client
        .from('soal')
        .select('*, jawaban(*)')
        .eq('kuis_id', kuisId)
        .order('created_at');
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> insertSoal({
    required String kuisId,
    required String pertanyaan,
    required String tipe, // 'pg' or 'esai'
    required int bobot,
    required int durasiDetik,
    List<Map<String, dynamic>>?
    jawabanList, // [{teks: 'A', is_correct: true}, ...]
  }) async {
    // 1. Insert Soal
    final soalRes = await _client
        .from('soal')
        .insert({
          'kuis_id': kuisId,
          'pertanyaan': pertanyaan,
          'tipe': tipe,
          'bobot': bobot,
          'durasi_detik': durasiDetik,
        })
        .select()
        .single();

    final soalId = soalRes['id'];

    // 2. Insert Jawaban if PG
    if (tipe == 'pg' && jawabanList != null && jawabanList.isNotEmpty) {
      final answersPayload = jawabanList
          .map(
            (j) => {
              'soal_id': soalId,
              'teks_jawaban': j['teks'],
              'is_correct': j['is_correct'] ?? false,
            },
          )
          .toList();

      await _client.from('jawaban').insert(answersPayload);
    }
  }

  Future<void> updateSoal({
    required String id,
    String? pertanyaan,
    String? tipe,
    int? bobot,
    int? durasiDetik,
    List<Map<String, dynamic>>? jawabanList,
  }) async {
    final payload = <String, dynamic>{};
    if (pertanyaan != null) payload['pertanyaan'] = pertanyaan;
    if (tipe != null) payload['tipe'] = tipe;
    if (bobot != null) payload['bobot'] = bobot;
    if (durasiDetik != null) payload['durasi_detik'] = durasiDetik;

    await _client.from('soal').update(payload).eq('id', id);

    // Update jawaban (for PG)
    // Strategy: Delete old answers, insert new ones.
    // Warning: This breaks existing submissions referencing answer IDs.
    if (tipe == 'pg' && jawabanList != null) {
      // Delete existing answers
      await _client.from('jawaban').delete().eq('soal_id', id);

      // Insert new answers
      final answersPayload = jawabanList
          .map(
            (j) => {
              'soal_id': id,
              'teks_jawaban': j['teks'],
              'is_correct': j['is_correct'] ?? false,
            },
          )
          .toList();
      await _client.from('jawaban').insert(answersPayload);
    }
  }

  Future<void> deleteSoal(String id) async {
    await _client.from('soal').delete().eq('id', id);
  }

  // --- PENGERJAAN (MAHASISWA) ---

  Future<Map<String, dynamic>?> getKuisByKode(String kode) async {
    final data = await _client
        .from('kuis')
        .select()
        .eq('kode', kode)
        .maybeSingle();
    return data;
  }

  // Submit jawaban per soal (Real-time feedback)
  // Returns: {'is_correct': bool, 'poin': int, 'correct_answer_id': string?}
  Future<Map<String, dynamic>> submitJawabanSoal({
    required String kuisId, // Untuk validasi/context
    required String soalId,
    required String jawabanUser, // ID jawaban if PG, Text if Esai
    required int sisaWaktuDetik,
    required int durasiAwalDetik,
  }) async {
    // 1. Get Soal & Kunci Jawaban
    final soal = await _client
        .from('soal')
        .select('*, jawaban(*)')
        .eq('id', soalId)
        .single();

    bool isCorrect = false;
    int poin = 0;
    String? correctAnswerId;

    if (soal['tipe'] == 'pg') {
      final List jawabanList = soal['jawaban'];
      final kunci = jawabanList.firstWhere(
        (j) => j['is_correct'] == true,
        orElse: () => null,
      );

      if (kunci != null) {
        correctAnswerId = kunci['id'];
        if (jawabanUser == kunci['id']) {
          isCorrect = true;
        }
      }
    } else {
      // Esai logic (sementara manual true/false atau pending, kita anggap true for simplicity or need manual review)
      // For now, let's assume auto-correct is not possible for Esai without AI/Exact match
      // Kita set false dulu, nanti dosen yang nilai.
      isCorrect = false;
    }

    // Hitung Skor Gamification
    // Rumus: Bobot * (1 + (Sisa Waktu / Durasi) * 0.5) -> Bonus kecepatan max 50%
    if (isCorrect) {
      final bobot = (soal['bobot'] as num).toInt();
      double multiplier = 1.0;
      if (durasiAwalDetik > 0) {
        multiplier += (sisaWaktuDetik / durasiAwalDetik) * 0.5;
      }
      poin = (bobot * multiplier).round();
    }

    return {
      'is_correct': isCorrect,
      'poin': poin,
      'correct_answer_id': correctAnswerId,
    };
  }

  // Finalize Kuis
  Future<void> submitHasilKuis({
    required String kuisId,
    required int totalNilai,
    required int xpEarned,
    required List<Map<String, dynamic>>
    detailJawaban, // [{soal_id, jawaban, is_correct, poin, waktu}, ...]
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User login required');

    // 1. Insert Header
    final hasil = await _client
        .from('hasil_kuis')
        .insert({
          'kuis_id': kuisId,
          'mahasiswa_id': user.id,
          'total_nilai': totalNilai,
          'xp_earned': xpEarned,
          'waktu_selesai': DateTime.now().toIso8601String(),
        })
        .select()
        .single();

    final hasilId = hasil['id'];

    // 2. Insert Detail
    final detailPayload = detailJawaban
        .map(
          (d) => {
            'hasil_kuis_id': hasilId,
            'soal_id': d['soal_id'],
            'jawaban_mahasiswa': d['jawaban'],
            'is_correct': d['is_correct'],
            'poin_diperoleh': d['poin'],
            'waktu_menjawab_detik': d['waktu'],
          },
        )
        .toList();

    if (detailPayload.isNotEmpty) {
      await _client.from('detail_jawaban_mahasiswa').insert(detailPayload);
    }

    // 3. Update User Gamification Stats
    await _updateUserGamification(user.id, xpEarned, totalNilai);
  }

  Future<void> _updateUserGamification(
    String userId,
    int xpAdd,
    int scoreAdd,
  ) async {
    final existing = await _client
        .from('user_gamification')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    int newLevel = 1;
    int currentXp = xpAdd;
    int totalScore = scoreAdd;

    if (existing != null) {
      currentXp += (existing['current_xp'] as num).toInt();
      totalScore += (existing['total_score'] as num).toInt();
      // Level up logic: Level = 1 + (XP / 1000)
      newLevel = 1 + (currentXp ~/ 1000);
    }

    await _client.from('user_gamification').upsert({
      'user_id': userId,
      'current_xp': currentXp,
      'level': newLevel,
      'total_score': totalScore,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, dynamic>> getUserGamificationStats() async {
    final user = currentUser;
    if (user == null) return {};
    final data = await _client
        .from('user_gamification')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();
    return data ?? {'level': 1, 'current_xp': 0, 'total_score': 0};
  }

  // =====================
  // ADMIN: PROFILES & COUNTS
  // =====================

  Future<List<Map<String, dynamic>>> getProfiles() async {
    final data = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> updateUserRole({
    required String id,
    required String role,
  }) async {
    await _client.from('profiles').update({'role': role}).eq('id', id);
  }

  Future<void> updateUserStatus({
    required String id,
    required String status,
  }) async {
    await _client.from('profiles').update({'status': status}).eq('id', id);
  }

  Future<void> deleteProfile(String id) async {
    await _client.from('profiles').delete().eq('id', id);
  }

  Future<void> sendResetPasswordEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email, redirectTo: null);
  }

  Future<Map<String, int>> getDashboardCounts() async {
    final m = await _client
        .from('profiles')
        .select('id')
        .eq('role', 'mahasiswa');
    final d = await _client.from('profiles').select('id').eq('role', 'dosen');
    final k = await _client.from('kelas').select('id');
    final ml = m.length;
    final dl = d.length;
    final kl = k.length;
    return {'mahasiswa': ml, 'dosen': dl, 'kelas': kl};
  }

  Stream<List<Map<String, dynamic>>> streamProfiles() {
    return _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .order('id')
        .map((e) => List<Map<String, dynamic>>.from(e));
  }

  Stream<List<Map<String, dynamic>>> streamKelas() {
    return _client
        .from('kelas')
        .stream(primaryKey: ['id'])
        .order('id')
        .map((e) => List<Map<String, dynamic>>.from(e));
  }

  Stream<List<Map<String, dynamic>>> streamKelasByDosen() {
    final user = currentUser;
    if (user == null) {
      return Stream.value(const []);
    }
    return _client
        .from('kelas')
        .stream(primaryKey: ['id'])
        .eq('dosen_id', user.id)
        .order('id')
        .map((e) => List<Map<String, dynamic>>.from(e));
  }

  // =====================
  // PROFILE
  // =====================

  Future<Map<String, dynamic>?> getMyProfile() async {
    final user = currentUser;
    if (user == null) return null;
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    return data;
  }

  Future<void> updateMyProfile({String? fullName, String? avatarUrl}) async {
    final user = currentUser;
    if (user == null) return;
    final payload = <String, dynamic>{};
    if (fullName != null) payload['full_name'] = fullName;
    if (avatarUrl != null) payload['avatar_url'] = avatarUrl;
    await _client.from('profiles').update(payload).eq('id', user.id);
  }

  // =====================
  // MATERI UMUM (ADMIN)
  // =====================

  Future<List<Map<String, dynamic>>> getMateriUmum() async {
    final data = await _client
        .from('materi_umum')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> insertMateriUmum({
    required String judul,
    String? deskripsi,
    String tipe = 'teks',
    String? fileUrl,
    String? linkUrl,
  }) async {
    await _client.from('materi_umum').insert({
      'judul': judul,
      'deskripsi': deskripsi,
      'tipe': tipe,
      'file_url': fileUrl,
      'link_url': linkUrl,
    });
  }

  Future<void> updateMateriUmum({
    required String id,
    String? judul,
    String? deskripsi,
    String? tipe,
    String? fileUrl,
    String? linkUrl,
  }) async {
    final payload = <String, dynamic>{};
    if (judul != null) payload['judul'] = judul;
    if (deskripsi != null) payload['deskripsi'] = deskripsi;
    if (tipe != null) payload['tipe'] = tipe;
    if (fileUrl != null) payload['file_url'] = fileUrl;
    if (linkUrl != null) payload['link_url'] = linkUrl;
    await _client.from('materi_umum').update(payload).eq('id', id);
  }

  Future<void> deleteMateriUmum(String id) async {
    await _client.from('materi_umum').delete().eq('id', id);
  }

  // =====================
  // KELAS JOIN & CODE
  // =====================

  String _generateKodeKelas() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final now = DateTime.now().millisecondsSinceEpoch;
    var out = '';
    for (var i = 0; i < 6; i++) {
      out += chars[(now + i) % chars.length];
    }
    return out;
  }

  Future<Map<String, dynamic>> insertKelasWithCode({
    required String nama,
    String? jadwal,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final kode = _generateKodeKelas();
    final inserted = await _client
        .from('kelas')
        .insert({
          'nama': nama,
          'jadwal': jadwal,
          'dosen_id': user.id,
          'kode': kode,
        })
        .select()
        .single();
    return Map<String, dynamic>.from(inserted);
  }

  Future<Map<String, dynamic>?> getKelasByKode(String kode) async {
    final data = await _client
        .from('kelas')
        .select()
        .eq('kode', kode)
        .maybeSingle();
    return data;
  }

  Future<void> joinKelasByKode(String kode) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final kelas = await getKelasByKode(kode);
    if (kelas == null) throw Exception('Kelas tidak ditemukan');
    await _client.from('kelas_mahasiswa').upsert({
      'kelas_id': kelas['id'],
      'mahasiswa_id': user.id,
    });
  }

  Future<List<Map<String, dynamic>>> getKelasByMahasiswa() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    try {
      // Try using the secure RPC first (Best for avoiding RLS recursion)
      final List<dynamic> data = await _client.rpc(
        'get_student_classes',
        params: {'p_student_id': user.id},
      );

      return data
          .map((item) {
            return {
              'kelas_id': item['kelas_id'],
              'kelas': {
                'nama': item['kelas_nama'],
                'jadwal': item['kelas_jadwal'],
                'kode': item['kelas_kode'],
                'dosen': {
                  'full_name': item['dosen_full_name'],
                  'email': item['dosen_email'],
                },
              },
            };
          })
          .toList()
          .cast<Map<String, dynamic>>();
    } catch (e) {
      // Fallback to direct query if RPC doesn't exist yet (Migration not run)
      final data = await _client
          .from('kelas_mahasiswa')
          .select(
            'kelas_id, kelas:kelas(nama, jadwal, kode, dosen:profiles!fk_kelas_dosen_profiles(email, full_name))',
          )
          .eq('mahasiswa_id', user.id)
          .order('created_at');
      return List<Map<String, dynamic>>.from(data);
    }
  }

  Future<List<Map<String, dynamic>>> getMahasiswaInKelas(String kelasId) async {
    final data = await _client
        .from('kelas_mahasiswa')
        .select('mahasiswa_id, mahasiswa:profiles(email, full_name)')
        .eq('kelas_id', kelasId)
        .order('created_at');
    return List<Map<String, dynamic>>.from(data);
  }

  // =====================
  // MATERI PER KELAS
  // =====================

  Future<List<Map<String, dynamic>>> getMateriByKelas(String kelasId) async {
    final data = await _client
        .from('materi')
        .select()
        .eq('kelas_id', kelasId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  // =====================
  // TUGAS
  // =====================

  Future<void> insertTugas({
    required String judul,
    required String kelasId,
    String? deskripsi,
    String? tipe,
    String? fileUrl,
    String? linkUrl,
    DateTime? deadline,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    await _client.from('tugas').insert({
      'judul': judul,
      'kelas_id': kelasId,
      'dosen_id': user.id,
      'deskripsi': deskripsi,
      'tipe': tipe ?? 'teks',
      'file_url': fileUrl,
      'link_url': linkUrl,
      'deadline': deadline?.toUtc().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getTugasByDosen() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final data = await _client
        .from('tugas')
        .select()
        .eq('dosen_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getTugasByKelas(String kelasId) async {
    final data = await _client
        .from('tugas')
        .select()
        .eq('kelas_id', kelasId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getAllTugas() async {
    final data = await _client
        .from('tugas')
        .select('*, kelas(nama), profiles(full_name)')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> insertTugasSubmission({
    required String tugasId,
    String? fileUrl,
    String? linkUrl,
    String? catatan,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');

    // Upsert logic: if already submitted, update it? Or just insert new?
    // Let's assume one submission per tugas for now. Upsert is safer.
    // Need to find if exists first or use upsert with constraint.
    // Since we don't have a unique constraint on (tugas_id, mahasiswa_id) in the schema explicitly created above (unless I add it),
    // simple insert might duplicate.
    // Let's check if exists first.

    final existing = await _client
        .from('tugas_submission')
        .select('id')
        .eq('tugas_id', tugasId)
        .eq('mahasiswa_id', user.id)
        .maybeSingle();

    if (existing != null) {
      // Update
      await _client
          .from('tugas_submission')
          .update({
            'file_url': fileUrl,
            'link_url': linkUrl,
            'catatan': catatan,
            'submitted_at': DateTime.now().toIso8601String(),
          })
          .eq('id', existing['id']);
    } else {
      // Insert
      await _client.from('tugas_submission').insert({
        'tugas_id': tugasId,
        'mahasiswa_id': user.id,
        'file_url': fileUrl,
        'link_url': linkUrl,
        'catatan': catatan,
      });
    }
  }

  Future<void> deleteTugasSubmission(String id) async {
    await _client.from('tugas_submission').delete().eq('id', id);
  }

  Future<Map<String, dynamic>?> getMySubmissionForTugas(String tugasId) async {
    final user = currentUser;
    if (user == null) return null;
    final data = await _client
        .from('tugas_submission')
        .select()
        .eq('tugas_id', tugasId)
        .eq('mahasiswa_id', user.id)
        .maybeSingle();
    return data;
  }

  Future<void> updateTugas({
    required String id,
    String? judul,
    String? deskripsi,
    String? tipe,
    String? fileUrl,
    String? linkUrl,
    DateTime? deadline,
  }) async {
    final payload = <String, dynamic>{};
    if (judul != null) payload['judul'] = judul;
    if (deskripsi != null) payload['deskripsi'] = deskripsi;
    if (tipe != null) payload['tipe'] = tipe;
    if (fileUrl != null) payload['file_url'] = fileUrl;
    if (linkUrl != null) payload['link_url'] = linkUrl;
    if (deadline != null) {
      payload['deadline'] = deadline.toUtc().toIso8601String();
    }
    await _client.from('tugas').update(payload).eq('id', id);
  }

  Future<void> deleteTugas(String id) async {
    await _client.from('tugas').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> getTugasSubmissionByTugas(
    String tugasId,
  ) async {
    final data = await _client
        .from('tugas_submission')
        .select('*, mahasiswa:profiles(full_name, email)')
        .eq('tugas_id', tugasId)
        .order('submitted_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getTugasSubmissionByKelas(
    String kelasId,
  ) async {
    final tugas = await _client
        .from('tugas')
        .select('id, judul')
        .eq('kelas_id', kelasId);
    final tugasList = List<Map<String, dynamic>>.from(tugas);
    if (tugasList.isEmpty) return [];
    final ids = tugasList.map((e) => e['id']).toList();
    final orExpr = ids.map((id) => 'tugas_id.eq.$id').join(',');
    final subs = await _client
        .from('tugas_submission')
        .select('*, mahasiswa:profiles(full_name, email)')
        .or(orExpr)
        .order('submitted_at', ascending: false);
    final subsList = List<Map<String, dynamic>>.from(subs);
    final judulMap = {for (final t in tugasList) t['id']: t['judul']};
    for (final s in subsList) {
      s['tugas_judul'] = judulMap[s['tugas_id']];
    }
    return subsList;
  }

  Future<void> updateTugasSubmission({
    required String id,
    num? nilai,
    String? feedback,
  }) async {
    final payload = <String, dynamic>{};
    if (nilai != null) payload['nilai'] = nilai;
    if (feedback != null) payload['feedback'] = feedback;
    await _client.from('tugas_submission').update(payload).eq('id', id);
  }

  // =====================
  // NOTES (MAHASISWA)
  // =====================

  Future<List<Map<String, dynamic>>> getMyNotes() async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    final data = await _client
        .from('notes')
        .select()
        .eq('owner_id', user.id)
        .order('updated_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> insertNote(String text) async {
    final user = currentUser;
    if (user == null) throw Exception('User belum login');
    await _client.from('notes').insert({'owner_id': user.id, 'text': text});
  }

  Future<void> updateNote({required String id, required String text}) async {
    await _client.from('notes').update({'text': text}).eq('id', id);
  }

  Future<void> deleteNote(String id) async {
    await _client.from('notes').delete().eq('id', id);
  }

  // =====================
  // PENILAIAN ESSAY
  // =====================

  Future<List<Map<String, dynamic>>> getKuisWithEssayAnswers(
    String kuisId,
  ) async {
    final data = await _client
        .from('hasil_kuis')
        .select('''
          *,
          mahasiswa:profiles(full_name, email),
          detail:detail_jawaban_mahasiswa(
            *,
            soal(*)
          )
        ''')
        .eq('kuis_id', kuisId)
        .order('created_at', ascending: false);

    final List<Map<String, dynamic>> results = [];
    for (final submission in data) {
      final details = (submission['detail'] as List?) ?? [];
      final essayDetails = details.where((d) {
        final soal = d['soal'];
        return soal != null &&
            (soal['tipe'] == 'esai' || soal['tipe'] == 'essay');
      }).toList();

      if (essayDetails.isNotEmpty) {
        final subMap = Map<String, dynamic>.from(submission);
        subMap['essay_answers'] = essayDetails;
        results.add(subMap);
      }
    }
    return results;
  }

  Future<void> updateEssayGrade({
    required String detailId,
    required int poin,
    required String hasilKuisId,
  }) async {
    await _client
        .from('detail_jawaban_mahasiswa')
        .update({'poin_diperoleh': poin, 'is_correct': true})
        .eq('id', detailId);

    await recalculateHasilKuisScore(hasilKuisId);
  }

  Future<void> recalculateHasilKuisScore(String hasilId) async {
    final details = await _client
        .from('detail_jawaban_mahasiswa')
        .select('poin_diperoleh')
        .eq('hasil_kuis_id', hasilId);

    int total = 0;
    for (final d in details) {
      total += (d['poin_diperoleh'] as num? ?? 0).toInt();
    }

    await _client
        .from('hasil_kuis')
        .update({'total_nilai': total})
        .eq('id', hasilId);
  }

  // =====================
  // NOTIFIKASI
  // =====================

  /// Mengambil notifikasi user (Pull Model).
  /// Mengambil data materi, tugas, dan kuis baru (7 hari terakhir) dari kelas yang diikuti.
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final user = currentUser;
    if (user == null) return [];

    // 1. Get enrolled classes
    final enrolled = await _client
        .from('kelas_mahasiswa')
        .select('kelas_id')
        .eq('mahasiswa_id', user.id);

    if (enrolled.isEmpty) return [];
    final classIds = (enrolled as List).map((e) => e['kelas_id']).toList();

    // 7 days lookback
    final since = DateTime.now()
        .subtract(const Duration(days: 7))
        .toIso8601String();

    // 2. Fetch Materi
    final materi = await _client
        .from('materi')
        .select('id, judul, created_at, kelas(nama), tipe, file_url, link_url')
        .filter('kelas_id', 'in', classIds)
        .gt('created_at', since);

    // 3. Fetch Tugas
    final tugas = await _client
        .from('tugas')
        .select(
          'id, judul, created_at, kelas(nama), deadline, tipe, file_url, link_url, deskripsi',
        )
        .filter('kelas_id', 'in', classIds)
        .gt('created_at', since);

    // 4. Fetch Kuis
    final kuis = await _client
        .from('kuis')
        .select('id, judul, created_at, kelas(nama), deadline, kode')
        .filter('kelas_id', 'in', classIds)
        .gt('created_at', since);

    // 5. Combine
    final List<Map<String, dynamic>> notifs = [];

    for (var m in materi) {
      notifs.add({
        'id': 'm-${m['id']}',
        'title': 'Materi Baru: ${m['judul']}',
        'body': 'Materi baru telah ditambahkan di kelas ${m['kelas']['nama']}',
        'created_at': m['created_at'],
        'type': 'materi', // Custom type
        'is_read': false,
        'data': m, // Store raw data for navigation
      });
    }

    for (var t in tugas) {
      notifs.add({
        'id': 't-${t['id']}',
        'title': 'Tugas Baru: ${t['judul']}',
        'body': 'Tugas baru telah ditambahkan di kelas ${t['kelas']['nama']}',
        'created_at': t['created_at'],
        'type': 'tugas',
        'is_read': false,
        'data': t,
      });
    }

    for (var k in kuis) {
      notifs.add({
        'id': 'k-${k['id']}',
        'title': 'Kuis Baru: ${k['judul']}',
        'body': 'Kuis baru telah ditambahkan di kelas ${k['kelas']['nama']}',
        'created_at': k['created_at'],
        'type': 'kuis',
        'is_read': false,
        'data': k,
      });
    }

    // Sort descending (newest first)
    notifs.sort((a, b) {
      final da = DateTime.parse(a['created_at']);
      final db = DateTime.parse(b['created_at']);
      return db.compareTo(da);
    });

    return notifs;
  }

  Future<void> markNotificationAsRead(String id) async {
    // TODO: Implementasi real ke database
    // await _client.from('notifications').update({'is_read': true}).eq('id', id);
  }
}
