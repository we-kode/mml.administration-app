import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/types/ai/ai_section.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/views/ai/genres.dart';
import 'package:mml_admin/views/ai/jobs.dart';
import 'package:mml_admin/views/ai/templates.dart';
import 'package:provider/provider.dart';

/// Page of the AI processing with the jobs, the prompt templates and which
/// genres are transcribed and prepared.
class AiScreen extends StatelessWidget {
  /// Initializes the screen.
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AiViewModel>(
      create: (context) => AiViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AiViewModel>(context, listen: false);
        return ValueListenableBuilder<AiSection>(
          valueListenable: vm.section,
          builder: (context, section, _) {
            return switch (section) {
              AiSection.jobs => AiJobsView(key: const ValueKey(AiSection.jobs)),
              AiSection.templates => AiTemplatesView(
                key: const ValueKey(AiSection.templates),
              ),
              AiSection.genres => AiGenresView(
                key: const ValueKey(AiSection.genres),
              ),
            };
          },
        );
      },
    );
  }
}
