import type { ApiEndpoint } from '../types/api'
import { sendRequest } from '../services/api'
import PostForm from './PostForm'

interface ApiDropdownProps {
  title: string
  description: string
  endpoints: ApiEndpoint[]
}

function handleSend(endpoint: ApiEndpoint) {
  console.log(`Sending request to ${endpoint.method} ${endpoint.path}`)
  if (endpoint.endpointLink) {
      sendRequest(endpoint.endpointLink, endpoint.method)
    }
  }

function ApiDropdown({ title, description, endpoints }: ApiDropdownProps) {
  return (
    <details className="collapse collapse-arrow bg-base-100 shadow-lg">
      <summary className="collapse-title">
        <h2 className="text-lg font-semibold">{title}</h2>
        <p className="text-sm">{description}</p>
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
              {/* Disabled until the API calls in services/api.ts are wired up. */}
              {endpoint.method !== 'POST' && (
                <button
                  type="button"
                  className="btn btn-primary btn-sm"
                  onClick={() => handleSend(endpoint)}
                  aria-label={`Send ${endpoint.method} ${endpoint.path}`}
                  disabled={false}
                >
                  Send
                </button>
              )}
            </div>
            {endpoint.method === 'POST' && <PostForm endpoint={endpoint} />}
          </li>
        ))}
      </ul>
    </details>
  )
}

export default ApiDropdown
