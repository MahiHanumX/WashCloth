/** @type {import('tailwindcss').Config} */
export default {
    content: [
        "./index.html",
        "./src/**/*.{js,ts,jsx,tsx}",
    ],
    theme: {
        extend: {
            colors: {
                primary: "var(--primary)",
                "primary-hover": "var(--primary-hover)",
                secondary: "var(--secondary)",
                background: "var(--background)",
                surface: "var(--surface)",
                "surface-hover": "var(--surface-hover)",
                text: "var(--text)",
                "text-muted": "var(--text-muted)",
                error: "var(--error)",
                success: "var(--success)",
                border: "var(--border)",
                glass: "var(--glass)",
                "glass-border": "var(--glass-border)",
                "white-sub": "rgba(255, 255, 255, 0.9)",
                "overlay": "rgba(0, 0, 0, 0.3)",
            },
        },
    },
    plugins: [],
}
