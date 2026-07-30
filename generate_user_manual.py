from docx import Document
from pathlib import Path

manual = Document()
manual.add_heading('Surya Apartment Society Management System', level=1)
manual.add_paragraph('User Manual')

manual.add_heading('1. Introduction', level=2)
manual.add_paragraph(
    'This application helps society administrators and flat owners manage maintenance activities, '
    'view bills, payment history, notices, and complaints in a simple interface.'
)

manual.add_heading('2. User Roles', level=2)
manual.add_paragraph('Admin')
manual.add_paragraph(
    'The admin can manage owners, record society expenses, generate monthly maintenance bills, publish notices, and review complaints.'
)
manual.add_paragraph('Owner')
manual.add_paragraph(
    'The owner can log in to view profile details, see bills, review payment history, read society notices, and submit complaints.'
)

manual.add_heading('3. Getting Started', level=2)
manual.add_paragraph(
    'Open the app to start on the splash screen. After the splash screen, use the appropriate login screen for admins or owners.'
)
manual.add_paragraph('Admin Login:')
manual.add_paragraph(
    '- Enter your username or email.\n'
    '- Enter your password.\n'
    '- Optionally save login details for faster access.\n'
    '- Tap Login to enter the admin dashboard.', style='List Bullet'
)
manual.add_paragraph('Owner Login:')
manual.add_paragraph(
    '- Select "Login as Owner" from the login screen.\n'
    '- Enter your email or flat number.\n'
    '- Enter your password.\n'
    '- Tap Login to enter the owner dashboard.', style='List Bullet'
)

manual.add_heading('4. Admin Dashboard', level=2)
manual.add_paragraph(
    'The admin dashboard displays society metrics and provides access to management functions.'
)
manual.add_paragraph('Available admin sections:')
manual.add_paragraph('Dashboard', style='List Bullet')
manual.add_paragraph('Owners', style='List Bullet')
manual.add_paragraph('Monthly Expense', style='List Bullet')
manual.add_paragraph('Generate Bills', style='List Bullet')
manual.add_paragraph('Notices', style='List Bullet')
manual.add_paragraph('Logout', style='List Bullet')
manual.add_paragraph(
    'Use the sidebar menu to move between sections and perform society management actions.'
)

manual.add_heading('5. Owner Dashboard', level=2)
manual.add_paragraph(
    'The owner dashboard allows society members to access their personal information and service records.'
)
manual.add_paragraph('Available owner options:')
manual.add_paragraph('Home', style='List Bullet')
manual.add_paragraph('My Profile', style='List Bullet')
manual.add_paragraph('My Bills', style='List Bullet')
manual.add_paragraph('Payment History', style='List Bullet')
manual.add_paragraph('Download Bill', style='List Bullet')
manual.add_paragraph('Notices', style='List Bullet')
manual.add_paragraph('Complaints', style='List Bullet')
manual.add_paragraph('Logout', style='List Bullet')
manual.add_paragraph(
    'The drawer menu helps owners quickly navigate between information screens.'
)

manual.add_heading('6. Feature Guide', level=2)
manual.add_heading('6.1 Dashboard', level=3)
manual.add_paragraph(
    'The dashboard shows summary metrics about flats, owners, collected amounts, and pending dues. ' 
    'Tap cards if detailed information is available.'
)
manual.add_heading('6.2 Owners', level=3)
manual.add_paragraph(
    'Add or review society owners and maintain their contact details and flat assignments.'
)
manual.add_heading('6.3 Monthly Expense', level=3)
manual.add_paragraph(
    'Record society expenses such as maintenance, water, electricity, cleaning, and other charges.'
)
manual.add_heading('6.4 Generate Bills', level=3)
manual.add_paragraph(
    'Create monthly maintenance bills for active society members, including billing month and amount.'
)
manual.add_heading('6.5 Notices', level=3)
manual.add_paragraph(
    'Publish society notices and announcements for all members to read.'
)
manual.add_heading('6.6 Complaints', level=3)
manual.add_paragraph(
    'Submit and track complaints. Admins can update complaint status to keep members informed.'
)

manual.add_heading('7. How to Use', level=2)
manual.add_paragraph('Admin workflow:')
manual.add_paragraph(
    '1. Log in with admin credentials.
2. Review dashboard summaries.
3. Add owners and record expenses.
4. Generate monthly maintenance bills.
5. Publish notices and manage complaints.
6. Log out after completing your tasks.', style='List Number'
)
manual.add_paragraph('Owner workflow:')
manual.add_paragraph(
    '1. Use owner login.
2. View profile and current bills.
3. Check payment history.
4. Read notices.
5. Submit complaints when needed.
6. Log out after reviewing updates.', style='List Number'
)

manual.add_heading('8. Helpful Tips', level=2)
manual.add_paragraph(
    '- Keep login credentials secure.
- Regularly check notices for updates.
- Owners should review pending dues and payment history.
- Admins should keep records accurate before generating bills.'
)

manual.add_heading('9. Screenshots', level=2)
manual.add_paragraph(
    'Add actual screenshots of each screen to complete the user manual presentation. Examples include login screens, the dashboard, and notice or complaint pages.'
)
manual.add_paragraph('Suggested screenshots:')
manual.add_paragraph('Splash screen', style='List Bullet')
manual.add_paragraph('Admin login', style='List Bullet')
manual.add_paragraph('Owner login', style='List Bullet')
manual.add_paragraph('Admin dashboard', style='List Bullet')
manual.add_paragraph('Owner dashboard', style='List Bullet')

manual.add_heading('10. Contact Support', level=2)
manual.add_paragraph(
    'If you need help using the application, contact your society management support team with details about the issue and the screen where it occurred.'
)

output_path = Path('d:/kosqu/Socity Management/Society_Management_User_Manual.docx')
manual.save(output_path)
print(f'Saved: {output_path}')
