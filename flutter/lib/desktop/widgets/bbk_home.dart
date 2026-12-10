// BBKDesk: giao diện màn hình chính "bố cục trung tâm" của Bamboo K.
//
// Các widget ở đây chỉ nhận dữ liệu và chữ đã dịch qua tham số, không gọi bind/gFFI,
// để có thể xem trước độc lập, không cần thư viện Rust.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BbkColors {
  static const teal900 = Color(0xFF134E4A);
  static const teal800 = Color(0xFF115E59);
  static const teal700 = Color(0xFF0F766E);
  static const teal600 = Color(0xFF0D9488);
  static const teal500 = Color(0xFF14B8A6);
  static const teal100 = Color(0xFFCCFBF1);
}

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Nền vùng dưới dải đầu trang (xám xanh rất nhạt để thẻ trắng nổi lên).
Color bbkPageColor(BuildContext context) =>
    _isDark(context) ? const Color(0xFF18191E) : const Color(0xFFF3F6F6);

/// Nền của thẻ nổi (ô kết nối, thẻ thông báo) theo sáng/tối.
Color bbkCardColor(BuildContext context) =>
    _isDark(context) ? const Color(0xFF2B2D33) : Colors.white;

BoxDecoration bbkCardDecoration(BuildContext context) => BoxDecoration(
  color: bbkCardColor(context),
  borderRadius: BorderRadius.circular(18),
  border: Border.all(
    color: _isDark(context)
        ? Colors.white.withOpacity(0.06)
        : BbkColors.teal700.withOpacity(0.10),
  ),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(_isDark(context) ? 0.35 : 0.07),
      blurRadius: 16,
      offset: const Offset(0, 3),
    ),
  ],
);

/// Dải đầu trang: logo, tên ứng dụng, ID và mật khẩu của máy này.
class BbkHeroBanner extends StatelessWidget {
  final String appName;
  final String tagline;
  final String idLabel;
  final String id;
  final String passwordLabel;
  final String password;
  final bool showPassword;
  final String copyTooltip;
  final VoidCallback? onCopyId;
  final VoidCallback? onCopyPassword;
  final VoidCallback? onRefreshPassword;
  final String refreshTooltip;
  final VoidCallback? onEditPassword;
  final String editTooltip;
  final VoidCallback? onSettings;
  final String settingsTooltip;
  final Widget? logo;

  const BbkHeroBanner({
    Key? key,
    required this.appName,
    required this.tagline,
    required this.idLabel,
    required this.id,
    required this.passwordLabel,
    required this.password,
    this.showPassword = true,
    this.copyTooltip = '',
    this.onCopyId,
    this.onCopyPassword,
    this.onRefreshPassword,
    this.refreshTooltip = '',
    this.onEditPassword,
    this.editTooltip = '',
    this.onSettings,
    this.settingsTooltip = '',
    this.logo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.16),
            borderRadius: BorderRadius.circular(14),
          ),
          child:
              logo ??
              SvgPicture.asset('assets/icon.svg', width: 40, height: 40),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              appName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              tagline,
              style: TextStyle(
                color: Colors.white.withOpacity(0.72),
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ],
    );

    final pills = Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        _InfoPill(
          label: idLabel,
          value: id,
          valueSize: 24,
          tooltip: copyTooltip,
          onTap: onCopyId,
        ),
        if (showPassword)
          _InfoPill(
            label: passwordLabel,
            value: password,
            valueSize: 20,
            tooltip: copyTooltip,
            onTap: onCopyPassword,
            actions: [
              if (onRefreshPassword != null)
                _BannerIconButton(
                  icon: Icons.refresh,
                  tooltip: refreshTooltip,
                  onTap: onRefreshPassword!,
                ),
              if (onEditPassword != null)
                _BannerIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: editTooltip,
                  onTap: onEditPassword!,
                ),
            ],
          ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BbkColors.teal900, BbkColors.teal700, BbkColors.teal600],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 18, 14, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          brand,
          const SizedBox(width: 24),
          Expanded(child: pills),
          if (onSettings != null) ...[
            const SizedBox(width: 6),
            _BannerIconButton(
              icon: Icons.more_vert,
              tooltip: settingsTooltip,
              onTap: onSettings!,
              size: 22,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final String value;
  final double valueSize;
  final String tooltip;
  final VoidCallback? onTap;
  final List<Widget> actions;

  const _InfoPill({
    required this.label,
    required this.value,
    required this.valueSize,
    this.tooltip = '',
    this.onTap,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    Widget text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value.isEmpty ? '…' : value,
          style: TextStyle(
            color: Colors.white,
            fontSize: valueSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            height: 1.2,
          ),
        ),
      ],
    );
    if (onTap != null) {
      text = Tooltip(
        message: tooltip,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(onTap: onTap, child: text),
        ),
      );
    }
    return Container(
      constraints: const BoxConstraints(minWidth: 150),
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [text, const SizedBox(width: 8), ...actions],
      ),
    );
  }
}

class _BannerIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  const _BannerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 19,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        hoverColor: Colors.white.withOpacity(0.14),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(icon, color: Colors.white.withOpacity(0.9), size: size),
        ),
      ),
    );
  }
}

/// Nút "Kết nối" lớn.
class BbkPrimaryButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const BbkPrimaryButton({
    Key? key,
    required this.text,
    this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: BbkColors.teal700,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Đặt kiểu chữ trên Text để giữ phông của theme
            Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
