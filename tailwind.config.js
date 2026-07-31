/** @type {import('tailwindcss').Config} */
export default {
	content: ['./src/**/*.{html,js,svelte}'],
	theme: {
		extend: {
			colors: {
				felt: {
					50: '#f2f6f2',
					100: '#e1ebe1',
					200: '#c3d7c4',
					300: '#98ba9a',
					400: '#699871',
					500: '#487a52',
					600: '#356140',
					700: '#2c4e35',
					800: '#26402d',
					900: '#1f3526',
					950: '#0f1d15'
				},
				ivory: {
					50: '#fdfcfa',
					100: '#f8f5ee',
					200: '#f0ead9'
				},
				ink: {
					700: '#3a362e',
					800: '#2a2721',
					900: '#1b1915'
				},
				gold: {
					400: '#d8b25c',
					500: '#c49a3a',
					600: '#a67e2b'
				}
			},
			fontFamily: {
				display: ['"Fraunces"', 'serif'],
				sans: ['"Inter"', 'sans-serif'],
				mono: ['"IBM Plex Mono"', 'monospace']
			},
			boxShadow: {
				soft: '0 1px 2px rgba(27, 25, 21, 0.06), 0 8px 24px -8px rgba(27, 25, 21, 0.12)'
			}
		}
	},
	plugins: []
};
