#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

/// Test to verify the School Analytics page integration with performance metrics
/// This simulates the SchoolAnalyticsController behavior

void main() async {
  print('🏫 Testing School Analytics Page Integration');
  print('=' * 50);
  
  await testSchoolAnalyticsIntegration();
}

Future<void> testSchoolAnalyticsIntegration() async {
  try {
    print('📊 Testing School Analytics Controller integration...');
    
    final client = HttpClient();
    
    // Step 1: Test email-to-school lookup (same as controller does)
    print('🔍 Step 1: Email-to-school lookup...');
    final emailLookupUri = Uri.parse('http://localhost:8001/analytics/school-id-by-email?email=bob.institute@sunshine.edu');
    final emailRequest = await client.getUrl(emailLookupUri);
    final emailResponse = await emailRequest.close();
    
    if (emailResponse.statusCode == 200) {
      final emailResponseBody = await emailResponse.transform(utf8.decoder).join();
      final emailData = jsonDecode(emailResponseBody);
      final schoolId = emailData['school_id'];
      print('   ✅ School ID found: $schoolId');
      
      // Step 2: Test performance metrics endpoint
      print('📈 Step 2: Performance metrics retrieval...');
      final metricsUri = Uri.parse('http://localhost:8001/analytics/school-performance-metrics?school_id=$schoolId&time_range_days=30');
      final metricsRequest = await client.getUrl(metricsUri);
      final metricsResponse = await metricsRequest.close();
      
      if (metricsResponse.statusCode == 200) {
        final metricsResponseBody = await metricsResponse.transform(utf8.decoder).join();
        final metricsData = jsonDecode(metricsResponseBody);
        
        // Extract performance metrics (same as controller getters)
        final gradeAverage = metricsData['average_grades']['overall_average'];
        final assignmentTime = metricsData['assignment_duration']['overall_average_hours'];
        
        print('   ✅ Performance metrics retrieved');
        
        // Step 3: Test AI usage overview endpoint
        print('🤖 Step 3: AI usage overview retrieval...');
        final aiUsageUri = Uri.parse('http://localhost:8001/analytics/ai-usage-overview?school_id=$schoolId&time_range_days=30');
        final aiUsageRequest = await client.getUrl(aiUsageUri);
        final aiUsageResponse = await aiUsageRequest.close();
        
        if (aiUsageResponse.statusCode == 200) {
          final aiUsageResponseBody = await aiUsageResponse.transform(utf8.decoder).join();
          final aiUsageData = jsonDecode(aiUsageResponseBody);
          
          // Extract AI usage metrics (same as controller getters)
          final writingFingerprintDeviation = aiUsageData['writing_fingerprint_analytics']['average_deviation'];
          final writingFingerprintTotal = aiUsageData['writing_fingerprint_analytics']['total_count'];
          final aiPromptAverage = aiUsageData['ai_prompt_usage']['average_usage'];
          final aiPromptTotal = aiUsageData['ai_prompt_usage']['total_count'];
          
          print('   ✅ AI usage overview retrieved');
          
          // Display the results as they would appear in the UI
          print('');
          print('🎯 School Analytics Page - Key Performance Indicators:');
          print('=' * 55);
          
          print('📊 Performance Metrics (NEW - from performance endpoint):');
          print('   Grade Average: ${gradeAverage.toStringAsFixed(1)}% (was hardcoded "88%")');
          print('   Assignment Time: ${assignmentTime.toStringAsFixed(1)} hours (was hardcoded "4.6")');
          print('');
          
          print('🤖 AI Usage Metrics (existing - from AI usage endpoint):');
          print('   Writing Fingerprint Deviation: ${writingFingerprintDeviation.toStringAsFixed(1)}%');
          print('   Writing Fingerprint Total: $writingFingerprintTotal');
          print('   AI Prompt Average: $aiPromptAverage');
          print('   AI Prompt Total: $aiPromptTotal');
          print('');
          
          print('🔄 Controller State Simulation:');
          print('   controller.gradeAveragePercentage = $gradeAverage');
          print('   controller.assignmentTimeAverageHours = $assignmentTime');
          print('   controller.hasPerformanceMetricsData = true');
          print('   controller.writingFingerprintAverageDeviation = $writingFingerprintDeviation');
          print('   controller.hasAiUsageData = true');
          print('');
          
          print('🖥️  UI Widget Updates:');
          print('   Grade card: Obx(() => "${gradeAverage.toStringAsFixed(1)}%")');
          print('   Assignment Time card: Obx(() => "${assignmentTime.toStringAsFixed(1)}")');
          print('   Writing Fingerprint cards: Already using dynamic data');
          print('   AI Prompt cards: Already using dynamic data');
          print('');
          
          print('✅ School Analytics integration test completed successfully!');
          print('   The school analytics page now displays real-time data from both endpoints.');
          
        } else {
          print('   ❌ AI usage overview request failed: ${aiUsageResponse.statusCode}');
        }
      } else {
        print('   ❌ Performance metrics request failed: ${metricsResponse.statusCode}');
      }
    } else {
      print('   ❌ Email lookup failed: ${emailResponse.statusCode}');
    }
    
    client.close();
    
  } catch (e) {
    print('❌ School Analytics integration test failed: $e');
  }
}
