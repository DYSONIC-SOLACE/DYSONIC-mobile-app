import '../../theme/app_brand.dart';
import 'legal_document.dart';

const termsDocument = LegalDocument(
  title: 'Terms and Conditions',
  sections: [
    LegalSection(
      heading: 'Introduction',
      blocks: [
        LegalParagraph(
          'Welcome to ${AppBrand.name}! By accessing, browsing, registering for, '
          'or using our website, mobile application, monitoring dashboard, or '
          'any related services that are provided, you acknowledge that you '
          'have read, understood, and agree to be bound by these Terms and '
          'Conditions. These Terms and Conditions unconditionally extend and '
          'apply to all related applications, network services, software '
          'updates, or platform extensions. If you are not in agreement with '
          'all of these Terms and Conditions, you are prohibited from using '
          'this Platform, and you must discontinue use immediately. '
          '${AppBrand.name} recommends that you save or print a copy of these '
          'Terms and Conditions for your future reference.',
        ),
      ],
    ),
    LegalSection(
      heading: 'Agreement to Terms and Conditions',
      blocks: [
        LegalParagraph(
          '${AppBrand.name} Terms and Conditions (these "Terms" or these '
          '"Terms and Conditions") contained in this Agreement shall govern '
          'your use of this Platform, its features, and all its content '
          '(collectively referred to herein as this "Platform"). These Terms '
          'outline the rules, responsibilities, and regulations guiding the '
          'access and use of ${AppBrand.name}. All materials, operational '
          'data, telemetry displays, documents, monitoring services, or all '
          'other entities (collectively referred to as content) that appear '
          'on ${AppBrand.name} shall be administered subject to these Terms '
          'and Conditions. These Terms and Conditions apply in full force and '
          'effect to your use of this Platform, and your continued access or '
          'use of this Platform constitutes an express agreement with all the '
          'terms and conditions contained herein in full. Do not continue to '
          'use this Platform if you have any objection to any of the Terms '
          'and Conditions stated on this page.',
        ),
      ],
    ),
    LegalSection(
      heading: 'Definitions/Terminology',
      blocks: [
        LegalParagraph(
          'The following definitions apply to these Terms and Conditions, '
          'Privacy Statement, Disclaimer Notice, and all Agreements: "User," '
          '"Visitor," "Operator," "Client," "Customer," "You," and "Your" '
          'refers to you, the person(s) that access or use this Platform. '
          '"${AppBrand.name}," "We," "Our," and "Us" refers to our Platform, '
          'system administrators, and development team. "Party," "Parties," '
          'or "Us" refers to both you and us. All terms refer to all '
          'considerations of ${AppBrand.name} necessary to undertake support '
          'to you for the express purpose of meeting your User needs in '
          'respect of our services, under and subject to the prevailing laws '
          'of the Philippines. Any use of these definitions or other glossary '
          'terms in the singular, plural, capitalization, and/or pronoun are '
          'interchangeable but refer to the same.',
        ),
      ],
    ),
    LegalSection(
      heading: 'Intellectual Property Rights',
      blocks: [
        LegalParagraph(
          'Other than the content you lawfully own and choose to submit or '
          'record within the Platform, under these Terms, ${AppBrand.name} '
          'and/or its licensors own and reserve all intellectual property '
          'rights, title, and interest in and to this Platform, including its '
          'software code, algorithms, visual interfaces, branding, and '
          'documentation. You are granted a limited, non-exclusive, '
          'non-transferable, and revocable license, subject to the '
          'restrictions entailed in these Terms and Conditions, for purposes '
          'of viewing and utilizing this Platform\'s content and authorized '
          'features.',
        ),
      ],
    ),
    LegalSection(
      heading: 'Specific Terms and Conditions of Use',
      blocks: [
        LegalParagraph(
          'In addition to the general provisions stated above, your access to '
          'and operation of ${AppBrand.name} are governed by the following '
          'ten (10) core conditions:',
        ),
        LegalList(ordered: true, [
          LegalItem(
            lead: 'Acceptance and Binding Effect:',
            'By creating an account, logging in, or interacting with any '
            'feature of the Platform, you confirm that you have the legal '
            'capacity to enter into this agreement and agree to comply fully '
            'with all stated rules and policies.',
          ),
          LegalItem(
            lead: 'Authorized Scope of Use:',
            '${AppBrand.name} and its connected desalination and brine '
            'valorization systems are provided strictly for authorized '
            'research, testing, controlled deployment, and operational '
            'evaluation purposes rather than unverified commercial '
            'distribution.',
          ),
          LegalItem(
            lead: 'Role-Based Access Control:',
            'System visibility, administrative controls, and operational '
            'overrides are governed by assigned user roles, and you agree to '
            'access only the features and data permitted under your '
            'designated authorization level.',
          ),
          LegalItem(
            lead: 'Account and Credential Security:',
            'You are solely responsible for maintaining the confidentiality '
            'of your login credentials and must notify the system '
            'administrator immediately upon discovering any unauthorized '
            'access or security breach involving your account.',
          ),
          LegalItem(
            lead: 'Prohibited System Interference:',
            'Users are strictly prohibited from bypassing authentication '
            'protocols, modifying system configurations without '
            'authorization, introducing malicious code, or interfering with '
            'local network communications and automated processes.',
          ),
          LegalItem(
            lead: 'Hardware and Operational Safety:',
            'Users operating or supervising connected equipment must '
            'strictly follow established safety procedures, maintenance '
            'routines, and pre-deployment preparation protocols to ensure '
            'safe and sanitary operation.',
          ),
          LegalItem(
            lead: 'Output Testing and Verification:',
            'Any water, salt, mineral, or material outputs generated through '
            'the connected system must undergo formal laboratory testing and '
            'quality verification prior to human consumption, agricultural '
            'use, or external distribution.',
          ),
          LegalItem(
            lead: 'Automated Analytics and Environmental Variance:',
            'Predictive forecasts, monitoring insights, and automated '
            'purging decisions rely on continuous sensor inputs and ambient '
            'weather conditions, and are provided without guarantees of '
            'uninterrupted availability or absolute accuracy.',
          ),
          LegalItem(
            lead: 'Limitation of Liability:',
            'To the fullest extent permitted by law, ${AppBrand.name}, its '
            'developers, researchers, and affiliated institutions shall not '
            'be liable for any direct, indirect, incidental, or '
            'consequential damages resulting from hardware malfunction, '
            'power loss, weather fluctuations, or misuse of the Platform.',
          ),
          LegalItem(
            lead: 'Amendments and Governing Law:',
            '${AppBrand.name} reserves the right to modify or update these '
            'Terms and Conditions at any time, and any disputes arising from '
            'the use of the Platform shall be governed by and construed in '
            'accordance with the laws of the Republic of the Philippines.',
          ),
        ]),
      ],
    ),
  ],
);
