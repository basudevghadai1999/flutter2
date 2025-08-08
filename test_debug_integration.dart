#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

/// Debug test to verify the complete integration flow
/// This simulates exactly what the Flutter controllers should be doing

void main() async {
  print('🔧 Debug Integration Test');
  print('=' * 40);
  
  await testCompleteFlow();
}

Future<void> testCompleteFlow() async {
  try {
    final client = HttpClient();
    
    // Test with the admin email that should be in local storage
    final testEmail = "bob.institute@sunshine.edu";
    
    print('📧 Testing with email: $testEmail');
    print('');
    
    // Step 1: Email to School ID lookup
    print('🔍 Step 1: Email-to-School ID lookup...');
    final emailLookupUri = Uri.parse('http://localhost:8001/analytics/school-id-by-email?email=$testEmail');
    final emailRequest = await client.getUrl(emailLookupUri);
    final emailResponse = await emailRequest.close();
    
    if (emailResponse.statusCode == 200) {
      final emailResponseBody = await emailResponse.transform(utf8.decoder).join();
      final emailData = jsonDecode(emailResponseBody);
      final schoolId = emailData['school_id'];
      final schoolName = emailData['school_name'];
      
      print('   ✅ School found: $schoolName');
      print('   📍 School ID: $schoolId');
      print('');
      
      // Step 2: Performance Metrics
      print('📊 Step 2: Performance Metrics...');
      final metricsUri = Uri.parse('http://localhost:8001/analytics/school-performance-metrics?school_id=$schoolId&time_range_days=30');
      final metricsRequest = await client.getUrl(metricsUri);
      final metricsResponse = await metricsRequest.close();
      
      if (metricsResponse.statusCode == 200) {
        final metricsResponseBody = await metricsResponse.transform(utf8.decoder).join();
        final metricsData = jsonDecode(metricsResponseBody);
        
        final gradeAverage = metricsData['average_grades']['overall_average'];
        final assignmentTime = metricsData['assignment_duration']['overall_average_hours'];
        
        print('   ✅ Performance metrics retrieved');
        print('   📈 Grade Average: $gradeAverage');
        print('   ⏱️  Assignment Time: $assignmentTime hours');
        print('');
        
        // Step 3: AI Usage Overview
        print('🤖 Step 3: AI Usage Overview...');
        final aiUsageUri = Uri.parse('http://localhost:8001/analytics/ai-usage-overview?school_id=$schoolId&time_range_days=30');
        final aiUsageRequest = await client.getUrl(aiUsageUri);
        final aiUsageResponse = await aiUsageRequest.close();
        
        if (aiUsageResponse.statusCode == 200) {
          final aiUsageResponseBody = await aiUsageResponse.transform(utf8.decoder).join();
          final aiUsageData = jsonDecode(aiUsageResponseBody);
          
          final writingDeviation = aiUsageData['writing_fingerprint_analytics']['average_deviation'];
          final writingTotal = aiUsageData['writing_fingerprint_analytics']['total_count'];
          final aiPromptAvg = aiUsageData['ai_prompt_usage']['average_usage'];
          final aiPromptTotal = aiUsageData['ai_prompt_usage']['total_count'];
          
          print('   ✅ AI usage overview retrieved');
          print('   ✍️  Writing Fingerprint Deviation: ${writingDeviation.toStringAsFixed(1)}%');
          print('   📝 Writing Fingerprint Total: $writingTotal');
          print('   🤖 AI Prompt Average: $aiPromptAvg');
          print('   🔢 AI Prompt Total: $aiPromptTotal');
          print('');
          
          // Show what should be displayed in the UI
          print('🖥️  Expected UI Display:');
          print('=' * 30);
          print('Grade Card: "${gradeAverage.toStringAsFixed(1)}%" (currently showing "88%")');
          print('Assignment Time Card: "${assignmentTime.toStringAsFixed(1)}" (currently showing "4.6")');
          print('Writing Fingerprint Deviation: "${writingDeviation.toStringAsFixed(1)}%"');
          print('Writing Fingerprint Total: "$writingTotal"');
          print('AI Prompt Average: "$aiPromptAvg"');
          print('AI Prompt Total: "$aiPromptTotal"');
          print('');
          
          print('🔧 Troubleshooting:');
          print('If you\'re still seeing hardcoded values (88%, 4.6), then:');
          print('1. 🔄 Restart the Flutter app completely (stop and start again)');
          print('2. 🧹 Clear browser cache if running on web');
          print('3. 🔥 Try hot restart (Ctrl+Shift+F5) instead of hot reload');
          print('4. 📱 Check that you\'re logged in with email: $testEmail');
          print('5. 🔍 Check browser console for debug logs from controllers');
          print('');
          
          print('✅ All backend endpoints are working correctly!');
          print('The issue is likely that the Flutter app needs to be restarted.');
          
        } else {
          print('   ❌ AI usage overview failed: ${aiUsageResponse.statusCode}');
        }
      } else {
        print('   ❌ Performance metrics failed: ${metricsResponse.statusCode}');
      }
    } else {
      print('   ❌ Email lookup failed: ${emailResponse.statusCode}');
    }
    
    client.close();
    
  } catch (e) {
    print('💥 Debug test failed: $e');
  }
}
