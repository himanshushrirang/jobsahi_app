import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;

class ResumeGeneratorService {
  static final ResumeGeneratorService _instance = ResumeGeneratorService._internal();
  factory ResumeGeneratorService() => _instance;
  ResumeGeneratorService._internal();

  static ResumeGeneratorService get instance => _instance;

  Future<Uint8List?> _loadNetworkImage(String? url) async {
    if (url == null || url.isEmpty) return null;
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
    } catch (e) {
      debugPrint('Error loading image: $e');
    }
    return null;
  }

  Future<Uint8List> _generatePDFBytes({
    required Map<String, dynamic> userProfile,
    required List<String> skills,
    required List<Map<String, dynamic>> education,
    required List<Map<String, dynamic>> experience,
    required List<Map<String, dynamic>> socialLinks,
    String? profileImagePath,
    Map<String, bool>? config,
  }) async {
    final pdf = pw.Document();
    final sections = config ?? {
      'showImage': true,
      'showGeneralInfo': true,
      'showBio': true,
      'showLanguages': true,
      'showSocialLinks': true,
      'showSkills': true,
      'showExperience': true,
      'showEducation': true,
    };

    final profileImageBytes = sections['showImage'] == true 
        ? await _loadNetworkImage(profileImagePath)
        : null;
    pw.MemoryImage? profileImage;
    if (profileImageBytes != null) {
      profileImage = pw.MemoryImage(profileImageBytes);
    }

    // Load Jobsahi Icon for Footer
    final iconData = await rootBundle.load('assets/icons/jobsahi_icon.png');
    final iconBytes = iconData.buffer.asUint8List();
    final jobsahiIcon = pw.MemoryImage(iconBytes);

    final name = _capitalizeEachWord(
        userProfile['name'] ?? userProfile['userName'] ?? 'Student');
    final email = userProfile['email'] ?? '';
    final phone = userProfile['phone'] ?? '';
    final location = userProfile['location'] ?? '';
    final bio = userProfile['bio'] ?? '';
    final gender = userProfile['gender'] ?? '';
    final dob = userProfile['dateOfBirth'] ?? userProfile['dob'] ?? '';
    final languages = _parseList(userProfile['languages']);
    final trade = userProfile['trade'] ?? '';

    final primaryColor = PdfColor.fromHex('#0B537D');
    final accentColor = PdfColor.fromHex('#5C9A24');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        build: (pw.Context context) {
          return pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Left Sidebar
              pw.Container(
                width: 200,
                color: primaryColor,
                padding: const pw.EdgeInsets.all(20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (sections['showImage'] != true) pw.SizedBox(height: 30),
                    // Profile Image
                    if (sections['showImage'] == true)
                      pw.Center(
                        child: pw.Container(
                          width: 100,
                          height: 100,
                          decoration: pw.BoxDecoration(
                            shape: pw.BoxShape.circle,
                            border: pw.Border.all(
                              color: PdfColors.white,
                              width: 3,
                            ),
                          ),
                          child: pw.ClipOval(
                            child: profileImage != null
                                ? pw.Image(profileImage, fit: pw.BoxFit.cover)
                                : pw.Container(
                                    color: PdfColors.white,
                                    child: pw.Center(
                                      child: pw.Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : 'S',
                                        style: pw.TextStyle(
                                          fontSize: 40,
                                          fontWeight: pw.FontWeight.bold,
                                          color: primaryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    if (sections['showImage'] == true) pw.SizedBox(height: 25),

                    // Contact Section
                    if (sections['showGeneralInfo'] == true) ...[
                      _buildSectionTitle('CONTACT', PdfColors.white),
                      pw.SizedBox(height: 10),
                      if (phone.isNotEmpty)
                        _buildContactItemWithIcon(phone, PdfColors.white),
                      if (email.isNotEmpty)
                        _buildContactItemWithIcon(email, PdfColors.white),
                      if (location.isNotEmpty && !_isCoordinates(location))
                        _buildContactItemWithIcon(location, PdfColors.white),
                      
                      // Personal Info
                      if (gender.isNotEmpty || dob.isNotEmpty) ...[
                        pw.SizedBox(height: 20),
                        _buildSectionTitle('PERSONAL', PdfColors.white),
                        pw.SizedBox(height: 10),
                        if (gender.isNotEmpty)
                          _buildContactItemWithIcon(_capitalizeEachWord(gender), PdfColors.white),
                        if (dob.isNotEmpty)
                          _buildContactItemWithIcon(dob, PdfColors.white),
                      ],
                      pw.SizedBox(height: 20),
                    ],

                    // Languages Section
                    if (sections['showLanguages'] == true && languages.isNotEmpty) ...[
                      _buildSectionTitle('LANGUAGES', PdfColors.white),
                      pw.SizedBox(height: 10),
                      ...languages.map((lang) => pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 6),
                            child: pw.Row(
                              children: [
                                pw.Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const pw.BoxDecoration(
                                    color: PdfColors.white,
                                    shape: pw.BoxShape.circle,
                                  ),
                                ),
                                pw.SizedBox(width: 8),
                                pw.Expanded(
                                  child: pw.Text(
                                    lang,
                                    style: const pw.TextStyle(
                                      color: PdfColors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                      pw.SizedBox(height: 20),
                    ],

                    // Social Links Section with Hyperlinks
                    if (sections['showSocialLinks'] == true && socialLinks.isNotEmpty) ...[
                      _buildSectionTitle('SOCIAL LINKS', PdfColors.white),
                      pw.SizedBox(height: 10),
                      ...socialLinks.map((link) {
                        final title = link['title']?.toString() ?? '';
                        final url = link['profile_url']?.toString() ?? '';
                        if (title.isEmpty && url.isEmpty) return pw.SizedBox();
                        return pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 8),
                          child: pw.UrlLink(
                            destination: url.isNotEmpty ? url : '#',
                            child: pw.Row(
                              children: [
                                pw.Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const pw.BoxDecoration(
                                    color: PdfColors.white,
                                    shape: pw.BoxShape.circle,
                                  ),
                                ),
                                pw.SizedBox(width: 8),
                                pw.Expanded(
                                  child: pw.Text(
                                    title.isNotEmpty ? title : _extractDomain(url),
                                    style: pw.TextStyle(
                                      color: PdfColors.white,
                                      fontSize: 10,
                                      decoration: pw.TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),

              // Right Content Section
              pw.Expanded(
                child: pw.Container(
                  color: PdfColors.white,
                  padding: const pw.EdgeInsets.all(30),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Name and Profession with Underline
                      pw.Container(
                        padding: const pw.EdgeInsets.only(bottom: 4),
                        decoration: pw.BoxDecoration(
                          border: pw.Border(
                            bottom: pw.BorderSide(
                              color: accentColor,
                              width: 3,
                            ),
                          ),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              name,
                              style: pw.TextStyle(
                                fontSize: 28,
                                fontWeight: pw.FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                            if (trade.isNotEmpty) ...[
                              pw.SizedBox(height: 4),
                              pw.Text(
                                trade,
                                style: pw.TextStyle(
                                  fontSize: 14,
                                  color: accentColor,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // About Me Section - Below Name
                      if (sections['showBio'] == true && bio.isNotEmpty) ...[
                        pw.SizedBox(height: 20),
                        _buildSectionTitle('ABOUT ME', primaryColor),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          bio,
                          style: const pw.TextStyle(
                            color: PdfColors.grey700,
                            fontSize: 10,
                            lineSpacing: 1.5,
                          ),
                        ),
                      ],
                      if (sections['showBio'] == true && bio.isNotEmpty) pw.SizedBox(height: 20),

                      // Education Section
                      if (sections['showEducation'] == true && education.isNotEmpty) ...[
                        _buildSectionTitle('EDUCATION', primaryColor),
                        pw.SizedBox(height: 10),
                        ...education.map((edu) {
                          final qualification = edu['qualification'] ?? '';
                          final institute = edu['institute'] ?? '';
                          final startYear = edu['startYear']?.toString() ??
                              edu['start_year']?.toString() ??
                              '';
                          final endYear = edu['endYear']?.toString() ??
                              edu['end_year']?.toString() ??
                              '';
                          final cgpa = edu['cgpa']?.toString() ?? '';
                          final isPursuing = edu['is_pursuing'] == true ||
                              edu['is_pursuing'] == 1 ||
                              edu['is_pursuing'] == '1';

                          if (qualification.isEmpty && institute.isEmpty) {
                            return pw.SizedBox();
                          }

                          return pw.Container(
                            margin: const pw.EdgeInsets.only(bottom: 12),
                            child: pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Container(
                                  width: 8,
                                  height: 8,
                                  margin: const pw.EdgeInsets.only(
                                      top: 4, right: 10),
                                  decoration: pw.BoxDecoration(
                                    color: accentColor,
                                    shape: pw.BoxShape.circle,
                                  ),
                                ),
                                pw.Expanded(
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      if (qualification.isNotEmpty)
                                        pw.Text(
                                          qualification,
                                          style: pw.TextStyle(
                                            fontSize: 12,
                                            fontWeight: pw.FontWeight.bold,
                                            color: PdfColors.grey800,
                                          ),
                                        ),
                                      if (institute.isNotEmpty)
                                        pw.Text(
                                          institute,
                                          style: const pw.TextStyle(
                                            fontSize: 10,
                                            color: PdfColors.grey600,
                                          ),
                                        ),
                                      if (startYear.isNotEmpty ||
                                          endYear.isNotEmpty)
                                        pw.Text(
                                          '$startYear - ${isPursuing ? 'Present' : endYear}',
                                          style: pw.TextStyle(
                                            fontSize: 9,
                                            color: accentColor,
                                          ),
                                        ),
                                      if (cgpa.isNotEmpty) ...[
                                        pw.SizedBox(height: 2),
                                        pw.Text(
                                          'Score/CGPA: $cgpa',
                                          style: const pw.TextStyle(
                                            fontSize: 9,
                                            color: PdfColors.grey700,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        pw.SizedBox(height: 15),
                      ],

                      // Work Experience Section
                      if (sections['showExperience'] == true && experience.isNotEmpty) ...[
                        _buildSectionTitle('WORK EXPERIENCE', primaryColor),
                        pw.SizedBox(height: 10),
                        ...experience.map((exp) {
                          final company =
                              exp['company'] ?? exp['company_name'] ?? '';
                          final position = exp['position'] ?? '';
                          final startDate = exp['startDate'] ?? exp['start_date'] ?? '';
                          final endDate = exp['endDate'] ?? exp['end_date'] ?? '';
                          final description = exp['description'] ?? '';

                          if (company.isEmpty && position.isEmpty) {
                            return pw.SizedBox();
                          }

                          return pw.Container(
                            margin: const pw.EdgeInsets.only(bottom: 12),
                            child: pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Container(
                                  width: 8,
                                  height: 8,
                                  margin: const pw.EdgeInsets.only(
                                      top: 4, right: 10),
                                  decoration: pw.BoxDecoration(
                                    color: accentColor,
                                    shape: pw.BoxShape.circle,
                                  ),
                                ),
                                pw.Expanded(
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      if (position.isNotEmpty)
                                        pw.Text(
                                          position,
                                          style: pw.TextStyle(
                                            fontSize: 12,
                                            fontWeight: pw.FontWeight.bold,
                                            color: PdfColors.grey800,
                                          ),
                                        ),
                                      if (company.isNotEmpty)
                                        pw.Text(
                                          company,
                                          style: const pw.TextStyle(
                                            fontSize: 10,
                                            color: PdfColors.grey600,
                                          ),
                                        ),
                                      if (startDate.isNotEmpty ||
                                          endDate.isNotEmpty)
                                        pw.Text(
                                          '$startDate - ${endDate.isEmpty ? 'Present' : endDate}',
                                          style: pw.TextStyle(
                                            fontSize: 9,
                                            color: accentColor,
                                          ),
                                        ),
                                      if (description.isNotEmpty) ...[
                                        pw.SizedBox(height: 4),
                                        pw.Text(
                                          description,
                                          style: const pw.TextStyle(
                                            fontSize: 9,
                                            color: PdfColors.grey700,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        pw.SizedBox(height: 15),
                      ],

                      // Skills Section
                      if (sections['showSkills'] == true && skills.isNotEmpty) ...[
                        _buildSectionTitle('SKILLS', primaryColor),
                        pw.SizedBox(height: 10),
                        pw.Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: skills.map((skill) {
                            return pw.Container(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: pw.BoxDecoration(
                                color: primaryColor,
                                borderRadius: pw.BorderRadius.circular(15),
                              ),
                              child: pw.Text(
                                skill,
                                style: const pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 9,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      
                      pw.Spacer(),
                      
                      // Simplified Footer
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Image(jobsahiIcon, width: 18, height: 18),
                          pw.SizedBox(width: 8),
                          pw.Text(
                            'Generated by Jobsahi (Satpuda Group)',
                            style: pw.TextStyle(
                              fontSize: 9,
                              color: PdfColors.grey500,
                              fontStyle: pw.FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  Future<File?> generatePDF({
    required Map<String, dynamic> userProfile,
    required List<String> skills,
    required List<Map<String, dynamic>> education,
    required List<Map<String, dynamic>> experience,
    required List<Map<String, dynamic>> socialLinks,
    String? profileImagePath,
    Map<String, bool>? config,
  }) async {
    try {
      final pdfBytes = await _generatePDFBytes(
        userProfile: userProfile,
        skills: skills,
        education: education,
        experience: experience,
        socialLinks: socialLinks,
        profileImagePath: profileImagePath,
        config: config,
      );

      final name = _capitalizeEachWord(
          userProfile['name'] ?? userProfile['userName'] ?? 'Student');

      final output = await getApplicationDocumentsDirectory();
      final fileName =
          'Resume_${name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(pdfBytes);

      return file;
    } catch (e) {
      debugPrint('Error generating PDF: $e');
      return null;
    }
  }

  Future<void> shareFile(File file) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'My Resume',
      );
    } catch (e) {
      debugPrint('Error sharing file: $e');
    }
  }

  pw.Widget _buildSectionTitle(String title, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 2),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(
                color: color == PdfColors.white
                    ? PdfColors.white
                    : PdfColor.fromHex('#5C9A24'),
                width: 1.5,
              ),
            ),
          ),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: color,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildContactItemWithIcon(String text, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(
            width: 4,
            height: 4,
            decoration: pw.BoxDecoration(
              color: color,
              shape: pw.BoxShape.circle,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Text(
              text,
              style: pw.TextStyle(
                color: color,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSocialIcon(String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('linkedin')) return 'in';
    if (lowerTitle.contains('github')) return 'GH';
    if (lowerTitle.contains('twitter') || lowerTitle.contains('x')) return 'X';
    if (lowerTitle.contains('facebook')) return 'fb';
    if (lowerTitle.contains('instagram')) return 'IG';
    if (lowerTitle.contains('portfolio')) return '🌐';
    if (lowerTitle.contains('youtube')) return 'YT';
    return '🔗';
  }

  String _extractDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.replaceFirst('www.', '');
    } catch (e) {
      return url;
    }
  }

  String _capitalizeEachWord(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  List<String> _parseList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    }
    if (value is String) {
      return value
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return [];
  }

  bool _isCoordinates(String location) {
    final coordPattern = RegExp(
      r'^(Lat:|Latitude:)?\s*-?\d+\.?\d*\s*,\s*(Lng:|Longitude:)?\s*-?\d+\.?\d*$',
      caseSensitive: false,
    );
    return coordPattern.hasMatch(location.trim());
  }
}
