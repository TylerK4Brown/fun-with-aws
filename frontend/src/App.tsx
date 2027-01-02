import { useEffect, useState } from 'react'
import './css/background.css'
import ApiDropdown from './components/ApiDropdown'
import Header from './components/Header'
import Toast from './components/Toast'
import { ec2Endpoints, lambdaEndpoints } from './constants/endpoints'
import { getResponseText, sendRequest } from './services/api'
import type { ApiEndpoint } from './types/api'

const TOAST_DURATION_MS = 10_000

function App() {
  const [toast, setToast] = useState<{ text: string; isError: boolean } | null>(
    null,
  )

  // The endpoint being called right now, or null when nothing is in progress.
  const [pendingEndpoint, setPendingEndpoint] = useState<ApiEndpoint | null>(
    null,
  )

  // Hide the toast after 10 seconds. A new toast restarts the timer.
  useEffect(() => {
    if (!toast) return
    const timer = setTimeout(() => setToast(null), TOAST_DURATION_MS)
    return () => clearTimeout(timer)
  }, [toast])

  // Runs when any Send button is clicked. Only POSTs include a message.
  async function handleSend(endpoint: ApiEndpoint, message?: string) {
    setPendingEndpoint(endpoint)
    try {
      // wrap message in braces to send it as an object (body becomes {message: '...'})
      const body = message === undefined ? undefined : { message }
      const data = await sendRequest(
        endpoint.endpointLink,
        endpoint.method,
        body,
      )
      setToast({ text: getResponseText(data), isError: false })
    } catch (error) {
      console.error(error)
      setToast({
        text: error instanceof Error ? error.message : String(error),
        isError: true,
      })
    } finally {
      // Clear the pending endpoint regardless of success or failure - buttons should no longer show as loading
      setPendingEndpoint(null)
    }
  }

  return (
    <div className="sanctuary-background">
      <div className="mx-auto max-w-4xl px-6 py-6">
        <Header />
        <main className="mt-12 grid items-start gap-6 md:grid-cols-2">
          <ApiDropdown
            title="Lambda"
            description="Serverless functions behind API Gateway."
            endpoints={lambdaEndpoints}
            pendingEndpoint={pendingEndpoint}
            onSend={handleSend}
          />
          <ApiDropdown
            title="EC2"
            description={`A FastAPI server running on an EC2 instance. \n \n Send buttons are disabled for the time being; EC2 is currently private and has no way to be accessed (until we set up a Load Balancer in front of it)`}
            endpoints={ec2Endpoints}
            pendingEndpoint={pendingEndpoint}
            onSend={handleSend}
          />
        </main>
        {toast && (
          <Toast
            text={toast.text}
            isError={toast.isError}
            onClose={() => setToast(null)}
          />
        )}
      </div>
    </div>
  )
}

export default App
