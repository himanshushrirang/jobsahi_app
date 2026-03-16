import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;

class CVGeneratorService {
  static final CVGeneratorService _instance = CVGeneratorService._internal();
  factory CVGeneratorService() => _instance;
  CVGeneratorService._internal();

  static CVGeneratorService get instance => _instance;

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
  }) async {
    final pdf = pw.Document();

    final profileImageBytes = await _loadNetworkImage(profileImagePath);
    pw.MemoryImage? profileImage;
    if (profileImageBytes != null) {
      profileImage = pw.MemoryImage(profileImageBytes);
    }

    final name = _capitalizeEachWord(
        userProfile['name'] ?? userProfile['userName'] ?? 'Student');
    final email = userProfile['email'] ?? '';
    final phone = userProfile['phone'] ?? '';
    final location = userProfile['location'] ?? '';
    final bio = userProfile['bio'] ?? '';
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
                    // Profile Image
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
                    pw.SizedBox(height: 25),

                    // Contact Section
                    _buildSectionTitle('CONTACT', PdfColors.white),
                    pw.SizedBox(height: 10),
                    if (phone.isNotEmpty)
                      _buildContactItemWithIcon('📞', phone, PdfColors.white),
                    if (email.isNotEmpty)
                      _buildContactItemWithIcon('✉️', email, PdfColors.white),
                    if (location.isNotEmpty && !_isCoordinates(location))
                      _buildContactItemWithIcon('📍', location, PdfColors.white),
                    pw.SizedBox(height: 20),

                    // Languages Section
                    if (languages.isNotEmpty) ...[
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
                    if (socialLinks.isNotEmpty) ...[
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
                                  width: 20,
                                  height: 20,
                                  decoration: pw.BoxDecoration(
                                    color: PdfColors.white,
                                    borderRadius: pw.BorderRadius.circular(4),
                                  ),
                                  child: pw.Center(
                                    child: pw.Text(
                                      _getSocialIcon(title),
                                      style: pw.TextStyle(
                                        fontSize: 10,
                                        color: primaryColor,
                                      ),
                                    ),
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
                      // Name
                      pw.Text(
                        name,
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      // Trade/Profession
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
                      pw.SizedBox(height: 6),
                      pw.Container(
                        width: 60,
                        height: 3,
                        color: accentColor,
                      ),

                      // About Me Section - Below Name
                      if (bio.isNotEmpty) ...[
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
                      pw.SizedBox(height: 20),

                      // Education Section
                      if (education.isNotEmpty) ...[
                        _buildSectionTitle('EDUCATION', primaryColor),
                        pw.SizedBox(height: 10),
                        ...education.map((edu) {
                          final qualification = edu['qualification'] ?? '';
                          final institute = edu['institute'] ?? '';
                          final startYear = edu['start_year']?.toString() ?? '';
                          final endYear = edu['end_year']?.toString() ?? '';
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
                      if (experience.isNotEmpty) ...[
                        _buildSectionTitle('WORK EXPERIENCE', primaryColor),
                        pw.SizedBox(height: 10),
                        ...experience.map((exp) {
                          final company =
                              exp['company'] ?? exp['company_name'] ?? '';
                          final position = exp['position'] ?? '';
                          final startDate = exp['start_date'] ?? '';
                          final endDate = exp['end_date'] ?? '';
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
                      if (skills.isNotEmpty) ...[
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
  }) async {
    try {
      final pdfBytes = await _generatePDFBytes(
        userProfile: userProfile,
        skills: skills,
        education: education,
        experience: experience,
        socialLinks: socialLinks,
        profileImagePath: profileImagePath,
      );

      final name = _capitalizeEachWord(
          userProfile['name'] ?? userProfile['userName'] ?? 'Student');

      final output = await getApplicationDocumentsDirectory();
      final fileName =
          'CV_${name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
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
        text: 'My CV',
      );
    } catch (e) {
      debugPrint('Error sharing file: $e');
    }
  }

  pw.Widget _buildSectionTitle(String title, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: color,
            letterSpacing: 1.5,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          width: 30,
          height: 2,
          color: color == PdfColors.white
              ? PdfColors.white
              : PdfColor.fromHex('#5C9A24'),
        ),
      ],
    );
  }

  pw.Widget _buildContactItemWithIcon(String icon, String text, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            icon,
            style: const pw.TextStyle(fontSize: 10),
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
