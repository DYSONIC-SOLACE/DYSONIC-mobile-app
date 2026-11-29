import '../../theme/app_brand.dart';
import 'legal_document.dart';

const privacyDocument = LegalDocument(
  title: 'Privacy Policy',
  sections: [
    LegalSection(
      blocks: [
        LegalList(ordered: true, [
          LegalItem(
            'This privacy policy will help you understand how '
            '${AppBrand.name} uses, stores, and protects the data you provide '
            'to us and the operational data generated when you access and use '
            'the ${AppBrand.name} web and mobile monitoring platform.',
          ),
          LegalItem(
            'We reserve the right to change this policy at any given time, of '
            'which you will be promptly updated. If you want to make sure '
            'that you are up to date with the latest changes, we advise you '
            'to frequently visit this page.',
          ),
        ]),
      ],
    ),
    LegalSection(
      heading: 'What User Data We Collect',
      blocks: [
        LegalParagraph(
          'When you access or use the platform, we may collect the following '
          'data:',
        ),
        LegalList([
          LegalItem(
            'Your account credentials, username, and assigned access role.',
          ),
          LegalItem(
            'Your contact information, such as your name and email address.',
          ),
          LegalItem(
            'Device connection details, session logs, and local network '
            'identifiers.',
          ),
          LegalItem(
            'Real-time environmental telemetry, sensor readings, and '
            'operational system logs.',
          ),
          LegalItem(
            'User interaction history, including configuration changes and '
            'manual control actions.',
          ),
        ]),
      ],
    ),
    LegalSection(
      heading: 'Why We Collect Your Data',
      blocks: [
        LegalParagraph('We are collecting your data for several reasons:'),
        LegalList([
          LegalItem(
            'To authenticate users and enforce role-based access permissions '
            'across the platform.',
          ),
          LegalItem(
            'To monitor real-time system health, environmental conditions, '
            'and desalination performance.',
          ),
          LegalItem(
            'To improve our services, predictive models, and system '
            'reliability.',
          ),
          LegalItem(
            'To maintain operational security, audit system activities, and '
            'troubleshoot technical issues.',
          ),
          LegalItem(
            'To support authorized academic research, system evaluation, and '
            'technical documentation.',
          ),
        ]),
      ],
    ),
    LegalSection(
      heading: 'Safeguarding and Securing the Data',
      blocks: [
        LegalParagraph(
          '${AppBrand.name} is committed to securing your data and keeping it '
          'confidential. ${AppBrand.name} has done all in its power to '
          'prevent data theft, unauthorized access, and disclosure by '
          'implementing appropriate authentication protocols, role-based '
          'access controls, and local data storage safeguards, which help us '
          'safeguard all the information we collect.',
        ),
      ],
    ),
    LegalSection(
      heading: 'Our Session and Local Storage Policy',
      blocks: [
        LegalList(ordered: true, [
          LegalItem(
            'Once you agree to log in and use the platform, you also agree to '
            'allow the system to use local session tokens and browser '
            'storage to maintain your authenticated state and analyze '
            'platform interaction patterns.',
          ),
          LegalItem(
            'The data we collect through session storage is used to '
            'customize your dashboard experience according to your assigned '
            'role and operational preferences. After session data is used '
            'for diagnostics or statistical evaluation, unnecessary '
            'temporary records are cleared from our system.',
          ),
          LegalItem(
            'Please note that session tokens and local storage files do not '
            'allow us to gain control of your computer or mobile device in '
            'any way. They are strictly used to verify your access level and '
            'monitor which features are actively utilized so that we can '
            'provide a reliable user experience.',
          ),
          LegalItem(
            'If you want to clear or disable local browser storage, you can '
            'do so by accessing the settings of your internet browser or '
            'logging out of your active session.',
          ),
        ]),
      ],
    ),
    LegalSection(
      heading: 'Links to Other Websites',
      blocks: [
        LegalParagraph(
          'Our platform may contain references or links that lead to '
          'external documentation or third-party websites. If you click on '
          'these links, ${AppBrand.name} is not held responsible for your '
          'data and privacy protection. Visiting those external resources is '
          'not governed by this privacy policy agreement, so make sure to '
          'read the privacy policy documentation of any external site you '
          'visit.',
        ),
      ],
    ),
    LegalSection(
      heading: 'Restricting the Collection of Your Personal Data',
      blocks: [
        LegalParagraph(
          'At some point, you might wish to restrict the use and collection '
          'of your personal data. You can achieve this by doing the '
          'following:',
        ),
        LegalList(ordered: true, [
          LegalItem(
            'When you are registering or filling out forms on the platform, '
            'provide only the required account details and avoid submitting '
            'unnecessary personal information.',
          ),
          LegalItem(
            'If you have already agreed to share your account information '
            'with us, feel free to contact the system administrator to '
            'update, restrict, or remove your profile records.',
          ),
          LegalItem(
            '${AppBrand.name} will not lease, sell, or distribute your '
            'personal or operational information to any third parties, '
            'unless we have your explicit permission or are required to do so '
            'by applicable law and institutional governance.',
          ),
        ]),
      ],
    ),
    LegalSection(
      heading: 'Specific Privacy and Data Governance Rules',
      blocks: [
        LegalParagraph(
          'In addition to the sections above, data handling within '
          '${AppBrand.name} is governed by the following ten (10) core '
          'privacy principles:',
        ),
        LegalList(ordered: true, [
          LegalItem(
            lead: 'Lawful and Transparent Collection:',
            'All personal and operational data is collected fairly, '
            'transparently, and strictly for documented system monitoring, '
            'security, and research purposes.',
          ),
          LegalItem(
            lead: 'Data Minimization:',
            'We collect only the minimum amount of personal and technical '
            'information necessary to authenticate users and operate the '
            'platform effectively.',
          ),
          LegalItem(
            lead: 'Local Infrastructure Storage:',
            'Operational telemetry, sensor logs, and user activity records '
            'are stored securely within the designated local network '
            'environment rather than unauthorized external servers.',
          ),
          LegalItem(
            lead: 'Role-Based Data Visibility:',
            'Access to sensitive administrative records and system logs is '
            'strictly restricted according to each user\'s assigned '
            'authorization level.',
          ),
          LegalItem(
            lead: 'Credential Confidentiality:',
            'User passwords and authentication tokens are protected using '
            'secure handling practices, and users are prohibited from '
            'sharing account credentials with others.',
          ),
          LegalItem(
            lead: 'Data Integrity and Accuracy:',
            'We maintain structured logging procedures to ensure that '
            'recorded telemetry and account records remain accurate, '
            'complete, and protected against unauthorized tampering.',
          ),
          LegalItem(
            lead: 'Limited Retention Period:',
            'Personal account records and operational datasets are retained '
            'only for as long as necessary to fulfill system administration, '
            'security auditing, and research objectives.',
          ),
          LegalItem(
            lead: 'Strict Non-Disclosure:',
            'User credentials, activity logs, and proprietary operational '
            'datasets shall never be sold, rented, or disclosed to '
            'unauthorized external parties.',
          ),
          LegalItem(
            lead: 'User Access and Correction Rights:',
            'Authorized users may request access to their personal account '
            'details and ask the system administrator to correct inaccurate '
            'or outdated information.',
          ),
          LegalItem(
            lead: 'Policy Updates and Accountability:',
            '${AppBrand.name} reserves the right to amend this Privacy '
            'Policy as system requirements evolve, and continued use of the '
            'platform signifies acceptance of those updates.',
          ),
        ]),
      ],
    ),
  ],
);
