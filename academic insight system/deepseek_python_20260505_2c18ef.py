from flask import Flask, render_template, request, jsonify, redirect, url_for, flash
import mysql.connector
from mysql.connector import Error
from datetime import datetime

app = Flask(__name__)
app.secret_key = 'academic_insight_secret_key_2025_thapar'

DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "Noor#0343",
    "database": "student_insight"
}

def get_db():
    """Get database connection"""
    return mysql.connector.connect(**DB_CONFIG)

def query(sql, params=None):
    """Execute query and return all results"""
    db = get_db()
    cursor = db.cursor()
    cursor.execute(sql, params or ())
    result = cursor.fetchall()
    cursor.close()
    db.close()
    return result

def query_one(sql, params=None):
    """Execute query and return single result"""
    db = get_db()
    cursor = db.cursor()
    cursor.execute(sql, params or ())
    result = cursor.fetchone()
    cursor.close()
    db.close()
    return result

def execute(sql, params=None):
    """Execute insert/update/delete and return last row id"""
    db = get_db()
    cursor = db.cursor()
    cursor.execute(sql, params or ())
    db.commit()
    last_id = cursor.lastrowid
    cursor.close()
    db.close()
    return last_id

# ============================================================
# ORIGINAL ROUTES (Your existing functionality)
# ============================================================

@app.route('/')
def home():
    """Home page with summary statistics"""
    total_students = query_one("SELECT COUNT(*) FROM students")[0]
    total_subjects = query_one("SELECT COUNT(*) FROM subjects")[0]
    avg_attendance = query_one("SELECT ROUND(AVG(attendance_percentage), 1) FROM attendance")[0]
    avg_marks = query_one("SELECT ROUND(AVG(obtained_marks / max_marks * 100), 1) FROM marks m JOIN assessments a ON m.assessment_id = a.assessment_id")[0]
    return render_template('index.html',
        total_students=total_students,
        total_subjects=total_subjects,
        avg_attendance=avg_attendance,
        avg_marks=avg_marks
    )

@app.route('/students')
def students():
    """Student directory with filters"""
    dept_filter = request.args.get('branch', '')
    sem_filter = request.args.get('semester', '')
    search = request.args.get('search', '')

    sql = """
        SELECT s.student_id, s.name, s.branch, s.semester,
               ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct,
               ROUND(AVG(att.attendance_percentage), 1) AS avg_att
        FROM students s
        LEFT JOIN marks m ON s.student_id = m.student_id
        LEFT JOIN assessments a ON m.assessment_id = a.assessment_id
        LEFT JOIN attendance att ON s.student_id = att.student_id
        WHERE 1=1
    """
    params = []
    if dept_filter:
        sql += " AND s.branch = %s"
        params.append(dept_filter)
    if sem_filter:
        sql += " AND s.semester = %s"
        params.append(int(sem_filter))
    if search:
        sql += " AND s.name LIKE %s"
        params.append(f"%{search}%")
    sql += " GROUP BY s.student_id ORDER BY s.name"

    data = query(sql, params)
    branches = [r[0] for r in query("SELECT DISTINCT branch FROM students ORDER BY branch")]
    semesters = [r[0] for r in query("SELECT DISTINCT semester FROM students ORDER BY semester")]
    subjects = query("SELECT subject_id, subject_name FROM subjects ORDER BY subject_name")
    return render_template('students.html', students=data, branches=branches, 
                         semesters=semesters, subjects=subjects,
                         branch_filter=dept_filter, sem_filter=sem_filter, search=search)

@app.route('/student/<int:sid>')
def student_detail(sid):
    """Individual student profile page"""
    student = query_one("SELECT * FROM students WHERE student_id = %s", (sid,))
    if not student:
        flash('Student not found', 'error')
        return redirect(url_for('students'))
    
    # Get performance metrics using stored functions
    student_avg = query_one("SELECT fn_student_overall_pct(%s)", (sid,))[0]
    rank = query_one("SELECT fn_student_rank(%s)", (sid,))[0]
    class_avg = query_one("""
        SELECT ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1)
        FROM marks m JOIN assessments a ON m.assessment_id = a.assessment_id
    """)[0]
    
    # Get subject-wise report using stored procedure
    subject_report = query("CALL sp_student_subject_report(%s)", (sid,))
    
    # Get detailed subject-wise marks
    subject_marks = query("""
        SELECT sub.subject_name, a.assessment_type,
               m.obtained_marks, a.max_marks,
               ROUND(m.obtained_marks / a.max_marks * 100, 1) AS pct
        FROM marks m
        JOIN assessments a ON m.assessment_id = a.assessment_id
        JOIN subjects sub ON a.subject_id = sub.subject_id
        WHERE m.student_id = %s
        ORDER BY sub.subject_name, a.assessment_date
    """, (sid,))
    
    # Get attendance per subject
    attendance = query("""
        SELECT sub.subject_name, att.attendance_percentage
        FROM attendance att
        JOIN subjects sub ON att.subject_id = sub.subject_id
        WHERE att.student_id = %s
        ORDER BY sub.subject_name
    """, (sid,))
    
    # Get enrollment info
    enrollments = query("""
        SELECT sub.subject_name 
        FROM enrollments e 
        JOIN subjects sub ON e.subject_id = sub.subject_id 
        WHERE e.student_id = %s
    """, (sid,))
    
    return render_template('student_detail.html', student=student,
                           subject_marks=subject_marks, subject_report=subject_report,
                           attendance=attendance, class_avg=class_avg, 
                           student_avg=student_avg, rank=rank, enrollments=enrollments)

@app.route('/topper')
def topper():
    """Topper analysis page"""
    subject_filter = request.args.get('subject', '')
    if subject_filter:
        data = query("""
            SELECT s.student_id, s.name, s.branch, s.semester,
                   ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
            FROM students s
            JOIN marks m ON s.student_id = m.student_id
            JOIN assessments a ON m.assessment_id = a.assessment_id
            JOIN subjects sub ON a.subject_id = sub.subject_id
            WHERE sub.subject_name = %s
            GROUP BY s.student_id
            ORDER BY avg_pct DESC
            LIMIT 10
        """, (subject_filter,))
    else:
        data = query("""
            SELECT s.student_id, s.name, s.branch, s.semester,
                   ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
            FROM students s
            JOIN marks m ON s.student_id = m.student_id
            JOIN assessments a ON m.assessment_id = a.assessment_id
            GROUP BY s.student_id
            ORDER BY avg_pct DESC
            LIMIT 10
        """)
    subjects = [r[0] for r in query("SELECT subject_name FROM subjects ORDER BY subject_name")]
    return render_template('topper.html', data=data, subjects=subjects, subject_filter=subject_filter)

@app.route('/weak')
def weak():
    """Weak students detection page"""
    threshold = float(request.args.get('threshold', 50))
    low_attendance = float(request.args.get('low_att', 75))
    
    # Use stored procedure for weak students
    try:
        data = query("CALL sp_get_weak_students(%s, %s)", (threshold, low_attendance))
    except:
        # Fallback query if procedure fails
        data = query("""
            SELECT s.student_id, s.name, s.branch, s.semester,
                   ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct,
                   ROUND(AVG(att.attendance_percentage), 1) AS avg_att
            FROM students s
            JOIN marks m ON s.student_id = m.student_id
            JOIN assessments a ON m.assessment_id = a.assessment_id
            JOIN attendance att ON s.student_id = att.student_id
            GROUP BY s.student_id
            HAVING avg_pct < %s OR avg_att < %s
            ORDER BY avg_pct ASC
        """, (threshold, low_attendance))
    
    # Weak subjects per student
    weak_subjects = query("""
        SELECT s.name, sub.subject_name,
               ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id
        JOIN subjects sub ON a.subject_id = sub.subject_id
        GROUP BY s.student_id, sub.subject_id
        HAVING avg_pct < 40
        ORDER BY avg_pct ASC
    """)
    return render_template('weak.html', data=data, weak_subjects=weak_subjects,
                           threshold=threshold, low_attendance=low_attendance)

@app.route('/attendance')
def attendance():
    """Attendance report page"""
    subject_filter = request.args.get('subject', '')
    if subject_filter:
        data = query("""
            SELECT s.name, sub.subject_name, att.attendance_percentage
            FROM attendance att
            JOIN students s ON att.student_id = s.student_id
            JOIN subjects sub ON att.subject_id = sub.subject_id
            WHERE sub.subject_name = %s
            ORDER BY att.attendance_percentage DESC
        """, (subject_filter,))
    else:
        data = query("""
            SELECT s.name, sub.subject_name, att.attendance_percentage
            FROM attendance att
            JOIN students s ON att.student_id = s.student_id
            JOIN subjects sub ON att.subject_id = sub.subject_id
            ORDER BY s.name, sub.subject_name
        """)
    subjects = [r[0] for r in query("SELECT subject_name FROM subjects ORDER BY subject_name")]
    alerts = query("""
        SELECT s.name, sub.subject_name, att.attendance_percentage
        FROM attendance att
        JOIN students s ON att.student_id = s.student_id
        JOIN subjects sub ON att.subject_id = sub.subject_id
        WHERE att.attendance_percentage < 75
        ORDER BY att.attendance_percentage ASC
    """)
    return render_template('attendance.html', data=data, subjects=subjects,
                           subject_filter=subject_filter, alerts=alerts)

@app.route('/subjects')
def subjects():
    """Subject analysis page"""
    data = query("""
        SELECT sub.subject_id, sub.subject_name, sub.credits,
               COUNT(DISTINCT e.student_id) AS enrolled,
               ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct,
               ROUND(MAX(m.obtained_marks / a.max_marks * 100), 2) AS highest_pct,
               ROUND(MIN(m.obtained_marks / a.max_marks * 100), 2) AS lowest_pct
        FROM subjects sub
        LEFT JOIN enrollments e ON sub.subject_id = e.subject_id
        LEFT JOIN assessments a ON sub.subject_id = a.subject_id
        LEFT JOIN marks m ON a.assessment_id = m.assessment_id
        GROUP BY sub.subject_id
        ORDER BY sub.subject_name
    """)
    return render_template('subjects.html', subjects=data)

@app.route('/dashboard')
def dashboard():
    """Analytics dashboard page"""
    topper = query_one("""
        SELECT s.name, s.branch, ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id
        GROUP BY s.student_id
        ORDER BY avg_pct DESC LIMIT 1
    """)
    weak_student = query_one("""
        SELECT s.name, s.branch, ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id
        GROUP BY s.student_id
        ORDER BY avg_pct ASC LIMIT 1
    """)
    branch_perf = query("""
        SELECT s.branch,
               ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct,
               COUNT(DISTINCT s.student_id) AS cnt
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id
        GROUP BY s.branch ORDER BY avg_pct DESC
    """)
    subject_perf = query("""
        SELECT sub.subject_name,
               ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
        FROM subjects sub
        JOIN assessments a ON sub.subject_id = a.subject_id
        JOIN marks m ON a.assessment_id = m.assessment_id
        GROUP BY sub.subject_id ORDER BY avg_pct DESC
    """)
    sem_perf = query("""
        SELECT s.semester, ROUND(AVG(m.obtained_marks / a.max_marks * 100), 1) AS avg_pct
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id
        GROUP BY s.semester ORDER BY s.semester
    """)
    total_students = query_one("SELECT COUNT(*) FROM students")[0]
    low_att_count = query_one("""
        SELECT COUNT(DISTINCT student_id) FROM attendance WHERE attendance_percentage < 75
    """)[0]
    return render_template('dashboard.html',
        topper=topper, weak=weak_student,
        branch_perf=branch_perf, subject_perf=subject_perf, sem_perf=sem_perf,
        total_students=total_students, low_att_count=low_att_count
    )

# ============================================================
# NEW CRUD ROUTES (Add, Edit, Delete functionality)
# ============================================================

@app.route('/add-student', methods=['GET', 'POST'])
def add_student():
    """Add new student form and handler"""
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        branch = request.form.get('branch', '').strip()
        semester = request.form.get('semester', '')
        contact_no = request.form.get('contact_no', '').strip()
        subjects_list = request.form.getlist('subjects')
        
        # Validation
        if not all([name, branch, semester]):
            flash('Please fill all required fields (Name, Branch, Semester)', 'error')
            return redirect(url_for('add_student'))
        
        try:
            semester = int(semester)
            if semester < 1 or semester > 8:
                flash('Semester must be between 1 and 8', 'error')
                return redirect(url_for('add_student'))
            
            # Insert student
            sql = """INSERT INTO students (name, branch, semester, contact_no) 
                     VALUES (%s, %s, %s, %s)"""
            student_id = execute(sql, (name, branch, semester, contact_no if contact_no else None))
            
            # Auto-enroll in selected subjects
            if subjects_list:
                for sub_id in subjects_list:
                    try:
                        execute("""INSERT IGNORE INTO enrollments (student_id, subject_id) 
                                   VALUES (%s, %s)""", (student_id, int(sub_id)))
                    except Exception as e:
                        print(f"Error enrolling in subject {sub_id}: {e}")
            
            flash(f'✅ Student "{name}" added successfully! (ID: {student_id})', 'success')
            return redirect(url_for('student_detail', sid=student_id))
            
        except Exception as e:
            flash(f'❌ Error adding student: {str(e)}', 'error')
            return redirect(url_for('add_student'))
    
    # GET request - show form
    subjects = query("SELECT subject_id, subject_name, credits FROM subjects ORDER BY subject_name")
    return render_template('add_student.html', subjects=subjects)

@app.route('/edit-student/<int:sid>', methods=['GET', 'POST'])
def edit_student(sid):
    """Edit student form and handler"""
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        branch = request.form.get('branch', '').strip()
        semester = request.form.get('semester', '')
        contact_no = request.form.get('contact_no', '').strip()
        subjects_list = request.form.getlist('subjects')
        
        if not all([name, branch, semester]):
            flash('Please fill all required fields', 'error')
            return redirect(url_for('edit_student', sid=sid))
        
        try:
            semester = int(semester)
            
            # Update student details
            execute("""UPDATE students 
                      SET name=%s, branch=%s, semester=%s, contact_no=%s 
                      WHERE student_id=%s""", 
                   (name, branch, semester, contact_no if contact_no else None, sid))
            
            # Update enrollments - remove old, add new
            execute("DELETE FROM enrollments WHERE student_id = %s", (sid,))
            if subjects_list:
                for sub_id in subjects_list:
                    try:
                        execute("""INSERT IGNORE INTO enrollments (student_id, subject_id) 
                                   VALUES (%s, %s)""", (sid, int(sub_id)))
                    except:
                        pass
            
            flash(f'✅ Student "{name}" updated successfully!', 'success')
            return redirect(url_for('student_detail', sid=sid))
            
        except Exception as e:
            flash(f'❌ Error updating student: {str(e)}', 'error')
            return redirect(url_for('edit_student', sid=sid))
    
    # GET request - show form with existing data
    student = query_one("SELECT * FROM students WHERE student_id = %s", (sid,))
    if not student:
        flash('Student not found', 'error')
        return redirect(url_for('students'))
    
    all_subjects = query("SELECT subject_id, subject_name, credits FROM subjects ORDER BY subject_name")
    enrolled_subjects = query("SELECT subject_id FROM enrollments WHERE student_id = %s", (sid,))
    enrolled_ids = [r[0] for r in enrolled_subjects]
    
    return render_template('edit_student.html', student=student, subjects=all_subjects, 
                         enrolled_ids=enrolled_ids)

@app.route('/delete-student/<int:sid>', methods=['POST'])
def delete_student(sid):
    """Delete student handler"""
    try:
        student = query_one("SELECT name FROM students WHERE student_id = %s", (sid,))
        if student:
            name = student[0]
            execute("DELETE FROM students WHERE student_id = %s", (sid,))
            flash(f'🗑️ Student "{name}" deleted successfully!', 'success')
        else:
            flash('Student not found', 'error')
    except Exception as e:
        flash(f'❌ Error deleting student: {str(e)}', 'error')
    
    return redirect(url_for('students'))

@app.route('/add-marks', methods=['GET', 'POST'])
def add_marks():
    """Add marks form and handler"""
    if request.method == 'POST':
        student_id = request.form.get('student_id', '')
        assessment_id = request.form.get('assessment_id', '')
        obtained_marks = request.form.get('obtained_marks', '')
        
        if not all([student_id, assessment_id, obtained_marks]):
            flash('Please fill all fields', 'error')
            return redirect(url_for('add_marks'))
        
        try:
            student_id = int(student_id)
            assessment_id = int(assessment_id)
            obtained_marks = float(obtained_marks)
            
            # The trigger will handle validation (cap at max marks)
            execute("""INSERT INTO marks (student_id, assessment_id, obtained_marks) 
                      VALUES (%s, %s, %s)
                      ON DUPLICATE KEY UPDATE obtained_marks = %s""",
                   (student_id, assessment_id, obtained_marks, obtained_marks))
            
            flash('✅ Marks recorded successfully!', 'success')
            return redirect(url_for('student_detail', sid=student_id))
            
        except Exception as e:
            flash(f'❌ Error adding marks: {str(e)}', 'error')
            return redirect(url_for('add_marks'))
    
    # GET request - show form
    students = query("SELECT student_id, name, branch, semester FROM students ORDER BY name")
    assessments = query("""
        SELECT a.assessment_id, a.assessment_type, a.max_marks, a.assessment_date, sub.subject_name
        FROM assessments a
        JOIN subjects sub ON a.subject_id = sub.subject_id
        ORDER BY a.assessment_date DESC
    """)
    return render_template('add_marks.html', students=students, assessments=assessments)

@app.route('/add-attendance', methods=['GET', 'POST'])
def add_attendance():
    """Add attendance form and handler"""
    if request.method == 'POST':
        student_id = request.form.get('student_id', '')
        subject_id = request.form.get('subject_id', '')
        attendance_percentage = request.form.get('attendance_percentage', '')
        
        if not all([student_id, subject_id, attendance_percentage]):
            flash('Please fill all fields', 'error')
            return redirect(url_for('add_attendance'))
        
        try:
            student_id = int(student_id)
            subject_id = int(subject_id)
            attendance_percentage = float(attendance_percentage)
            
            # Insert or update attendance (trigger will validate range)
            execute("""INSERT INTO attendance (student_id, subject_id, attendance_percentage) 
                      VALUES (%s, %s, %s)
                      ON DUPLICATE KEY UPDATE attendance_percentage = %s""",
                   (student_id, subject_id, attendance_percentage, attendance_percentage))
            
            flash('✅ Attendance record saved successfully!', 'success')
            return redirect(url_for('student_detail', sid=student_id))
            
        except Exception as e:
            flash(f'❌ Error saving attendance: {str(e)}', 'error')
            return redirect(url_for('add_attendance'))
    
    # GET request - show form
    students = query("SELECT student_id, name, branch, semester FROM students ORDER BY name")
    subjects = query("SELECT subject_id, subject_name, credits FROM subjects ORDER BY subject_name")
    return render_template('add_attendance.html', students=students, subjects=subjects)

@app.route('/add-subject', methods=['GET', 'POST'])
def add_subject():
    """Add subject form and handler"""
    if request.method == 'POST':
        subject_name = request.form.get('subject_name', '').strip()
        credits = request.form.get('credits', '')
        
        if not all([subject_name, credits]):
            flash('Please fill all fields', 'error')
            return redirect(url_for('add_subject'))
        
        try:
            credits = int(credits)
            if credits < 1 or credits > 5:
                flash('Credits must be between 1 and 5', 'error')
                return redirect(url_for('add_subject'))
            
            execute("INSERT INTO subjects (subject_name, credits) VALUES (%s, %s)", 
                   (subject_name, credits))
            flash(f'✅ Subject "{subject_name}" added successfully!', 'success')
            return redirect(url_for('subjects'))
            
        except Exception as e:
            flash(f'❌ Error adding subject: {str(e)}', 'error')
            return redirect(url_for('add_subject'))
    
    # GET request - show form
    return render_template('add_subject.html')

@app.route('/add-assessment', methods=['GET', 'POST'])
def add_assessment():
    """Add assessment form and handler"""
    if request.method == 'POST':
        subject_id = request.form.get('subject_id', '')
        assessment_type = request.form.get('assessment_type', '')
        max_marks = request.form.get('max_marks', '')
        assessment_date = request.form.get('assessment_date', '')
        
        if not all([subject_id, assessment_type, max_marks, assessment_date]):
            flash('Please fill all fields', 'error')
            return redirect(url_for('add_assessment'))
        
        try:
            subject_id = int(subject_id)
            max_marks = float(max_marks)
            
            execute("""INSERT INTO assessments (subject_id, assessment_type, max_marks, assessment_date) 
                      VALUES (%s, %s, %s, %s)""",
                   (subject_id, assessment_type, max_marks, assessment_date))
            
            flash('✅ Assessment added successfully!', 'success')
            return redirect(url_for('subjects'))
            
        except Exception as e:
            flash(f'❌ Error adding assessment: {str(e)}', 'error')
            return redirect(url_for('add_assessment'))
    
    # GET request - show form
    subjects = query("SELECT subject_id, subject_name FROM subjects ORDER BY subject_name")
    assessment_types = ['Quiz', 'Mid-Term', 'End-Term', 'Assignment', 'Lab']
    return render_template('add_assessment.html', subjects=subjects, assessment_types=assessment_types)

# ============================================================
# API Routes (for AJAX/dynamic loading)
# ============================================================

@app.route('/api/assessments-by-subject/<int:subject_id>')
def api_assessments(subject_id):
    """API endpoint to get assessments for a subject"""
    data = query("""
        SELECT assessment_id, assessment_type, max_marks, assessment_date
        FROM assessments WHERE subject_id = %s
        ORDER BY assessment_date
    """, (subject_id,))
    return jsonify([{'id': r[0], 'type': r[1], 'max': float(r[2]), 'date': str(r[3])} for r in data])

@app.route('/api/branch-analysis')
def api_branch_analysis():
    """API endpoint for branch analysis"""
    try:
        data = query("CALL sp_branch_analysis()")
        return jsonify([{'branch': r[0], 'students': r[1], 'avg_score': float(r[2]), 
                        'avg_attendance': float(r[3]), 'passing': float(r[4])} for r in data])
    except:
        return jsonify({'error': 'Could not fetch branch analysis'})

# ============================================================
# Error Handlers
# ============================================================

@app.errorhandler(404)
def not_found(e):
    flash('Page not found', 'error')
    return redirect(url_for('home'))

@app.errorhandler(500)
def server_error(e):
    flash('Internal server error. Please try again.', 'error')
    return redirect(url_for('home'))

# ============================================================
# Main
# ============================================================

if __name__ == '__main__':
    print("=" * 60)
    print("Academic Insight System - Thapar Institute")
    print("=" * 60)
    print("Server starting at: http://127.0.0.1:5000")
    print("Press Ctrl+C to stop")
    print("=" * 60)
    app.run(debug=True, host='127.0.0.1', port=5000)