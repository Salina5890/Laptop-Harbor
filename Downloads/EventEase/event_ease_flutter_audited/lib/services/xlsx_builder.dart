import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';


class XlsxSheet {
  final String name;
  final List<String> headers;
  final List<List<String>> rows;

  const XlsxSheet({required this.name, required this.headers, required this.rows});
}


class XlsxBuilder {
  XlsxBuilder._();

  static Uint8List build(List<XlsxSheet> sheets) {
    final archive = Archive();

    void addFile(String path, String content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(path, bytes.length, bytes));
    }

    addFile('[Content_Types].xml', _contentTypesXml(sheets.length));
    addFile('_rels/.rels', _rootRelsXml);
    addFile('xl/workbook.xml', _workbookXml(sheets));
    addFile('xl/_rels/workbook.xml.rels', _workbookRelsXml(sheets.length));
    addFile('xl/styles.xml', _stylesXml);
    for (var i = 0; i < sheets.length; i++) {
      addFile('xl/worksheets/sheet${i + 1}.xml', _sheetXml(sheets[i]));
    }

    return ZipEncoder().encodeBytes(archive);
  }

  static String _contentTypesXml(int sheetCount) {
    final overrides = StringBuffer();
    for (var i = 1; i <= sheetCount; i++) {
      overrides.write('<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>');
    }
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
        '$overrides'
        '</Types>';
  }

  static const _rootRelsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>';

  static String _workbookXml(List<XlsxSheet> sheets) {
    final sheetTags = StringBuffer();
    for (var i = 0; i < sheets.length; i++) {
      sheetTags.write('<sheet name="${_escapeXmlAttr(_safeSheetName(sheets[i].name, i))}" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
    }
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets>$sheetTags</sheets>'
        '</workbook>';
  }

  static String _workbookRelsXml(int sheetCount) {
    final rels = StringBuffer();
    for (var i = 1; i <= sheetCount; i++) {
      rels.write('<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>');
    }
    rels.write('<Relationship Id="rId${sheetCount + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>');
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '$rels'
        '</Relationships>';
  }

  static const _stylesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<fonts count="2">'
      '<font><sz val="11"/><name val="Calibri"/></font>'
      '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
      '</fonts>'
      '<fills count="3">'
      '<fill><patternFill patternType="none"/></fill>'
      '<fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FF163327"/><bgColor indexed="64"/></patternFill></fill>'
      '</fills>'
      '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="2">'
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
      '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>'
      '</cellXfs>'
      '</styleSheet>';

  static String _sheetXml(XlsxSheet sheet) {
    final buf = StringBuffer();
    buf.write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">');

    final colCount = sheet.headers.length;
    if (colCount > 0) {
      buf.write('<cols>');
      for (var c = 0; c < colCount; c++) {
        buf.write('<col min="${c + 1}" max="${c + 1}" width="${_columnWidth(sheet, c)}" customWidth="1"/>');
      }
      buf.write('</cols>');
    }

    buf.write('<sheetData>');
    buf.write(_rowXml(1, sheet.headers, headerStyle: true));
    for (var r = 0; r < sheet.rows.length; r++) {
      buf.write(_rowXml(r + 2, sheet.rows[r], headerStyle: false));
    }
    buf.write('</sheetData>');
    buf.write('</worksheet>');
    return buf.toString();
  }

  static String _rowXml(int rowNumber, List<String> values, {required bool headerStyle}) {
    final buf = StringBuffer('<row r="$rowNumber">');
    for (var c = 0; c < values.length; c++) {
      final ref = '${_columnLetter(c)}$rowNumber';
      final style = headerStyle ? ' s="1"' : '';
      final text = _escapeXmlText(values[c]);
      buf.write('<c r="$ref" t="inlineStr"$style><is><t xml:space="preserve">$text</t></is></c>');
    }
    buf.write('</row>');
    return buf.toString();
  }

  static double _columnWidth(XlsxSheet sheet, int col) {
    var longest = sheet.headers[col].length;
    for (final row in sheet.rows) {
      if (col < row.length && row[col].length > longest) longest = row[col].length;
    }
    return (longest + 2).clamp(10, 48).toDouble();
  }

  static String _columnLetter(int index) {
    var i = index;
    var letters = '';
    do {
      letters = String.fromCharCode(65 + (i % 26)) + letters;
      i = (i ~/ 26) - 1;
    } while (i >= 0);
    return letters;
  }

  static String _safeSheetName(String name, int index) {
    var safe = name.replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ').trim();
    if (safe.isEmpty) safe = 'Sheet${index + 1}';
    return safe.length > 31 ? safe.substring(0, 31) : safe;
  }

  static String _escapeXmlAttr(String s) => _escapeXmlText(s).replaceAll('"', '&quot;');

  static String _escapeXmlText(String s) {
    final cleaned = s.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
    return cleaned.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
  }
}
