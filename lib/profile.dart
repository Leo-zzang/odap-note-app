import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 사용자 프로필: 학생(학년) 또는 자격증 준비(시험 이름).
/// AI가 과목·단원을 이 기준에 맞춰 분류해요.
class Profile {
  const Profile.student(this.grade)
      : kind = 'student',
        examName = null;
  const Profile.exam(this.examName)
      : kind = 'exam',
        grade = null;

  final String kind; // 'student' | 'exam'
  final String? grade; // 예: 중2
  final String? examName; // 예: 정보처리기사

  String get label => kind == 'student' ? '$grade 학생' : '$examName 준비';

  Map<String, dynamic> toJson() => kind == 'student'
      ? {'kind': 'student', 'grade': grade}
      : {'kind': 'exam', 'examName': examName};

  static Future<Profile?> load() async {
    final p = await SharedPreferences.getInstance();
    final kind = p.getString('profile.kind');
    if (kind == 'student') return Profile.student(p.getString('profile.grade')!);
    if (kind == 'exam') return Profile.exam(p.getString('profile.examName')!);
    return null;
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('profile.kind', kind);
    if (grade != null) await p.setString('profile.grade', grade!);
    if (examName != null) await p.setString('profile.examName', examName!);
  }
}

const grades = [
  '초3', '초4', '초5', '초6',
  '중1', '중2', '중3',
  '고1', '고2', '고3',
];

/// 처음 실행할 때(또는 설정에서) 학년이나 자격증을 고르는 화면.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.initial});
  final Profile? initial;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _kind = widget.initial?.kind ?? 'student';
  late String _grade = widget.initial?.grade ?? '중1';
  late final _exam = TextEditingController(text: widget.initial?.examName);

  @override
  void dispose() {
    _exam.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    final Profile profile;
    if (_kind == 'student') {
      profile = Profile.student(_grade);
    } else {
      final name = _exam.text.trim();
      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('준비하는 시험 이름을 적어 주세요.')),
        );
        return;
      }
      profile = Profile.exam(name);
    }
    await profile.save();
    if (mounted) Navigator.pop(context, profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('누가 쓰나요?')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('찍은 문제를 이 기준에 맞춰 과목과 단원별로 정리해요.'),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'student', label: Text('학생')),
              ButtonSegment(value: 'exam', label: Text('자격증·일반')),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 24),
          if (_kind == 'student')
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in grades)
                  ChoiceChip(
                    label: Text(g),
                    selected: _grade == g,
                    onSelected: (_) => setState(() => _grade = g),
                  ),
              ],
            )
          else
            TextField(
              controller: _exam,
              decoration: const InputDecoration(
                labelText: '준비하는 시험',
                hintText: '예: 정보처리기사, 공인중개사, 토익',
                border: OutlineInputBorder(),
              ),
            ),
          const SizedBox(height: 32),
          FilledButton(onPressed: _done, child: const Text('시작하기')),
        ],
      ),
    );
  }
}
