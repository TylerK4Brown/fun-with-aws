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
          This is how I&apos;m learning AWS for the SAA-C03 exam: building real
          APIs on Lambda and EC2, and giving them all one home.
        </p>
      </div>
    </header>
  )
}

export default Header
