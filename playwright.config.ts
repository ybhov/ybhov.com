import { defineConfig, devices } from '@playwright/test'

const baseURL = 'http://localhost:4173'

// Runs against the production build, so run `bun run build` first.
export default defineConfig({
  testDir: './e2e',
  forbidOnly: !!process.env.CI,
  use: { baseURL },
  projects: [
    { name: 'desktop', use: { ...devices['Desktop Chrome'] } },
    { name: 'mobile', use: { ...devices['Pixel 7'] } }
  ],
  webServer: {
    command: 'bun run preview --port 4173 --strictPort',
    url: baseURL,
    reuseExistingServer: !process.env.CI
  }
})
