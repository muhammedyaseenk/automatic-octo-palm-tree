import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Profile {
  final String name;
  final int age;
  final String title;
  final String tagline;
  final String photoUrl;
  final String location;
  final String education;
  final List<String> tags;
  final String about;
  final List<String> lookingFor;
  final List<String> interests;
  final bool verified;
  final bool premium;

  Profile({
    required this.name,
    required this.age,
    required this.title,
    required this.tagline,
    required this.photoUrl,
    required this.location,
    required this.education,
    required this.tags,
    required this.about,
    required this.lookingFor,
    required this.interests,
    this.verified = false,
    this.premium = false,
  });
}

class ProfileCard extends StatelessWidget {
  final Profile profile;
  final VoidCallback? onTap;
  final VoidCallback? onSkip;
  final VoidCallback? onLove;

  const ProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onSkip,
    this.onLove,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final bool isCompact = c.maxWidth < 380;

        final double cardPadding = isCompact ? 18 : 24;
        final double avatarRadius = isCompact ? 38 : 50;
        final double nameSize = isCompact ? 20 : 24;
        final double ageSize = isCompact ? 18 : 22;
        final double titleSize = isCompact ? 11 : 12;
        final double taglineSize = isCompact ? 14 : 16;
        final double bodySize = isCompact ? 12 : 13;
        final double chipFont = isCompact ? 10 : 11;
        final double sectionSpacing = isCompact ? 10 : 14;
        final double buttonSize = isCompact ? 48 : 58;
        final double buttonIcon = isCompact ? 24 : 28;

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.all(cardPadding),
              decoration: BoxDecoration(
            color: const Color(0xFFFFFBF5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE7E2D9), width: 1.5),
            boxShadow: [
              BoxShadow(
                blurRadius: 28,
                offset: const Offset(0, 10),
                color: Colors.black.withOpacity(0.05),
              ),
              BoxShadow(
                blurRadius: 10,
                offset: const Offset(0, 3),
                color: const Color(0xFFC0A062).withOpacity(0.1),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFC0A062), Color(0xFFD4AF37)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 14,
                              offset: const Offset(0, 3),
                              color: const Color(0xFFC0A062).withOpacity(0.35),
                            ),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFFFBF5),
                          ),
                          child: CircleAvatar(
                            radius: avatarRadius,
                            backgroundImage: NetworkImage(profile.photoUrl),
                            backgroundColor: const Color(0xFFF9F7E2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              profile.name,
                              style: GoogleFonts.cormorantGaramond(
                                fontWeight: FontWeight.w600,
                                fontSize: nameSize,
                                color: const Color(0xFF3B3A36),
                                letterSpacing: 0.4,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            ', ${profile.age}',
                            style: GoogleFonts.cormorantGaramond(
                              fontWeight: FontWeight.w400,
                              fontSize: ageSize,
                              color: const Color(0xFF8A8680),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on, size: 10, color: Color(0xFFC0A062)),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              profile.location,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: titleSize - 1,
                                color: const Color(0xFF8A8680),
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.school, size: 10, color: Color(0xFFC0A062)),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              profile.education,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: titleSize - 1,
                                color: const Color(0xFF8A8680),
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        profile.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: titleSize,
                          color: const Color(0xFF6B6860),
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  if (profile.verified)
                    Positioned(
                      top: 0,
                      right: 15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B3A36),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                              color: Colors.black.withOpacity(0.15),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified, size: 12, color: Color(0xFFC0A062)),
                            const SizedBox(width: 3),
                            Text(
                              'Verified',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (profile.premium)
                    Positioned(
                      top: 0,
                      left: 15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFC0A062), Color(0xFFD4AF37)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                              color: const Color(0xFFC0A062).withOpacity(0.3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 12, color: Colors.white),
                            const SizedBox(width: 3),
                            Text(
                              'Premium',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              SizedBox(height: sectionSpacing),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F7E2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE7E2D9)),
                ),
                child: Text(
                  '"${profile.tagline}"',
                  style: GoogleFonts.cormorantGaramond(
                    fontWeight: FontWeight.w500,
                    fontSize: taglineSize,
                    color: const Color(0xFF3B3A36),
                    fontStyle: FontStyle.italic,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              SizedBox(height: sectionSpacing),

              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: profile.tags
                    .map(
                      (t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B3A36),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          t,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFFFFFBF5),
                            fontSize: chipFont,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),

              SizedBox(height: sectionSpacing),

              Text(
                profile.about,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: bodySize,
                  color: const Color(0xFF6B6860),
                  height: 1.5,
                  letterSpacing: 0.1,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: sectionSpacing),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _BulletSection(
                      title: 'Seeking',
                      items: profile.lookingFor,
                      icon: Icons.favorite_border,
                      iconColor: const Color(0xFFC0A062),
                      bodySize: bodySize,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BulletSection(
                      title: 'Passions',
                      items: profile.interests,
                      icon: Icons.auto_awesome,
                      iconColor: const Color(0xFFC0A062),
                      bodySize: bodySize,
                    ),
                  ),
                ],
              ),
                    ],
                  ),
                ),
              ),
                  Container(
                    height: 1,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Color(0xFFE7E2D9), Colors.transparent],
                      ),
                    ),
                  ),
                  SizedBox(height: sectionSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CircleActionButton(
                        icon: Icons.close,
                        color: const Color(0xFF8A8680),
                        size: buttonSize,
                        iconSize: buttonIcon,
                        onTap: onSkip,
                      ),
                      const SizedBox(width: 28),
                      _CircleActionButton(
                        icon: Icons.favorite,
                        color: const Color(0xFFC0A062),
                        size: buttonSize,
                        iconSize: buttonIcon,
                        isPrimary: true,
                        onTap: onLove,
                      ),
                    ],
                  ),
            ],
          ),
            ),
          ),
        );
      },
    );
  }
}

class _BulletSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final IconData icon;
  final Color iconColor;
  final double bodySize;

  const _BulletSection({
    required this.title,
    required this.items,
    required this.icon,
    required this.iconColor,
    required this.bodySize,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: bodySize,
            color: const Color(0xFF3B3A36),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        ...items.take(2).map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 12, color: iconColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item,
                    softWrap: true,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: bodySize - 1,
                      color: const Color(0xFF6B6860),
                      height: 1.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final bool isPrimary;
  final VoidCallback? onTap;

  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.iconSize,
    this.isPrimary = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isPrimary
            ? const LinearGradient(
                colors: [Color(0xFFC0A062), Color(0xFFD4AF37)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPrimary ? null : color,
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 5),
            color: color.withOpacity(0.3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(
            child: Icon(icon, color: Colors.white, size: iconSize),
          ),
        ),
      ),
    );
  }
}
