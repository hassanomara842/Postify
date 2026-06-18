import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/ai_creator_bloc.dart';
import '../widgets/sidebar.dart'; // Reusing our sidebar

class AICreatorPage extends StatefulWidget {
  const AICreatorPage({Key? key}) : super(key: key);

  @override
  State<AICreatorPage> createState() => _AICreatorPageState();
}

class _AICreatorPageState extends State<AICreatorPage> {
  final TextEditingController _topicController = TextEditingController();
  String _selectedTone = 'Professional';
  String _selectedDialect = 'Modern Standard Arabic';
  String _selectedPlatform = 'Facebook';

  final List<String> _tones = ['Professional', 'Casual', 'Promotional', 'Funny'];
  final List<String> _dialects = ['Modern Standard Arabic', 'Egyptian', 'Saudi', 'Levantine', 'Emirati'];
  final List<String> _platforms = ['Facebook', 'Instagram', 'LinkedIn', 'X (Twitter)'];

  void _generatePost() {
    if (_topicController.text.trim().isEmpty) return;
    context.read<AICreatorBloc>().add(GeneratePost(
      topic: _topicController.text,
      tone: _selectedTone,
      dialect: _selectedDialect,
      platform: _selectedPlatform,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          // Left Sidebar
          if (isDesktop) const Sidebar(),
          
          // Main Content
          Expanded(
            child: Row(
              children: [
                // Input Section (Left half of main content)
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(32.0),
                    color: const Color(0xFFF9FAFB),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AI Content Creator', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF111827))),
                        const SizedBox(height: 8),
                        const Text('Generate highly engaging content in seconds.', style: TextStyle(fontSize: 16, color: Color(0xFF6B7280))),
                        const SizedBox(height: 32),
                        const Text('What do you want to post about?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _topicController,
                          maxLines: 5,
                          decoration: InputDecoration(
                            hintText: 'e.g. Announcing our new summer collection with a 20% discount...',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(child: _buildDropdown('Platform', _platforms, _selectedPlatform, (v) => setState(() => _selectedPlatform = v!))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildDropdown('Tone', _tones, _selectedTone, (v) => setState(() => _selectedTone = v!))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildDropdown('Dialect', _dialects, _selectedDialect, (v) => setState(() => _selectedDialect = v!))),
                          ],
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _generatePost,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Generate AI Post', style: TextStyle(fontSize: 16)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo.shade600,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Result Section (Right half of main content)
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(48.0),
                    child: BlocBuilder<AICreatorBloc, AICreatorState>(
                      builder: (context, state) {
                        if (state is AICreatorInitial) {
                          return const Center(child: Text('Your generated AI posts will appear here. \nSelect your preferences and hit Generate!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16, height: 1.5)));
                        } else if (state is AICreatorLoading) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (state is AICreatorSuccess) {
                          return _buildResultCard(state.content, state.hashtags);
                        } else if (state is AICreatorError) {
                          return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: value,
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(String content, List<String> hashtags) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.auto_awesome, color: Colors.white, size: 16)),
                const SizedBox(width: 12),
                const Text('AI Generated Draft', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.copy, color: Colors.grey), onPressed: () {}),
              ],
            ),
            const Divider(height: 48),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(content, style: const TextStyle(fontSize: 18, height: 1.6), textDirection: TextDirection.rtl),
                    const SizedBox(height: 32),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hashtags.map((h) => Chip(label: Text(h, style: TextStyle(color: Colors.indigo.shade700)), backgroundColor: Colors.indigo.shade50, side: BorderSide.none)).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Schedule this Post', style: TextStyle(fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
