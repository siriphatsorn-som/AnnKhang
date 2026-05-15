import 'package:ann_khang/screen/home.dart';
import 'package:flutter/material.dart';
import '../theme/app_color.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSave;
  final bool isLoading;
  final bool showSave;
  final List<Widget>? extraActions;
  final Color? iconColor;
  

  const CustomAppBar({
    super.key,
    this.onBack,
    this.onSave,
    this.isLoading = false,
    this.showSave = true,
    this.extraActions,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,

      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        iconSize: 36,
        color: iconColor ?? AppColors.textPrimary,
        onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (_) => false,
              );
            }
          },
      ),

      actions: [
        if (extraActions != null) ...extraActions!,
        if (showSave)
          Padding(
            padding: const EdgeInsets.only(right: 0),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: (isLoading || onSave == null) ? null : onSave,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  bottomLeft: Radius.circular(32),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      bottomLeft: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check,
                                color: AppColors.primary, size: 32),
                            SizedBox(width: 8),
                            Text(
                              "Save",
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}