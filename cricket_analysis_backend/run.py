#!/usr/bin/env python3
"""
Cricket Analysis Backend Application Entry Point
"""

import os
import logging
from dotenv import load_dotenv
from app import create_app

load_dotenv()

app = create_app()

if __name__ == '__main__':
    debug_mode = os.getenv('DEBUG', 'False').lower() == 'true'
    host = os.getenv('FLASK_HOST', '0.0.0.0')
    port = int(os.getenv('FLASK_PORT', 5000))
    
    logging.basicConfig(
        level=logging.INFO if not debug_mode else logging.DEBUG,
        format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
    )
    
    # List all registered routes for debugging
    with app.app_context():
        print("Registered routes:")
        for rule in app.url_map.iter_rules():
            print(f"  {rule.endpoint}: {rule.rule} [{', '.join(rule.methods)}]")
    
    print(f"Starting Cricket Analysis Backend...")
    print(f"Debug mode: {debug_mode}")
    print(f"Running on http://{host}:{port}")
    
    app.run(
        debug=debug_mode,
        host=host,
        port=port,
        use_reloader=debug_mode,
        threaded=True  # Enable threading for concurrent requests
    )