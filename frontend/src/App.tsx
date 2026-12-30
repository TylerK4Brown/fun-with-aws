import './css/background.css'
import ApiDropdown from './components/ApiDropdown'
import Header from './components/Header'
import { ec2Endpoints, lambdaEndpoints } from './constants/endpoints'

function App() {
  return (
    <div className="sanctuary-background">
      <div className="mx-auto max-w-4xl px-6 py-6">
        <Header />
        <main className="mt-12 grid items-start gap-6 md:grid-cols-2">
          <ApiDropdown
            title="Lambda"
            description="Serverless functions behind API Gateway."
            endpoints={lambdaEndpoints}
          />
          <ApiDropdown
            title="EC2"
            description="A FastAPI server running on an EC2 instance."
            endpoints={ec2Endpoints}
          />
        </main>
      </div>
    </div>
  )
}

export default App
