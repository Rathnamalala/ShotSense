/** @type {import('tailwindcss').Config} */
const plugin = require('tailwindcss/plugin');
const rotateX = plugin(function ({ addUtilities }) {
    addUtilities({
        '.rotate-y-180': {
            transform: 'rotateY(180deg)',
        },
    });
});
module.exports = {
    content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
    darkMode: 'class',
    theme: {
        container: {
            center: true,
        },
        extend: {
            colors: {
                // Cricket-themed primary colors
                primary: {
                    DEFAULT: '#2d5a2d', // Cricket pitch green
                    light: '#4ade80',
                    dark: '#166534',
                    'dark-light': 'rgba(45,90,45,.15)',
                },
                secondary: {
                    DEFAULT: '#dc2626', // Cricket ball red
                    light: '#f87171',
                    dark: '#991b1b',
                    'dark-light': 'rgba(220,38,38,.15)',
                },
                // Cricket equipment colors
                cricket: {
                    primary: '#2d5a2d',
                    'primary-light': '#4ade80',
                    'primary-dark': '#166534',
                    secondary: '#dc2626',
                    'secondary-light': '#f87171',
                    'secondary-dark': '#991b1b',
                    accent: '#92400e', // Bat brown
                    'accent-light': '#d97706',
                    'accent-dark': '#78350f',
                    gold: '#fbbf24', // Trophy gold
                    pitch: '#16a34a', // Pitch green
                    ball: '#dc2626', // Ball red
                    stumps: '#eab308', // Stumps yellow
                },
                // Technique analysis colors
                excellent: {
                    DEFAULT: '#059669', // 80-100 score
                    light: '#d1fae5',
                    'dark-light': 'rgba(5,150,105,.15)',
                },
                good: {
                    DEFAULT: '#0ea5e9', // 60-79 score
                    light: '#e0f2fe',
                    'dark-light': 'rgba(14,165,233,.15)',
                },
                'needs-work': {
                    DEFAULT: '#eab308', // 40-59 score
                    light: '#fefce8',
                    'dark-light': 'rgba(234,179,8,.15)',
                },
                poor: {
                    DEFAULT: '#dc2626', // 0-39 score
                    light: '#fef2f2',
                    'dark-light': 'rgba(220,38,38,.15)',
                },
                success: {
                    DEFAULT: '#059669',
                    light: '#d1fae5',
                    'dark-light': 'rgba(5,150,105,.15)',
                },
                danger: {
                    DEFAULT: '#dc2626',
                    light: '#fef2f2',
                    'dark-light': 'rgba(220,38,38,.15)',
                },
                warning: {
                    DEFAULT: '#eab308',
                    light: '#fefce8',
                    'dark-light': 'rgba(234,179,8,.15)',
                },
                info: {
                    DEFAULT: '#0ea5e9',
                    light: '#e0f2fe',
                    'dark-light': 'rgba(14,165,233,.15)',
                },
                dark: {
                    DEFAULT: '#3b3f5c',
                    light: '#eaeaec',
                    'dark-light': 'rgba(59,63,92,.15)',
                },
                black: {
                    DEFAULT: '#0e1726',
                    light: '#e3e4eb',
                    'dark-light': 'rgba(14,23,38,.15)',
                },
                white: {
                    DEFAULT: '#ffffff',
                    light: '#e0e6ed',
                    dark: '#888ea8',
                },
            },
            fontFamily: {
                nunito: ['Nunito', 'sans-serif'],
                inter: ['Inter', 'sans-serif'],
                cricket: ['Inter', 'Nunito', 'sans-serif'],
            },
            spacing: {
                4.5: '18px',
                18: '4.5rem',
                88: '22rem',
                128: '32rem',
            },
            boxShadow: {
                '3xl': '0 2px 2px rgb(224 230 237 / 46%), 1px 6px 7px rgb(224 230 237 / 46%)',
            },
            typography: ({ theme }) => ({
                DEFAULT: {
                    css: {
                        '--tw-prose-invert-headings': theme('colors.white.dark'),
                        '--tw-prose-invert-links': theme('colors.white.dark'),
                        h1: { fontSize: '40px', marginBottom: '0.5rem', marginTop: 0 },
                        h2: { fontSize: '32px', marginBottom: '0.5rem', marginTop: 0 },
                        h3: { fontSize: '28px', marginBottom: '0.5rem', marginTop: 0 },
                        h4: { fontSize: '24px', marginBottom: '0.5rem', marginTop: 0 },
                        h5: { fontSize: '20px', marginBottom: '0.5rem', marginTop: 0 },
                        h6: { fontSize: '16px', marginBottom: '0.5rem', marginTop: 0 },
                        p: { marginBottom: '0.5rem' },
                        li: { margin: 0 },
                        img: { margin: 0 },
                    },
                },
            }),
        },
    },
    plugins: [
        require('@tailwindcss/forms')({
            strategy: 'class',
        }),
        require('@tailwindcss/typography'),
        rotateX,
    ],
};
