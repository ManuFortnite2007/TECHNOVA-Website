import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/page_header.dart';

class ThemeSettingsPage extends StatelessWidget {
  final ThemeController controller;

  const ThemeSettingsPage({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const PageHeader(
          title: 'Personalización',
          subtitle:
              'El administrador puede adaptar GymCore a la identidad de su gimnasio.',
        ),
        const SizedBox(height: 24),

        _Section(
          title: 'Apariencia',
          subtitle:
              'Cambia entre claro, oscuro o sigue la configuración del dispositivo.',
          child: SegmentedButton<GymCoreThemeMode>(
            segments: const [
              ButtonSegment(
                value: GymCoreThemeMode.light,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Claro'),
              ),
              ButtonSegment(
                value: GymCoreThemeMode.dark,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Oscuro'),
              ),
              ButtonSegment(
                value: GymCoreThemeMode.system,
                icon: Icon(Icons.phone_android_rounded),
                label: Text('Sistema'),
              ),
            ],
            selected: {
              controller.mode,
            },
            onSelectionChanged: (values) {
              controller.setMode(values.first);
            },
          ),
        ),

        const SizedBox(height: 18),

        _Section(
          title: 'Estilo de color',
          subtitle:
              'Un toque cambia los colores principales de toda la interfaz.',
          child: LayoutBuilder(
            builder: (
              context,
              constraints,
            ) {
              final columns =
                  constraints.maxWidth >= 900
                      ? 3
                      : constraints.maxWidth >= 560
                          ? 2
                          : 1;

              return GridView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                itemCount:
                    GymCoreThemePresets.all.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: 116,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (
                  context,
                  index,
                ) {
                  final preset =
                      GymCoreThemePresets.all[index];

                  final selected =
                      preset.id ==
                          controller.preset.id;

                  return _PresetCard(
                    preset: preset,
                    selected: selected,
                    onTap: () {
                      controller
                          .setPreset(preset);
                    },
                  );
                },
              );
            },
          ),
        ),

        const SizedBox(height: 18),

        _Section(
          title: 'Vista previa',
          subtitle:
              'Así se verá la identidad seleccionada.',
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface(context),
              borderRadius:
                  BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.border(context),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary,
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    color: Theme.of(context)
                        .colorScheme
                        .onPrimary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.preset.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              fontWeight:
                                  FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller
                            .preset.description,
                        style: TextStyle(
                          color: AppTheme
                              .mutedText(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle_rounded,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .primaryContainer,
            borderRadius:
                BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(
                Icons.saved_search_rounded,
                color: Theme.of(context)
                    .colorScheme
                    .onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'La selección se guarda automáticamente en la tablet.',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onPrimaryContainer,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.border(context),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color:
                  AppTheme.mutedText(context),
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  final GymCoreThemePreset preset;
  final bool selected;
  final VoidCallback onTap;

  const _PresetCard({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    final neutralBackground = dark
        ? const Color(0xFF1A1A1D)
        : const Color(0xFFF4F4F6);

    final selectedBackground = Color.alphaBlend(
      preset.seedColor.withAlpha(dark ? 42 : 28),
      neutralBackground,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? selectedBackground
                : neutralBackground,
            borderRadius:
                BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? preset.seedColor
                  : AppTheme.border(context),
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: preset.seedColor.withAlpha(
                        dark ? 36 : 22,
                      ),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: preset.seedColor,
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Text(
                      preset.name,
                      style: const TextStyle(
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      preset.description,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme
                            .faintText(context),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
