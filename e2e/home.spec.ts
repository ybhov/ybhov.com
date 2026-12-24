import { expect, test } from '@playwright/test'

test.beforeEach(async ({ page }) => {
  await page.goto('/')
})

test('introduces Ian', async ({ page }) => {
  await expect(page.getByRole('heading', { level: 1, name: 'Ian Hovde' })).toBeVisible()
  await expect(page.getByAltText('Ian mid-swing on a golf course')).toBeVisible()
})

test('lists every job', async ({ page }) => {
  await expect(page.getByRole('listitem')).toHaveCount(5)
  await expect(page.getByRole('listitem').first()).toContainText('Software Engineer Team Lead')
  await expect(page.getByRole('listitem').first()).toContainText('Sharpen, June 2024 – Current')
})

test('links to social profiles', async ({ page }) => {
  for (const [name, url] of [
    ['GitHub', 'https://github.com/ybhov'],
    ['LinkedIn', 'https://linkedin.com/in/ianhovde'],
    ['X', 'https://twitter.com/ybhov19']
  ]) {
    await expect(page.getByRole('link', { name, exact: true })).toHaveAttribute('href', url)
  }
})

test('does not scroll sideways', async ({ page }) => {
  const overflow = await page.evaluate(
    () => document.documentElement.scrollWidth - document.documentElement.clientWidth
  )
  expect(overflow).toBe(0)
})
