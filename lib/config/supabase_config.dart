// Supabase Configuration
// Replace these values with your actual Supabase project credentials
//
// STEP-BY-STEP INSTRUCTIONS TO FIND YOUR ANON KEY:
//
// 1. Go to https://supabase.com and log in to your account
// 2. Select your project (or create a new one if you haven't)
// 3. In the left sidebar, click on "Settings" (gear icon at the bottom)
// 4. Click on "API" in the settings menu
// 5. On the API settings page, you'll see a section called "Project API keys"
// 6. Look for the key labeled "anon" or "anon public" - this is your anon key
// 7. Click the "Copy" button next to the anon key (or the eye icon to reveal it first)
// 8. The anon key is a long string starting with "eyJ..." (it's a JWT token)
// 9. Paste it below as the anonKey value
//
// NOTE: There are two keys shown:
//   - "anon" or "anon public" key (use this one - it's safe for client-side use)
//   - "service_role" key (DO NOT use this one - it's for server-side only)
//
// Example format:
// static const String url = 'https://rcvvflziamxjsqshbmwt.supabase.co';
// static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJjdnZmbHppYW14anNxc2hibXd0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3MT...';

class SupabaseConfig {
  static const String url = 'https://rcvvflziamxjsqshbmwt.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJjdnZmbHppYW14anNxc2hibXd0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ5NTA5MjcsImV4cCI6MjA4MDUyNjkyN30.jBNHI-cRnNJYdky2nv9noD-vT8WXYrYd190_8_LhpWg';
}
