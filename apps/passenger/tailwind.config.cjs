/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        navy: {
          900: 'var(--rf-primary, #10243A)',
          800: 'var(--rf-secondary, #173D59)',
        },
        orange: {
          500: 'var(--rf-accent, #F28C38)',
          600: '#DF7A26',
        },
        surface: {
          bg: 'var(--rf-surface-bg, #F5F7FA)',
          card: '#FFFFFF',
        },
        ink: {
          primary: '#10243A',
          secondary: '#738092',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', '-apple-system', 'sans-serif'],
      },
      borderRadius: {
        card: '18px',
        pill: '9999px',
      },
      boxShadow: {
        soft: '0 8px 28px -6px rgba(16, 36, 58, 0.08)',
        cta: '0 10px 24px -6px rgba(242, 140, 56, 0.42)',
      },
    },
  },
  plugins: [],
};
