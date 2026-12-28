# TravelPro – Traveling Business Management App (Starter)

This is a responsive HTML/CSS/JavaScript starter for an Android-ready traveling business manager.

## Included in this starter
- Sign in and account creation using Supabase Auth (email + password)
- Profile fields: name, email, mobile and vehicle type (Travellers / Pick-up)
- Bookings: name, mobile, rent, start date, location and notes
- Travellers accounts get a booking end-date field; Pick-up accounts do not
- Advance and later payments recorded separately
- Client dues and client booking/payment history
- Fuel and maintenance expense records
- Fuel date/time is captured automatically when saving
- Date-range operating profit estimate
- Booking CSV export
- Responsive desktop and mobile navigation

## Important limitations of this starter
This is a first working foundation, not a finished production release.
- Configure Supabase email verification and password recovery in Supabase.
- Phone OTP/SMS verification requires a supported SMS provider and additional configuration. The mobile number is stored as profile information in this starter; it is not independently verified.
- Email + password sign-in is implemented. Do not store passwords in Excel or in your own database tables.
- The app currently assumes one business vehicle type per account. Multi-vehicle support should be added if an account can operate both Travellers and Pick-up vehicles.
- Profit is shown as booking value for bookings whose service start date is in the range, minus fuel and maintenance expenses dated in the range. For multi-day bookings, revenue allocation across individual days needs a business rule before this can be treated as an accurate daily/monthly report.
- Add stronger validation, payment caps, edit/delete workflows, PDF receipts, backups, and audit history before using it for important live business records.

## Setup

### 1. Create Supabase project
1. Visit https://supabase.com/ and create a project.
2. Open Project Settings > API.
3. Copy the Project URL and anon/publishable key.
4. Open `js/app.js` and replace:
   - `YOUR_SUPABASE_PROJECT_URL`
   - `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY`

The anon/publishable key is intended for browser apps when Row Level Security is correctly enabled. Never put a service-role key in frontend code.

### 2. Create database tables
1. Open Supabase > SQL Editor.
2. Open `supabase-schema.sql` from this project.
3. Paste and run the complete SQL script.

### 3. Configure authentication
In Supabase > Authentication:
- Configure your email provider and email confirmation settings.
- Configure the Site URL and redirect URLs for your test and deployed app.
- For SMS verification, configure a supported phone/SMS provider and implement the phone OTP flow before claiming phone numbers are verified.

### 4. Run locally
You can use VS Code with the Live Server extension and open `index.html`.
A local web server is recommended; do not simply double-click the HTML file.

### 5. Build Android later
After testing the web app, add Capacitor to the project and build using Android build tools or a cloud GitHub Actions workflow. The Android APK packaging and signing steps are a separate stage.

## Data model
- `profiles`: account profile and vehicle type
- `bookings`: one row per client booking
- `payments`: one row per payment/instalment
- `expenses`: fuel and maintenance records

Every business table includes `user_id`, and Row Level Security policies ensure each signed-in account can access only its own records.
