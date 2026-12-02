import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class SoapService {
  static String get endpoint => kIsWeb
    ? 'http://localhost:8080/PlanificationTache/PlanificationTacheService'
    : 'http://10.0.2.2:8080/PlanificationTache/PlanificationTacheService';

  static Future<String> urgence(String priorite, String date) async {
    final envelope = '''<?xml version="1.0" encoding="UTF-8"?>
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tns="http://soap.taskflow.tn/">
 <soapenv:Header/>
 <soapenv:Body>
  <tns:niveauUrgence><arg0>$priorite</arg0><arg1>$date</arg1></tns:niveauUrgence>
 </soapenv:Body>
</soapenv:Envelope>''';
    final response = await http.post(Uri.parse(endpoint),
      headers: {'Content-Type':'text/xml; charset=utf-8','SOAPAction':''}, body: envelope);
    if(response.statusCode<200||response.statusCode>=300) throw Exception('Erreur SOAP HTTP ${response.statusCode}');
    final doc=XmlDocument.parse(response.body);
    final returns=doc.findAllElements('return').toList();
    final result=returns.isEmpty?null:returns.first.innerText;
    if(result==null) throw Exception('Réponse SOAP inattendue : ${response.body}');
    return result;
  }
}
