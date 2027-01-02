import type { ApiEndpoint } from '../types/api'
import PostForm from './PostForm'
import SendButton from './SendButton'

interface ApiDropdownProps {
  title: string
  description: string
  endpoints: ApiEndpoint[]
  pendingEndpoint: ApiEndpoint | null
  onSend: (endpoint: ApiEndpoint, message?: string) => void
}

function ApiDropdown({
  title,
  description,
  endpoints,
  pendingEndpoint,
  onSend,
}: ApiDropdownProps) {
  return (
    <details className="collapse collapse-arrow bg-base-100 shadow-lg">
      <summary className="collapse-title">
        <h2 className="text-lg font-semibold">{title}</h2>
        <p className="text-sm whitespace-pre-line">{description}</p>
      </summary>

      <ul className="collapse-content">
        {endpoints.map((endpoint) => (
          <li
            key={`${endpoint.method} ${endpoint.path}`}
            className="border-t border-base-300 py-3"
          >
            <div className="flex items-center gap-3">
              <span className="badge badge-secondary badge-sm w-14">
                {endpoint.method}
              </span>
              <div className="min-w-0 flex-1">
                <p className="font-mono text-sm break-words">{endpoint.path}</p>
                <p className="text-xs">{endpoint.description}</p>
              </div>
              {endpoint.method !== 'POST' && (
                <SendButton
                  type="button"
                  endpoint={endpoint}
                  pendingEndpoint={pendingEndpoint}
                  onClick={() => onSend(endpoint)}
                />
              )}
            </div>
            {endpoint.method === 'POST' && (
              <PostForm
                endpoint={endpoint}
                pendingEndpoint={pendingEndpoint}
                onSend={onSend}
              />
            )}
          </li>
        ))}
      </ul>
    </details>
  )
}

export default ApiDropdown
