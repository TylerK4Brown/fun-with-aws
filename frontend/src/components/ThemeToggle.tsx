import { useLayoutEffect, useState } from 'react'

const STORAGE_KEY = 'sanctuary-theme'

// Use the saved choice if there is one, otherwise follow the OS setting.
function getInitialIsDark() {
  const saved = localStorage.getItem(STORAGE_KEY)
  return saved
    ? saved === 'dark'
    : window.matchMedia('(prefers-color-scheme: dark)').matches
}

function ThemeToggle() {
  const [isDark, setIsDark] = useState(getInitialIsDark)

  // A layout effect applies the theme before the first paint, avoiding a flash.
  useLayoutEffect(() => {
    document.documentElement.dataset.theme = isDark
      ? 'sanctuary-dark'
      : 'sanctuary-light'
  }, [isDark])

  function handleChange(checked: boolean) {
    setIsDark(checked)
    localStorage.setItem(STORAGE_KEY, checked ? 'dark' : 'light')
  }

  return (
    <label className="flex cursor-pointer items-center gap-2 text-sm">
      <input
        type="checkbox"
        className="toggle"
        checked={isDark}
        onChange={(event) => handleChange(event.target.checked)}
      />
      Dark mode
    </label>
  )
}

export default ThemeToggle
