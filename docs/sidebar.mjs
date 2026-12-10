// The sidebar of the dvs docs. It is in its own file so that another docs
// site can import it when it embeds these pages.
export const sidebar = [
	{
		"label": "Introduction",
		"items": [
			{
				"label": "Installation",
				"slug": "intro/installation"
			},
			{
				"label": "Getting started",
				"slug": "intro/getting-started"
			},
			{
				"label": "How dvs works",
				"slug": "intro/how-it-works"
			}
		]
	},
	{
		"label": "Guides",
		"items": [
			{
				"label": "Using a dvs server",
				"slug": "guides/server"
			},
			{
				"label": "Handling local changes",
				"slug": "guides/local-changes"
			}
		]
	},
	{
		"label": "Commands",
		"items": [
			{
				"label": "Overview and global options",
				"slug": "commands"
			},
			{
				"label": "dvs init",
				"slug": "commands/init"
			},
			{
				"label": "dvs attach",
				"slug": "commands/attach"
			},
			{
				"label": "dvs add",
				"slug": "commands/add"
			},
			{
				"label": "dvs status",
				"slug": "commands/status"
			},
			{
				"label": "dvs get",
				"slug": "commands/get"
			},
			{
				"label": "dvs history",
				"slug": "commands/history"
			},
			{
				"label": "dvs fetch",
				"slug": "commands/fetch"
			},
			{
				"label": "dvs info",
				"slug": "commands/info"
			},
			{
				"label": "dvs availability",
				"slug": "commands/availability"
			},
			{
				"label": "dvs login & dvs logout",
				"slug": "commands/login"
			}
		]
	},
	{
		"label": "Reference",
		"items": [
			{
				"label": "Configuration",
				"slug": "reference/configuration"
			},
			{
				"label": "JSON output",
				"slug": "reference/json-output"
			}
		]
	}
];
