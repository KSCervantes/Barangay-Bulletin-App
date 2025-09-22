import 'package:flutter/material.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Create structured data for officials hierarchy
    final officials = {
      'captain': {
        'name': 'Juan Dela Cruz',
        'position': 'Barangay Captain',
        'description': 'Leader of the barangay, overseeing all operations.',
        'image': 'assets/images/Captain.jpg',
        'children': ['secretary', 'treasurer', 'Kagawads', 'sk_chairman'],
      },
      'secretary': {
        'name': 'Maria Santos',
        'position': 'Barangay Secretary',
        'description': 'Handles administrative tasks and documentation.',
        'image': 'assets/images/Secretary.jpg',
        'children': [],
      },
      'treasurer': {
        'name': 'Pedro Reyes',
        'position': 'Barangay Treasurer',
        'description': 'Manages barangay funds and financial records.',
        'image': 'assets/images/Treasurer.jpg',
        'children': [],
      },
      'Kagawads': {
        'name': 'Barangay Kagawads',
        'position': 'Committee Heads',
        'description': 'Lead various committees in the barangay.',
        'image': null,
        'children': [
          'Kagawad1',
          'Kagawad2',
          'Kagawad3',
          'Kagawad4',
          'Kagawad5',
          'Kagawad6',
          'Kagawad7',
        ],
      },
      'Kagawad1': {
        'name': 'Kagawad 1',
        'position': 'Committee on Peace and Order',
        'description': 'Handles peace and order initiatives.',
        'image': 'assets/images/Kagawad1.jpg',
        'children': [],
      },
      'Kagawad2': {
        'name': 'Kagawad 2',
        'position': 'Committee on Health',
        'description': 'Oversees health programs and initiatives.',
        'image': 'assets/images/Kagawad2.jpg',
        'children': [],
      },
      'Kagawad3': {
        'name': 'Kagawad 3',
        'position': 'Committee on Education',
        'description': 'Manages educational programs.',
        'image': 'assets/images/Kagawad3.jpg',
        'children': [],
      },
      'Kagawad4': {
        'name': 'Kagawad 4',
        'position': 'Committee on Infrastructure',
        'description': 'Oversees barangay infrastructure projects.',
        'image': 'assets/images/Kagawad4.jpg',
        'children': [],
      },
      'Kagawad5': {
        'name': 'Kagawad 5',
        'position': 'Committee on Agriculture',
        'description': 'Handles agricultural programs and initiatives.',
        'image': 'assets/images/Kagawad5.jpg',
        'children': [],
      },
      'Kagawad6': {
        'name': 'Kagawad 6',
        'position': 'Committee on Environment',
        'description': 'Oversees environmental programs.',
        'image': 'assets/images/Kagawad6.jpg',
        'children': [],
      },
      'Kagawad7': {
        'name': 'Kagawad 7',
        'position': 'Committee on Youth and Sports',
        'description': 'Manages youth and sports programs.',
        'image': 'assets/images/Kagawad7.jpg',
        'children': [],
      },
      'sk_chairman': {
        'name': 'SK Chairman',
        'position': 'Sangguniang Kabataan Chairman',
        'description': 'Leads the Sangguniang Kabataan and youth initiatives.',
        'image': 'assets/images/SK Chairman.jpg',
        'children': [],
      },
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Barangay Officials'),
        backgroundColor: colorScheme.primary,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'The Barangay Officials',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
            // Main organizational chart
            OrganizationalChart(
              officials: officials,
              rootId: 'captain',
              colorScheme: colorScheme,
            ),
            // Contact information
            ContactInformation(colorScheme: colorScheme),
          ],
        ),
      ),
    );
  }
}

class OrganizationalChart extends StatelessWidget {
  final Map<String, Map<String, dynamic>> officials;
  final String rootId;
  final ColorScheme colorScheme;
  final int level;

  const OrganizationalChart({
    Key? key,
    required this.officials,
    required this.rootId,
    required this.colorScheme,
    this.level = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final official = officials[rootId];
    final children = official?['children'] as List<dynamic>;

    // If this is the Kagawads group, render differently
    if (rootId == 'Kagawads') {
      return Column(
        children: [
          OfficialCard(
            name: official?['name'] ?? '',
            position: official?['position'] ?? '',
            description: official?['description'] ?? '',
            imagePath: official?['image'],
            colorScheme: colorScheme,
            level: level,
          ),
          if (children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final childId in children)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(top: 16, right: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primary,
                          ),
                          child: Center(
                            child: Text(
                              '${childId.toString().substring(7)}',
                              style: TextStyle(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: OrganizationalChart(
                            officials: officials,
                            rootId: childId,
                            colorScheme: colorScheme,
                            level: level + 1,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      );
    }

    return Column(
      children: [
        OfficialCard(
          name: official?['name'] ?? '',
          position: official?['position'] ?? '',
          description: official?['description'] ?? '',
          imagePath: official?['image'],
          colorScheme: colorScheme,
          level: level,
        ),
        if (children.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Column(
              children: [
                for (final childId in children)
                  OrganizationalChart(
                    officials: officials,
                    rootId: childId,
                    colorScheme: colorScheme,
                    level: level + 1,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class OfficialCard extends StatelessWidget {
  final String name;
  final String position;
  final String description;
  final String? imagePath;
  final ColorScheme colorScheme;
  final int level;

  const OfficialCard({
    Key? key,
    required this.name,
    required this.position,
    required this.description,
    required this.imagePath,
    required this.colorScheme,
    required this.level,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Different card styles based on hierarchy level
    final borderColor =
        [
          colorScheme.primary,
          colorScheme.secondary,
          colorScheme.tertiary,
          Colors.teal,
        ][level % 4];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 2),
      ),
      elevation: 3 - (level * 0.5).clamp(0, 3),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            if (imagePath != null)
              CircleAvatar(
                radius: 30 - (level * 3).clamp(0, 15).toDouble(),
                backgroundImage: AssetImage(imagePath!),
              )
            else
              Icon(
                Icons.groups,
                size: 50 - (level * 6).clamp(0, 30).toDouble(),
                color: colorScheme.primary,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 16 - (level * 1).clamp(0.0, 4.0).toDouble(),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    position,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: borderColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 14 - (level * 0.5).clamp(0.0, 2.0),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12 - (level * 0.5).clamp(0.0, 2.0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactInformation extends StatelessWidget {
  final ColorScheme colorScheme;

  const ContactInformation({Key? key, required this.colorScheme})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildContactItem(
            context,
            Icons.location_on,
            'Barangay Hall Location',
            '123 Barangay Street, City, Province',
            colorScheme,
          ),
          const SizedBox(height: 12),
          _buildContactItem(
            context,
            Icons.email,
            'Email Address',
            'barangay123@gmail.com',
            colorScheme,
          ),
          const SizedBox(height: 12),
          _buildContactItem(
            context,
            Icons.facebook,
            'Facebook Page',
            'facebook.com/Barangay123',
            colorScheme,
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(
    BuildContext context,
    IconData icon,
    String title,
    String detail,
    ColorScheme colorScheme,
  ) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: colorScheme.primary.withOpacity(0.2),
          radius: 20,
          child: Icon(icon, color: colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(detail, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
