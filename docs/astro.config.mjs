// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { sidebar } from './sidebar.mjs';

// https://astro.build/config
export default defineConfig({
	integrations: [
		starlight({
			title: 'dvs docs',
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/A2-ai/dvs2' }],
			customCss: ['./src/styles/custom.css'],
			sidebar,
		}),
	],
});
