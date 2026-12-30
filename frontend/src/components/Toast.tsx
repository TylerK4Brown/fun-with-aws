interface ToastProps {
  text: string
  isError: boolean
  onClose: () => void
}

function Toast({ text, isError, onClose }: ToastProps) {
  return (
    // Sits below the dropdowns. Sticky keeps it on screen when that spot is out of view.
    <div className="sticky bottom-4 z-10 mx-auto mt-6 max-w-lg">
      <div
        role={isError ? 'alert' : 'status'}
        className={`alert flex items-start shadow-lg ${isError ? 'alert-error' : ''}`}
      >
        {/* Long replies scroll inside the toast instead of filling the screen. */}
        <p className="max-h-60 min-w-0 flex-1 overflow-y-auto text-left break-words whitespace-pre-wrap">
          {text}
        </p>
        <button
          type="button"
          className="btn btn-ghost btn-circle btn-xs"
          aria-label="Close"
          onClick={onClose}
        >
          ✕
        </button>
      </div>
    </div>
  )
}

export default Toast
