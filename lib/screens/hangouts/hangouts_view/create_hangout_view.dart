import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hangout_project/core/config/app_providers.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_app_bar.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_app_button.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text_field.dart';
import 'package:hangout_project/core/utils/custom_widgets/global_toast.dart';
import 'package:hangout_project/core/utils/custom_widgets/navigation_helper.dart';
import 'package:hangout_project/core/utils/helper_functions/responsive.dart';
import 'package:hangout_project/core/utils/helper_functions/time_utils.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

import '../hangouts_viewModel/hangouts_view_model.dart';
import '../model/hangout_draft.dart';
import '../model/hangout_rules.dart';
import '../widgets/option_chip.dart';
import '../widgets/people_stepper.dart';

class CreateHangoutView extends ConsumerStatefulWidget {
  const CreateHangoutView({super.key});

  @override
  ConsumerState<CreateHangoutView> createState() => _CreateHangoutViewState();
}

class _CreateHangoutViewState extends ConsumerState<CreateHangoutView> {
  // Hangouts here are spur of the moment, so the form leads with "how soon"
  // rather than a clock. An exact time is still one tap away.
  static const _presets = [
    (wait: Duration(minutes: 15), label: 'In 15 min'),
    (wait: Duration(minutes: 30), label: 'In 30 min'),
    (wait: Duration(hours: 1), label: 'In 1 hr'),
    (wait: Duration(hours: 2), label: 'In 2 hr'),
  ];

  final _titleController = TextEditingController();
  final _placeController = TextEditingController();

  // Exactly one of these is set: a preset, or a time from the picker.
  Duration? _wait = const Duration(minutes: 30);
  DateTime? _pickedTime;

  int _maxPeople = 4;
  bool _showErrors = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  HangoutDraft _draft(DateTime now) {
    return HangoutDraft(
      title: _titleController.text,
      place: _placeController.text,
      startsAt: _pickedTime ?? TimeUtils.roundUp(now.add(_wait!)),
      maxPeople: _maxPeople,
    );
  }

  Future<void> _pickTime() async {
    final now = ref.read(clockProvider)();
    final picked = await showTimePicker(
      context: context,
      helpText: 'Start time',
      initialTime: TimeOfDay.fromDateTime(
        _pickedTime ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (picked == null || !mounted) return;

    // A time earlier than now means after midnight, e.g. picking 12:30 AM at
    // 11 PM. The draft then decides whether that is still inside the window.
    var time = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (!time.isAfter(now)) time = time.add(const Duration(days: 1));

    setState(() {
      _pickedTime = time;
      _wait = null;
    });
  }

  Future<void> _submit() async {
    final now = ref.read(clockProvider)();
    final draft = _draft(now);
    if (!draft.isValid(now)) {
      setState(() => _showErrors = true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    try {
      await ref.read(hangoutsViewModelProvider.notifier).create(draft);
      if (!mounted) return;
      navPop(context: context);
      GlobalToast.success('Your hangout is live');
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      GlobalToast.somethingWentWrong();
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(nowProvider);
    final draft = _draft(now);

    return Scaffold(
      backgroundColor: ColorResource.white,
      appBar: const CustomAppBar(
        title: 'Start a hangout',
        leadingIcon: Icons.close_rounded,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: Responsive.maxFormWidth,
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: _buildForm(draft, now),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: CustomAppButton(
                    label: 'Post hangout',
                    isLoading: _isSaving,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(HangoutDraft draft, DateTime now) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: "What's the plan?",
          hintText: 'Chai at the canteen',
          controller: _titleController,
          maxLength: HangoutRules.titleMaxLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          errorText: _showErrors ? draft.titleError : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Where?',
          hintText: 'Nescafe, near Block C',
          icon: Icons.place_outlined,
          controller: _placeController,
          maxLength: HangoutRules.placeMaxLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          errorText: _showErrors ? draft.placeError : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        const CustomText(
          text: 'When?',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 10),
        _buildStartOptions(),
        const SizedBox(height: 10),
        _buildStartSummary(draft, now),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: 'How many people?',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: 2),
                  CustomText(
                    text: 'Including you',
                    fontSize: 13,
                    color: ColorResource.secondaryText,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            PeopleStepper(
              value: _maxPeople,
              min: HangoutRules.minPeople,
              max: HangoutRules.maxPeople,
              onChanged: (value) => setState(() => _maxPeople = value),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStartOptions() {
    final picked = _pickedTime;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final preset in _presets)
          OptionChip(
            label: preset.label,
            selected: _wait == preset.wait,
            onTap: () => setState(() {
              _wait = preset.wait;
              _pickedTime = null;
            }),
          ),
        OptionChip(
          icon: Icons.schedule_rounded,
          label: picked == null ? 'Pick a time' : TimeUtils.clock(picked),
          selected: picked != null,
          onTap: _pickTime,
        ),
      ],
    );
  }

  Widget _buildStartSummary(HangoutDraft draft, DateTime now) {
    final error = draft.startError(now);

    return CustomText(
      text: error ?? 'Starts at ${TimeUtils.clock(draft.startsAt)}',
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: error == null ? ColorResource.secondaryText : ColorResource.error,
    );
  }
}
