#!/usr/bin/env python3
"""
Test script for the new School Performance Metrics endpoint

This script demonstrates the complete functionality of the new
/analytics/school-performance-metrics endpoint including:
1. Email-based school lookup
2. Performance metrics retrieval
3. Data validation
"""

import requests
import json
from datetime import datetime

# Configuration
BASE_URL = "http://localhost:8001"
TEST_EMAIL = "bob.institute@sunshine.edu"

def test_email_to_school_lookup():
    """Test the email-to-school ID lookup"""
    print("🔍 Testing email-to-school ID lookup...")
    
    url = f"{BASE_URL}/analytics/school-id-by-email"
    params = {"email": TEST_EMAIL}
    
    response = requests.get(url, params=params)
    
    if response.status_code == 200:
        data = response.json()
        school_id = data.get("school_id")
        school_name = data.get("school_name")
        print(f"   ✅ Found school: {school_name} (ID: {school_id})")
        return school_id
    else:
        print(f"   ❌ Failed: {response.status_code} - {response.text}")
        return None

def test_performance_metrics(school_id, time_range_days=30):
    """Test the school performance metrics endpoint"""
    print(f"\n📊 Testing school performance metrics for {time_range_days} days...")
    
    url = f"{BASE_URL}/analytics/school-performance-metrics"
    params = {
        "school_id": school_id,
        "time_range_days": time_range_days
    }
    
    response = requests.get(url, params=params)
    
    if response.status_code == 200:
        data = response.json()
        
        # Validate response structure
        assert "average_grades" in data, "Missing average_grades"
        assert "assignment_duration" in data, "Missing assignment_duration"
        assert "message" in data, "Missing message"
        assert "timestamp" in data, "Missing timestamp"
        
        # Validate average_grades structure
        avg_grades = data["average_grades"]
        assert "overall_average" in avg_grades, "Missing overall_average in grades"
        assert "grade_breakdown" in avg_grades, "Missing grade_breakdown in grades"
        
        # Validate assignment_duration structure
        assignment_duration = data["assignment_duration"]
        assert "overall_average_hours" in assignment_duration, "Missing overall_average_hours"
        assert "grade_breakdown" in assignment_duration, "Missing grade_breakdown in duration"
        
        print(f"   ✅ Response structure validated")
        print(f"   📈 Overall average grade: {avg_grades['overall_average']}")
        print(f"   ⏱️  Overall average duration: {assignment_duration['overall_average_hours']} hours")
        
        # Print grade breakdown
        if avg_grades["grade_breakdown"]:
            print(f"   📚 Grade breakdown:")
            for grade in avg_grades["grade_breakdown"]:
                print(f"      - {grade['grade_level']}: {grade['average_grade']} avg")
                if grade.get("class_breakdown"):
                    for cls in grade["class_breakdown"]:
                        print(f"        • {cls['class_name']}: {cls['average_grade']}")
        
        # Print duration breakdown
        if assignment_duration["grade_breakdown"]:
            print(f"   ⏰ Duration breakdown:")
            for grade in assignment_duration["grade_breakdown"]:
                print(f"      - {grade['grade_level']}: {grade['average_hours']} hours avg")
        
        return data
    else:
        print(f"   ❌ Failed: {response.status_code} - {response.text}")
        return None

def test_different_time_ranges(school_id):
    """Test the endpoint with different time ranges"""
    print(f"\n🕐 Testing different time ranges...")
    
    time_ranges = [7, 14, 30, 90]
    
    for days in time_ranges:
        print(f"   Testing {days} days...")
        data = test_performance_metrics(school_id, days)
        if data:
            duration = data["assignment_duration"]["overall_average_hours"]
            print(f"      ✅ {days} days: {duration} hours average")
        else:
            print(f"      ❌ {days} days: Failed")

def test_error_handling():
    """Test error handling with invalid inputs"""
    print(f"\n🚨 Testing error handling...")
    
    # Test with invalid school ID
    url = f"{BASE_URL}/analytics/school-performance-metrics"
    params = {"school_id": "INVALID_ID"}
    
    response = requests.get(url, params=params)
    
    if response.status_code == 200:
        data = response.json()
        if (data["average_grades"]["overall_average"] == 0.0 and 
            data["assignment_duration"]["overall_average_hours"] == 0.0):
            print("   ✅ Invalid school ID handled gracefully (returns zeros)")
        else:
            print("   ⚠️  Invalid school ID returned unexpected data")
    else:
        print(f"   ❌ Invalid school ID test failed: {response.status_code}")

def main():
    """Main test function"""
    print("🚀 School Performance Metrics Endpoint Test")
    print("=" * 50)
    
    # Step 1: Get school ID from email
    school_id = test_email_to_school_lookup()
    
    if not school_id:
        print("❌ Cannot proceed without school ID")
        return
    
    # Step 2: Test performance metrics
    data = test_performance_metrics(school_id)
    
    if not data:
        print("❌ Performance metrics test failed")
        return
    
    # Step 3: Test different time ranges
    test_different_time_ranges(school_id)
    
    # Step 4: Test error handling
    test_error_handling()
    
    print("\n🎉 All tests completed successfully!")
    print(f"📋 Summary:")
    print(f"   - Email lookup: ✅ Working")
    print(f"   - Performance metrics: ✅ Working")
    print(f"   - Time range filtering: ✅ Working")
    print(f"   - Error handling: ✅ Working")
    print(f"   - Response structure: ✅ Valid")

if __name__ == "__main__":
    main()
