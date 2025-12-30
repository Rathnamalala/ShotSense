import React from 'react';
import ReactDOM from 'react-dom/client'

// Tailwind css
import './tailwind.css';

// Mobile styles
import './styles/mobile.css';

// App component with routing
import App from './App';

ReactDOM.createRoot(document.getElementById('root') as HTMLElement).render(
    <React.StrictMode>
        <App />
    </React.StrictMode>
);

