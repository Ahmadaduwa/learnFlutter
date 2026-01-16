from flask import Flask, request, jsonify
from flask_cors import CORS
import sqlite3
import os
from datetime import datetime

app = Flask(__name__)
CORS(app)  # Enable CORS for Flutter app

DATABASE = 'contacts.db'

def get_db():
    """Get database connection"""
    db = sqlite3.connect(DATABASE)
    db.row_factory = sqlite3.Row
    return db

def init_db():
    """Initialize database with contacts table"""
    db = get_db()
    db.execute('''
        CREATE TABLE IF NOT EXISTS contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            imagePath TEXT NOT NULL
        )
    ''')
    db.commit()
    db.close()

@app.route('/api/contacts', methods=['GET'])
def get_contacts():
    """Get all contacts"""
    try:
        db = get_db()
        contacts = db.execute('SELECT * FROM contacts ORDER BY id DESC').fetchall()
        db.close()
        
        return jsonify({
            'success': True,
            'data': [dict(contact) for contact in contacts]
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/contacts/<int:contact_id>', methods=['GET'])
def get_contact(contact_id):
    """Get single contact by ID"""
    try:
        db = get_db()
        contact = db.execute('SELECT * FROM contacts WHERE id = ?', (contact_id,)).fetchone()
        db.close()
        
        if contact:
            return jsonify({
                'success': True,
                'data': dict(contact)
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Contact not found'
            }), 404
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/contacts', methods=['POST'])
def create_contact():
    """Create new contact"""
    try:
        data = request.get_json()
        
        if not data or 'name' not in data or 'phone' not in data:
            return jsonify({
                'success': False,
                'error': 'Name and phone are required'
            }), 400
        
        db = get_db()
        cursor = db.execute(
            'INSERT INTO contacts (name, phone, imagePath) VALUES (?, ?, ?)',
            (data['name'], data['phone'], data.get('imagePath', ''))
        )
        db.commit()
        contact_id = cursor.lastrowid
        db.close()
        
        return jsonify({
            'success': True,
            'data': {
                'id': contact_id,
                'name': data['name'],
                'phone': data['phone'],
                'imagePath': data.get('imagePath', '')
            }
        }), 201
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/contacts/<int:contact_id>', methods=['PUT'])
def update_contact(contact_id):
    """Update existing contact"""
    try:
        data = request.get_json()
        
        if not data or 'name' not in data or 'phone' not in data:
            return jsonify({
                'success': False,
                'error': 'Name and phone are required'
            }), 400
        
        db = get_db()
        cursor = db.execute(
            'UPDATE contacts SET name = ?, phone = ?, imagePath = ? WHERE id = ?',
            (data['name'], data['phone'], data.get('imagePath', ''), contact_id)
        )
        db.commit()
        
        if cursor.rowcount == 0:
            db.close()
            return jsonify({
                'success': False,
                'error': 'Contact not found'
            }), 404
        
        db.close()
        
        return jsonify({
            'success': True,
            'data': {
                'id': contact_id,
                'name': data['name'],
                'phone': data['phone'],
                'imagePath': data.get('imagePath', '')
            }
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/contacts/<int:contact_id>', methods=['DELETE'])
def delete_contact(contact_id):
    """Delete contact by ID"""
    try:
        db = get_db()
        cursor = db.execute('DELETE FROM contacts WHERE id = ?', (contact_id,))
        db.commit()
        
        if cursor.rowcount == 0:
            db.close()
            return jsonify({
                'success': False,
                'error': 'Contact not found'
            }), 404
        
        db.close()
        
        return jsonify({
            'success': True,
            'message': 'Contact deleted successfully'
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'success': True,
        'message': 'Server is running',
        'timestamp': datetime.now().isoformat()
    }), 200

if __name__ == '__main__':
    init_db()
    print("Starting Flask server on http://localhost:5000")
    print("API endpoints:")
    print("  GET    /api/health           - Health check")
    print("  GET    /api/contacts         - Get all contacts")
    print("  GET    /api/contacts/<id>    - Get single contact")
    print("  POST   /api/contacts         - Create contact")
    print("  PUT    /api/contacts/<id>    - Update contact")
    print("  DELETE /api/contacts/<id>    - Delete contact")
    app.run(host='0.0.0.0', port=5000, debug=True)
