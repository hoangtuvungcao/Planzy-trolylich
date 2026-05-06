import 'package:flutter/material.dart';

import '../../core/utils/schedule_display_utils.dart';

class CategoryColorPicker extends StatefulWidget {
  final String initialColor;
  final Function(String) onColorSelected;

  const CategoryColorPicker({
    super.key,
    required this.initialColor,
    required this.onColorSelected,
  });

  @override
  State<CategoryColorPicker> createState() => _CategoryColorPickerState();
}

class _CategoryColorPickerState extends State<CategoryColorPicker> {
  late String selectedColor;

  static const List<String> defaultColors = [
    '#1F2937', // Indigo (Học)
    '#F97316', // Orange (Làm việc)
    '#A855F7', // Purple (Khác)
    '#EF4444', // Red (Exam)
    '#EC4899', // Pink (Deadline)
    '#06B6D4', // Cyan (Make-up)
    '#14B8A6', // Teal
    '#8B5CF6', // Violet
    '#3B82F6', // Blue
    '#10B981', // Emerald
    '#F59E0B', // Amber
    '#6366F1', // Indigo
  ];

  @override
  void initState() {
    super.initState();
    selectedColor = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _hexToColor(selectedColor);
    final selectedForeground = ScheduleDisplayUtils.foregroundOn(selected);

    return AlertDialog(
      title: const Text('Chọn màu sắc'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.8),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      'Aa',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: selectedForeground,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    selectedColor.toUpperCase(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: defaultColors.length,
              itemBuilder: (context, index) {
                final color = defaultColors[index];
                final isSelected = color == selectedColor;

                return GestureDetector(
                  onTap: () {
                    setState(() => selectedColor = color);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: _hexToColor(color),
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: scheme.onSurface, width: 3)
                          : Border.all(color: scheme.outlineVariant, width: 1),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: scheme.shadow.withValues(alpha: 0.14),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                      ],
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color: ScheduleDisplayUtils.foregroundOn(
                              _hexToColor(color),
                            ),
                          )
                        : null,
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            TextFormField(
              decoration: InputDecoration(
                labelText: 'Hex Code',
                hintText: '#RRGGBB',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              initialValue: selectedColor.replaceFirst('#', ''),
              onChanged: (value) {
                if (value.length == 6) {
                  setState(() => selectedColor = '#$value');
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onColorSelected(selectedColor);
            Navigator.pop(context);
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }

  Color _hexToColor(String hex) {
    final buffer = StringBuffer();
    if (!hex.startsWith('#')) buffer.write('#');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString().replaceFirst('#', '0xff')));
  }
}
