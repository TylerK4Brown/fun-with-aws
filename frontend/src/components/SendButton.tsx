import type { ApiEndpoint } from '../types/api'

interface SendButtonProps {
  endpoint: ApiEndpoint
  /** The endpoint being called right now, or null if nothing is in progress. */
  pendingEndpoint: ApiEndpoint | null
  type: 'button' | 'submit'
  onClick?: () => void
}

function SendButton({
  endpoint,
  pendingEndpoint,
  type,
  onClick,
}: SendButtonProps) {
  return (
    <button
      type={type}
      className="btn btn-primary btn-sm w-14"
      aria-label={`Send ${endpoint.method} ${endpoint.path}`}
      disabled={pendingEndpoint !== null || endpoint.path.includes('health') || endpoint.path.includes('agent')}
      onClick={onClick}
    >
      {pendingEndpoint === endpoint ? (
        <span className="loading loading-spinner loading-xs text-base-content" />
      ) : (
        'Send'
      )}
    </button>
  )
}

export default SendButton
