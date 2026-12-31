import '../css/header.css'
import ThemeToggle from './ThemeToggle'

function Header() {
  return (
    <header>
      <div className="flex justify-end">
        <ThemeToggle />
      </div>
      <div className="mt-12 text-center">
        <h1 className="sanctuary-title pb-2 text-5xl font-bold sm:text-6xl">
          API Sanctuary
        </h1>
        <p className="mx-auto mt-4 max-w-xl text-lg">
          Check out some of these fun little APIs I've created on Lambda and EC2!
        </p>
        <p className="mx-auto mt-4 max-w-xl text-sm">
          Each dropdown allows you to interact with a different API and see its response in real-time via a toast notification.
        </p>
      </div>
    </header>
  )
}

export default Header
