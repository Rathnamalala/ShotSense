import 'package:flutter/material.dart';

/// Comprehensive Technique Guide Screen
/// Matches the website's detailed technique guide with shots, biomechanics, and training
class TechniqueGuideScreen extends StatefulWidget {
  const TechniqueGuideScreen({super.key});

  @override
  State<TechniqueGuideScreen> createState() => _TechniqueGuideScreenState();
}

class _TechniqueGuideScreenState extends State<TechniqueGuideScreen>
    with SingleTickerProviderStateMixin {
  String _selectedShot = 'Pull Shot';
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  TabController get tabController {
    _tabController ??= TabController(length: 5, vsync: this);
    return _tabController!;
  }

  @override
  Widget build(BuildContext context) {
    final currentShot = shotTechniques[_selectedShot]!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Technique Guide'),
        elevation: 1,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Quick info cards
                  _buildQuickInfoCards(),

                  // Shot selection
                  _buildShotSelection(),

                  // Current shot header
                  _buildShotHeader(currentShot),

                  // Tab navigation
                  _buildTabNavigation(),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: tabController,
          children: [
            _buildKeyPhasesTab(currentShot),
            _buildBodyPositionTab(currentShot),
            _buildBiomechanicsTab(currentShot),
            _buildPracticeTab(currentShot),
            _buildMentalTab(currentShot),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfoCards() {
    return Container(
      color: Colors.grey[50],
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoCard(
              '🎯',
              'Learn',
              'Perfect form',
              const Color(0xFF2196F3),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCard(
              '📐',
              'Angles',
              'Biomechanics',
              const Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCard(
              '🏆',
              'Practice',
              'Get better',
              const Color(0xFF9C27B0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String emoji, String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShotSelection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text(
            'Choose Your Shot',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a cricket shot to learn technique',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: shotTechniques.keys.map((shot) {
              final isSelected = _selectedShot == shot;
              return GestureDetector(
                onTap: () => setState(() => _selectedShot = shot),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                          )
                        : null,
                    color: isSelected ? null : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF1565C0) : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        shot,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getShotSubtitle(shot),
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getShotSubtitle(String shot) {
    switch (shot) {
      case 'Pull Shot':
        return 'Aggressive power shot';
      case 'Drive':
        return 'Classical technique';
      case 'Leg Glance':
        return 'Wrist work finesse';
      case 'Sweep Shot':
        return 'Spin bowling counter';
      default:
        return '';
    }
  }

  Widget _buildShotHeader(ShotTechnique shot) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            shot.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            shot.description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            shot.detailedDescription,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildHeaderStat('Difficulty', shot.difficulty),
              const SizedBox(width: 20),
              _buildHeaderStat('Power', shot.power),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                Text(
                  'Learn Step by Step',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Follow the tabs to master this technique',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          TabBar(
            controller: tabController,
            isScrollable: true,
            indicatorColor: const Color(0xFF1565C0),
            labelColor: const Color(0xFF1565C0),
            unselectedLabelColor: Colors.black54,
            labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: '📋 Phases'),
              Tab(text: '🏃 Body'),
              Tab(text: '📐 Angles'),
              Tab(text: '🎯 Train'),
              Tab(text: '🧠 Mental'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeyPhasesTab(ShotTechnique shot) {
    final phases = [
      ('Preparation', shot.keyPhases.preparation, const Color(0xFFFF9800)),
      ('Execution', shot.keyPhases.execution, const Color(0xFFF44336)),
      ('Follow Through', shot.keyPhases.followThrough, const Color(0xFF4CAF50)),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: phases.length,
      itemBuilder: (context, phaseIndex) {
        final (phaseName, points, color) = phases[phaseIndex];
        return Column(
          children: [
            // Phase header
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    phaseIndex == 0 ? '🔧' : phaseIndex == 1 ? '⚡' : '🎯',
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phase ${phaseIndex + 1}: $phaseName',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          phaseIndex == 0
                              ? 'Get ready and position yourself'
                              : phaseIndex == 1
                                  ? 'Execute with power and precision'
                                  : 'Complete and maintain balance',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${phaseIndex + 1}/3',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Points
            ...points.asMap().entries.map((entry) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(color: color, width: 4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[800],
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (phaseIndex < 2)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Container(
                      width: 2,
                      height: 30,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.grey[300]!, Colors.grey[400]!],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '↓ Next Phase',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBodyPositionTab(ShotTechnique shot) {
    final positions = [
      ('Stance', shot.bodyPosition.stance, '🦵'),
      ('Footwork', shot.bodyPosition.footwork, '👣'),
      ('Shoulders', shot.bodyPosition.shoulders, '💪'),
      ('Head', shot.bodyPosition.head, '🎯'),
      ('Arms', shot.bodyPosition.arms, '🦾'),
      ('Weight', shot.bodyPosition.weight, '⚖️'),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 1.2,
        mainAxisSpacing: 16,
      ),
      itemCount: positions.length,
      itemBuilder: (context, index) {
        final (part, info, icon) = positions[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Priority badge
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(icon, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Text(
                          part,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border(
                          left: BorderSide(
                            color: const Color(0xFF4CAF50),
                            width: 4,
                          ),
                        ),
                      ),
                      child: Text(
                        info.description,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Technical Details:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                info.details,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBiomechanicsTab(ShotTechnique shot) {
    final joints = [
      ('Knees', shot.jointAngles.knees),
      ('Elbows', shot.jointAngles.elbows),
      ('Wrists', shot.jointAngles.wrists),
      ('Hips', shot.jointAngles.hips),
      ('Ankles', shot.jointAngles.ankles),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Joint angles
        const Text(
          '📐 Optimal Joint Angles',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...joints.map((joint) {
          final (name, info) = joint;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF9C27B0).withOpacity(0.1),
                  const Color(0xFF9C27B0).withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF9C27B0).withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7B1FA2),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF9C27B0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    info.angle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  info.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF9C27B0).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    info.importance,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6A1B9A),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
        // Biomechanics
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFFF9800).withOpacity(0.1),
                const Color(0xFFFF9800).withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFF9800).withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Energy Transfer & Muscles',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE65100),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                shot.biomechanics.energyTransfer,
                style: TextStyle(fontSize: 13, color: Colors.grey[800]),
              ),
              const SizedBox(height: 12),
              const Text(
                'Key Muscle Groups:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE65100),
                ),
              ),
              const SizedBox(height: 8),
              ...shot.biomechanics.muscleActivation.map((muscle) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    muscle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFE65100),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              const Text(
                'Timing:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE65100),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                shot.biomechanics.timing,
                style: TextStyle(fontSize: 12, color: Colors.grey[800]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPracticeTab(ShotTechnique shot) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Common mistakes
        const Text(
          '⚠️ Common Mistakes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...shot.commonMistakes.asMap().entries.map((entry) {
          final mistake = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF44336).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF44336).withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF44336),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        '❌ Mistake',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC62828),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  mistake.mistake,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFC62828),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Consequence: ${mistake.consequence}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '✅ Correction: ${mistake.correction}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
        // Practice progression
        const Text(
          '📈 Progressive Training',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        _buildProgressionLevel(
          '🌱 Beginner',
          shot.practiceProgression.beginner,
          const Color(0xFF4CAF50),
        ),
        const SizedBox(height: 16),
        _buildProgressionLevel(
          '🚀 Intermediate',
          shot.practiceProgression.intermediate,
          const Color(0xFFFFC107),
        ),
        const SizedBox(height: 16),
        _buildProgressionLevel(
          '🏆 Advanced',
          shot.practiceProgression.advanced,
          const Color(0xFFF44336),
        ),
      ],
    );
  }

  Widget _buildProgressionLevel(String title, List<String> exercises, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          ...exercises.map((exercise) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                exercise,
                style: TextStyle(
                  fontSize: 12,
                  color: color.withOpacity(0.9),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMentalTab(ShotTechnique shot) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Mental aspects
        const Text(
          '🧠 Mental Approach',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...shot.mentalAspects.map((aspect) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF2196F3).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2196F3).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Text('💭', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    aspect,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
        // Match situations
        const Text(
          '🏏 Match Situations',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...shot.matchSituations.map((situation) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Text('🎯', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    situation,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
        // Footer
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0).withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.2)),
          ),
          child: const Column(
            children: [
              Text(
                '🏆 Master the Technique',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Perfect cricket technique requires dedicated practice and attention to detail. '
                'Focus on one aspect at a time, master the fundamentals before advancing, '
                'and always prioritize proper form over power.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Data Models
class ShotTechnique {
  final String name;
  final String difficulty;
  final String power;
  final String direction;
  final String description;
  final String detailedDescription;
  final KeyPhases keyPhases;
  final BodyPosition bodyPosition;
  final JointAngles jointAngles;
  final Biomechanics biomechanics;
  final List<CommonMistake> commonMistakes;
  final PracticeProgression practiceProgression;
  final List<String> mentalAspects;
  final List<String> matchSituations;

  const ShotTechnique({
    required this.name,
    required this.difficulty,
    required this.power,
    required this.direction,
    required this.description,
    required this.detailedDescription,
    required this.keyPhases,
    required this.bodyPosition,
    required this.jointAngles,
    required this.biomechanics,
    required this.commonMistakes,
    required this.practiceProgression,
    required this.mentalAspects,
    required this.matchSituations,
  });
}

class KeyPhases {
  final List<String> preparation;
  final List<String> execution;
  final List<String> followThrough;

  const KeyPhases({
    required this.preparation,
    required this.execution,
    required this.followThrough,
  });
}

class BodyPosition {
  final PositionDetail stance;
  final PositionDetail footwork;
  final PositionDetail shoulders;
  final PositionDetail head;
  final PositionDetail arms;
  final PositionDetail weight;

  const BodyPosition({
    required this.stance,
    required this.footwork,
    required this.shoulders,
    required this.head,
    required this.arms,
    required this.weight,
  });
}

class PositionDetail {
  final String description;
  final String details;

  const PositionDetail({required this.description, required this.details});
}

class JointAngles {
  final JointAngle knees;
  final JointAngle elbows;
  final JointAngle wrists;
  final JointAngle hips;
  final JointAngle ankles;

  const JointAngles({
    required this.knees,
    required this.elbows,
    required this.wrists,
    required this.hips,
    required this.ankles,
  });
}

class JointAngle {
  final String angle;
  final String description;
  final String importance;

  const JointAngle({
    required this.angle,
    required this.description,
    required this.importance,
  });
}

class Biomechanics {
  final String energyTransfer;
  final List<String> muscleActivation;
  final String timing;

  const Biomechanics({
    required this.energyTransfer,
    required this.muscleActivation,
    required this.timing,
  });
}

class CommonMistake {
  final String mistake;
  final String consequence;
  final String correction;

  const CommonMistake({
    required this.mistake,
    required this.consequence,
    required this.correction,
  });
}

class PracticeProgression {
  final List<String> beginner;
  final List<String> intermediate;
  final List<String> advanced;

  const PracticeProgression({
    required this.beginner,
    required this.intermediate,
    required this.advanced,
  });
}

// Shot Techniques Data
final Map<String, ShotTechnique> shotTechniques = {
  'Pull Shot': const ShotTechnique(
    name: 'Pull Shot',
    difficulty: 'Hard',
    power: 'Aggressive',
    direction: 'Square/Mid-wicket',
    description:
        'A cross-batted attacking shot played to short-pitched deliveries around chest to shoulder height.',
    detailedDescription:
        'The pull shot is one of cricket\'s most aggressive and visually spectacular shots. It requires excellent hand-eye coordination, perfect timing, and precise body positioning.',
    keyPhases: KeyPhases(
      preparation: [
        'Early recognition of short-pitched delivery (within first 0.3 seconds)',
        'Immediate weight shift to back foot while maintaining balance',
        'Positioning body to be side-on to the delivery',
        'Eyes tracking the ball from bowler\'s hand to contact point',
        'Mental commitment to playing the shot aggressively',
      ],
      execution: [
        'Explosive transfer of weight from back foot through the shot',
        'Hip and shoulder rotation generating maximum power',
        'Bat speed acceleration through horizontal plane',
        'Perfect timing to meet ball at optimal contact point',
        'Strong top-hand control to direct ball placement',
      ],
      followThrough: [
        'Complete rotation of hips and shoulders',
        'High finish with bat continuing in arc',
        'Balanced recovery position',
        'Eyes following ball trajectory',
        'Ready to run or play next delivery',
      ],
    ),
    bodyPosition: BodyPosition(
      stance: PositionDetail(
        description: 'Balanced athletic position with slight opening toward leg side',
        details:
            'Feet shoulder-width apart, weight evenly distributed initially. Right foot positioned parallel to crease, left foot angled at 30-45° toward leg side.',
      ),
      footwork: PositionDetail(
        description: 'Quick decisive movement back and across toward off-stump',
        details:
            'Back foot moves 12-18 inches back and 6-8 inches across toward off-stump. Creates perfect platform for weight transfer.',
      ),
      shoulders: PositionDetail(
        description: 'Open chest position rotating powerfully through the shot',
        details:
            'Shoulders start square to bowler, then rotate 60-90° through the shot. Left shoulder dips slightly while right shoulder drives through.',
      ),
      head: PositionDetail(
        description: 'Perfectly still head with eyes tracking ball continuously',
        details:
            'Head remains level throughout the shot, acting as the central balance point. Eyes track ball from bowler\'s hand to bat contact.',
      ),
      arms: PositionDetail(
        description: 'Strong coordinated arm action with top-hand dominance',
        details:
            'Arms work in perfect synchronization. Top hand controls direction and power, while bottom hand provides support.',
      ),
      weight: PositionDetail(
        description: 'Dynamic transfer from balanced to back-foot dominated',
        details:
            'Initial 50:50 weight distribution shifts to 70:30 favoring back foot during preparation, then explosively transfers through the shot.',
      ),
    ),
    jointAngles: JointAngles(
      knees: JointAngle(
        angle: '25-45° flexion',
        description: 'Back knee more bent to lower center of gravity',
        importance:
            'Proper knee flexion provides foundation for balance and power transfer. Too straight reduces stability.',
      ),
      elbows: JointAngle(
        angle: '90-130° preparation, 140-160° contact',
        description: 'Elbows start bent for quick bat lift, extend through contact',
        importance: 'Elbow position affects bat speed and control directly.',
      ),
      wrists: JointAngle(
        angle: '15-25° extension, then 45-60° flexion',
        description: 'Wrists cock back during preparation, snap through at contact',
        importance: 'Wrist action is crucial for controlling ball flight and keeping it down.',
      ),
      hips: JointAngle(
        angle: '45-75° rotation',
        description: 'Hips provide the driving force, rotating explosively',
        importance: 'Hip rotation generates majority of power in the pull shot.',
      ),
      ankles: JointAngle(
        angle: '10-20° dorsiflexion on back foot',
        description: 'Back ankle flexed to maintain balance',
        importance: 'Ankle position affects overall stability and weight transfer.',
      ),
    ),
    biomechanics: Biomechanics(
      energyTransfer:
          'Kinetic energy flows from ground through legs, hips, torso, shoulders, arms to bat. Sequential activation creates whip-like effect.',
      muscleActivation: [
        'Quadriceps and glutes for weight transfer',
        'Core muscles for rotational power',
        'Latissimus dorsi and pectorals for arm acceleration',
        'Forearm flexors for wrist control',
        'Rhomboids for follow-through',
      ],
      timing:
          'Contact when ball is level with chest/shoulder height, approximately 18-24 inches in front of front pad. Timing window is 0.05 seconds.',
    ),
    commonMistakes: [
      CommonMistake(
        mistake: 'Playing too early before ball reaches optimal height',
        consequence: 'Results in top edge, catch to wicket-keeper or slips',
        correction: 'Practice patience, wait for ball to reach shoulder/chest height',
      ),
      CommonMistake(
        mistake: 'Inadequate weight transfer to back foot',
        consequence: 'Loss of power, poor balance, inability to control shot',
        correction: 'Focus on decisive backward movement, practice weight transfer drills',
      ),
      CommonMistake(
        mistake: 'Head movement during shot execution',
        consequence: 'Poor timing, mishit shots, loss of balance',
        correction: 'Keep head perfectly still, use mirror work for muscle memory',
      ),
    ],
    practiceProgression: PracticeProgression(
      beginner: [
        'Practice correct stance and grip with stationary ball',
        'Shadow practice the complete pull shot movement slowly',
        'Use tennis ball drop feeds from partner at correct height',
        'Focus on balance and basic body positioning',
      ],
      intermediate: [
        'Use short-pitched bowling machine at medium pace',
        'Practice against live bowling with specific field settings',
        'Work on placement to different areas (square leg, mid-wicket)',
        'Develop ability to pull balls of varying heights and paces',
      ],
      advanced: [
        'Practice against express pace bowling (85+ mph)',
        'Master variations (rolled wrists, controlled pull, upper cut)',
        'Develop ability to pull yorkers and slower short balls',
        'Practice under pressure in match simulation',
      ],
    ),
    mentalAspects: [
      'Commitment and confidence to play aggressive shot',
      'Quick decision-making based on ball length and line',
      'Mental preparation for short-pitched bowling',
      'Managing fear factor associated with short bowling',
    ],
    matchSituations: [
      'Countering short-pitched bowling strategy',
      'Scoring quickly in powerplay overs',
      'Putting pressure back on fast bowlers',
      'Rotating strike when field is set defensively',
    ],
  ),
  'Drive': const ShotTechnique(
    name: 'Drive',
    difficulty: 'Medium',
    power: 'Moderate to Strong',
    direction: 'Straight/Off-side',
    description: 'A classical front-foot shot played to full-length deliveries with elegant timing.',
    detailedDescription:
        'The drive is the most classical and aesthetically pleasing shot in cricket. It epitomizes perfect batting technique with emphasis on timing, balance, and elegance over raw power.',
    keyPhases: KeyPhases(
      preparation: [
        'Early assessment of ball length',
        'Forward movement to pitch of ball',
        'Balanced setup with weight ready to transfer',
      ],
      execution: [
        'Perfect timing at contact point',
        'Full bat swing through the ball',
        'Complete weight transfer from back to front foot',
      ],
      followThrough: [
        'Complete follow-through with high finish',
        'Balanced finish position',
        'Watch ball placement and field positions',
      ],
    ),
    bodyPosition: BodyPosition(
      stance: PositionDetail(
        description: 'Balanced side-on position',
        details: 'Feet positioned for forward movement, weight ready to transfer.',
      ),
      footwork: PositionDetail(
        description: 'Forward stride to pitch',
        details: 'Large stride forward to meet ball at optimal contact point.',
      ),
      shoulders: PositionDetail(
        description: 'Square rotation',
        details: 'Shoulders work in sync with bat swing for maximum power transfer.',
      ),
      head: PositionDetail(
        description: 'Still over ball',
        details: 'Head position crucial for timing and balance throughout shot.',
      ),
      arms: PositionDetail(
        description: 'Full extension',
        details: 'Arms extend fully through ball for maximum bat speed.',
      ),
      weight: PositionDetail(
        description: 'Forward transfer',
        details: 'Weight moves from back to front foot through execution.',
      ),
    ),
    jointAngles: JointAngles(
      knees: JointAngle(
        angle: '10-30° front knee bend',
        description: 'Front knee bent to absorb forward momentum',
        importance: 'Provides stable base for shot execution',
      ),
      elbows: JointAngle(
        angle: '120-160° at contact',
        description: 'Full extension through contact',
        importance: 'Maximizes bat speed and reach',
      ),
      wrists: JointAngle(
        angle: 'Firm through contact',
        description: 'Wrists provide final acceleration',
        importance: 'Controls ball direction and power',
      ),
      hips: JointAngle(
        angle: '30-45° rotation',
        description: 'Hip rotation drives power',
        importance: 'Generates core power for shot',
      ),
      ankles: JointAngle(
        angle: 'Flexible positioning',
        description: 'Ankles adjust for balance',
        importance: 'Maintains stability during weight transfer',
      ),
    ),
    biomechanics: Biomechanics(
      energyTransfer: 'Power flows from ground up through kinetic chain',
      muscleActivation: [
        'Leg muscles for stability',
        'Core for rotation',
        'Arms for bat speed',
      ],
      timing: 'Contact when ball is at fullest point of trajectory',
    ),
    commonMistakes: [
      CommonMistake(
        mistake: 'Not reaching pitch of ball',
        consequence: 'Poor contact, edges to slip fielders',
        correction: 'Practice forward movement drills and stride length',
      ),
      CommonMistake(
        mistake: 'Head movement during shot',
        consequence: 'Timing issues and mishits',
        correction: 'Keep head still throughout shot execution',
      ),
    ],
    practiceProgression: PracticeProgression(
      beginner: [
        'Shadow practice without ball',
        'Stationary ball work for technique',
        'Basic footwork drills',
      ],
      intermediate: [
        'Moving ball practice with bowler',
        'Placement work to different field areas',
        'Match situation practice',
      ],
      advanced: [
        'Variation practice (yorker, slower ball)',
        'Pressure situations and match simulations',
        'Field manipulation techniques',
      ],
    ),
    mentalAspects: [
      'Patience for right ball to drive',
      'Timing over power mentality',
      'Good shot selection based on length',
    ],
    matchSituations: [
      'Building innings steadily',
      'Rotating strike with low-risk shots',
      'Pressure release against defensive fields',
    ],
  ),
  'Leg Glance': const ShotTechnique(
    name: 'Leg Glance',
    difficulty: 'Medium',
    power: 'Moderate',
    direction: 'Leg-side/Fine leg',
    description: 'A delicate deflection shot using wrists to guide ball leg-side.',
    detailedDescription:
        'The leg glance is a subtle art requiring exceptional wrist work and timing. It allows batsmen to score runs with minimal risk.',
    keyPhases: KeyPhases(
      preparation: [
        'Wait for ball on leg stump',
        'Balanced position with soft hands',
        'Eyes focused on ball trajectory',
      ],
      execution: [
        'Wrist guidance at contact',
        'Perfect timing using ball\'s pace',
        'Controlled deflection toward leg side',
      ],
      followThrough: [
        'Soft finish with wrists',
        'Balanced recovery',
        'Ready for next delivery',
      ],
    ),
    bodyPosition: BodyPosition(
      stance: PositionDetail(
        description: 'Slightly closed stance',
        details: 'Body angled to facilitate leg-side shot.',
      ),
      footwork: PositionDetail(
        description: 'Minimal movement',
        details: 'Small adjustments for perfect positioning.',
      ),
      shoulders: PositionDetail(
        description: 'Slight opening',
        details: 'Allows natural swing toward leg side.',
      ),
      head: PositionDetail(
        description: 'Still and focused',
        details: 'Perfect head position for timing.',
      ),
      arms: PositionDetail(
        description: 'Soft and flexible',
        details: 'Arms allow wrist work to dominate.',
      ),
      weight: PositionDetail(
        description: 'Balanced distribution',
        details: 'Even weight for controlled shot.',
      ),
    ),
    jointAngles: JointAngles(
      knees: JointAngle(
        angle: '15-25° balanced bend',
        description: 'Slight bend for stability',
        importance: 'Provides stable platform',
      ),
      elbows: JointAngle(
        angle: '120-140° relaxed',
        description: 'Relaxed elbow position',
        importance: 'Allows wrist freedom',
      ),
      wrists: JointAngle(
        angle: 'Active 30-45° flexion',
        description: 'Wrists do most of the work',
        importance: 'Primary power and direction source',
      ),
      hips: JointAngle(
        angle: 'Minimal rotation',
        description: 'Hips stay relatively square',
        importance: 'Maintains balance and control',
      ),
      ankles: JointAngle(
        angle: 'Stable positioning',
        description: 'Ankles provide base',
        importance: 'Foundation for balanced shot',
      ),
    ),
    biomechanics: Biomechanics(
      energyTransfer: 'Minimal power generation, using ball pace',
      muscleActivation: [
        'Forearm muscles for wrist work',
        'Wrist flexors for control',
        'Core stability muscles',
      ],
      timing: 'Contact when ball is adjacent to body',
    ),
    commonMistakes: [
      CommonMistake(
        mistake: 'Playing too hard',
        consequence: 'Loss of control and direction',
        correction: 'Focus on soft hands and gentle deflection',
      ),
      CommonMistake(
        mistake: 'Poor wrist work',
        consequence: 'Incorrect direction, LBW risk',
        correction: 'Practice wrist exercises and control drills',
      ),
    ],
    practiceProgression: PracticeProgression(
      beginner: [
        'Wrist work drills with stationary ball',
        'Soft tosses from partner',
        'Wall practice for control',
      ],
      intermediate: [
        'Moving ball work at different angles',
        'Practice against different bowling paces',
        'Situation-specific training',
      ],
      advanced: [
        'Match pressure situations',
        'Field placement manipulation',
        'Pace variation mastery',
      ],
    ),
    mentalAspects: [
      'Patience to wait for right ball',
      'Soft touch mentality',
      'Constant ball watching',
    ],
    matchSituations: [
      'Rotating strike safely',
      'Risk-free scoring option',
      'Building partnerships',
    ],
  ),
  'Sweep Shot': const ShotTechnique(
    name: 'Sweep Shot',
    difficulty: 'Hard',
    power: 'Moderate',
    direction: 'Square leg/Fine leg',
    description: 'A cross-batted shot played on one knee to spinning deliveries.',
    detailedDescription:
        'The sweep shot is a specialist technique primarily used against spin bowling to score runs and disrupt the bowler\'s length.',
    keyPhases: KeyPhases(
      preparation: [
        'Read the spin and length early',
        'Get to pitch of the ball',
        'Drop to one knee smoothly',
      ],
      execution: [
        'Horizontal bat swing through ball',
        'Keep ball down along ground',
        'Use ball pace effectively',
      ],
      followThrough: [
        'Complete horizontal swing',
        'Balanced recovery to feet',
        'Quick to standing position',
      ],
    ),
    bodyPosition: BodyPosition(
      stance: PositionDetail(
        description: 'Dynamic transition',
        details: 'From balanced stance to kneeling position.',
      ),
      footwork: PositionDetail(
        description: 'Forward then kneel',
        details: 'Big stride forward, back knee drops to ground.',
      ),
      shoulders: PositionDetail(
        description: 'Open to square leg',
        details: 'Shoulders rotate toward target area.',
      ),
      head: PositionDetail(
        description: 'Down over ball',
        details: 'Head position crucial for keeping shot down.',
      ),
      arms: PositionDetail(
        description: 'Extended horizontal',
        details: 'Arms create horizontal arc through ball.',
      ),
      weight: PositionDetail(
        description: 'Forward on knee',
        details: 'Weight committed forward throughout shot.',
      ),
    ),
    jointAngles: JointAngles(
      knees: JointAngle(
        angle: '90° back knee down',
        description: 'Back knee touches ground',
        importance: 'Provides stable base for horizontal swing',
      ),
      elbows: JointAngle(
        angle: '110-130° extended',
        description: 'Arms extend through shot',
        importance: 'Creates wide arc for timing',
      ),
      wrists: JointAngle(
        angle: 'Firm through contact',
        description: 'Wrists control direction',
        importance: 'Keeps ball along ground',
      ),
      hips: JointAngle(
        angle: '45-60° open',
        description: 'Hips rotate toward leg side',
        importance: 'Facilitates horizontal bat swing',
      ),
      ankles: JointAngle(
        angle: 'Front foot firm',
        description: 'Front ankle provides foundation',
        importance: 'Stability during dynamic movement',
      ),
    ),
    biomechanics: Biomechanics(
      energyTransfer: 'Rotational power from core and shoulders',
      muscleActivation: [
        'Core rotators for power',
        'Shoulder girdle for swing',
        'Leg stabilizers for balance',
      ],
      timing: 'Contact when ball bounces at optimal height',
    ),
    commonMistakes: [
      CommonMistake(
        mistake: 'Not getting to pitch of ball',
        consequence: 'Top edge, catches to fielders',
        correction: 'Improve footwork to reach pitch',
      ),
      CommonMistake(
        mistake: 'Head falling away from ball',
        consequence: 'Ball goes up in the air',
        correction: 'Keep head over ball throughout',
      ),
    ],
    practiceProgression: PracticeProgression(
      beginner: [
        'Stationary ball sweep practice',
        'Balance work on one knee',
        'Basic positioning drills',
      ],
      intermediate: [
        'Spin bowling machine practice',
        'Placement work to different areas',
        'Different ball lengths and speeds',
      ],
      advanced: [
        'Match simulation situations',
        'Field manipulation skills',
        'Reverse sweep variations',
      ],
    ),
    mentalAspects: [
      'Shot selection against spin',
      'Commitment to the shot',
      'Reading spin direction',
    ],
    matchSituations: [
      'Scoring against spin bowlers',
      'Changing match momentum',
      'Field manipulation strategy',
    ],
  ),
};
