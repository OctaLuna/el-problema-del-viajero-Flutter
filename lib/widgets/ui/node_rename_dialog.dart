import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'app_button.dart';

Future<String?> showRenameDialog(
  BuildContext context,
  String currentLabel,
) async {
  final controller = TextEditingController(text: currentLabel);
  controller.selection =
      TextSelection(baseOffset: 0, extentOffset: currentLabel.length);

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.sidebarBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.sidebarBorder),
      ),
      title: const Text(
        'Renombrar nodo',
        style: TextStyle(color: AppColors.sidebarText, fontSize: 16),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: const TextStyle(color: AppColors.sidebarText),
        cursorColor: AppColors.sidebarText,
        decoration: InputDecoration(
          hintText: 'Nombre del nodo',
          hintStyle:
              const TextStyle(color: AppColors.sidebarMuted, fontSize: 14),
          filled: true,
          fillColor: AppColors.sidebarHover,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.sidebarBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.sidebarBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.sidebarText, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) Navigator.of(ctx).pop(value.trim());
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.sidebarMuted),
          ),
        ),
        AppButton(
          label: 'Guardar',
          onPressed: () {
            final v = controller.text.trim();
            if (v.isNotEmpty) Navigator.of(ctx).pop(v);
          },
        ),
      ],
    ),
  );
}

Future<String?> showWeightDialog(
  BuildContext context,
  double currentWeight,
) async {
  final controller =
      TextEditingController(text: currentWeight.toStringAsFixed(1));
  controller.selection = TextSelection(
      baseOffset: 0, extentOffset: controller.text.length);

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.sidebarBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.sidebarBorder),
      ),
      title: const Text(
        'Editar distancia',
        style: TextStyle(color: AppColors.sidebarText, fontSize: 16),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: AppColors.sidebarText),
        cursorColor: AppColors.sidebarText,
        decoration: InputDecoration(
          hintText: 'Distancia',
          hintStyle:
              const TextStyle(color: AppColors.sidebarMuted, fontSize: 14),
          filled: true,
          fillColor: AppColors.sidebarHover,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.sidebarBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.sidebarBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.sidebarText, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        onSubmitted: (value) {
          if (double.tryParse(value) != null) Navigator.of(ctx).pop(value);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.sidebarMuted),
          ),
        ),
        AppButton(
          label: 'Guardar',
          onPressed: () {
            final v = controller.text.trim();
            if (double.tryParse(v) != null) Navigator.of(ctx).pop(v);
          },
        ),
      ],
    ),
  );
}
