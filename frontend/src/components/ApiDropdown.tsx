import { useState } from 'react'
import type { ApiEndpoint } from '../services/api'

interface ApiDropdownProps {
  /** Unique per dropdown: links the button to its menu. */
  id: string
  title: string
  description: string
  endpoints: ApiEndpoint[]
}

function ApiDropdown({ id, title, description, endpoints }: ApiDropdownProps) {
  const [selected, setSelected] = useState<ApiEndpoint | null>(null)
  const menuId = `${id}-menu`
  const anchorName = `--${id}-anchor`

  return (
    <section className="card bg-base-100 shadow-lg">
      <div className="card-body">
        <h2 className="card-title">{title}</h2>
        <p>{description}</p>

        {/* Inline styles are needed here: each menu is positioned by its own unique anchor name. */}
        <button
          type="button"
          className="btn btn-primary mt-4 w-full justify-between"
          popoverTarget={menuId}
          style={{ anchorName }}
        >
          {selected
            ? `${selected.method} ${selected.path}`
            : 'Choose an endpoint'}
          <span aria-hidden="true">▾</span>
        </button>

        <ul
          id={menuId}
          popover="auto"
          className="dropdown menu mt-1 w-72 rounded-box border border-base-300 bg-base-100 shadow-lg"
          style={{ positionAnchor: anchorName }}
        >
          {endpoints.map((endpoint) => (
            <li key={`${endpoint.method} ${endpoint.path}`}>
              <button
                type="button"
                className={endpoint === selected ? 'menu-active' : undefined}
                popoverTarget={menuId}
                popoverTargetAction="hide"
                onClick={() => setSelected(endpoint)}
              >
                <span className="badge badge-secondary badge-sm">
                  {endpoint.method}
                </span>
                <span>
                  <span className="block font-mono">{endpoint.path}</span>
                  <span className="block text-xs">{endpoint.description}</span>
                </span>
              </button>
            </li>
          ))}
        </ul>
      </div>
    </section>
  )
}

export default ApiDropdown
