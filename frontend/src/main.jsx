import { createRoot } from 'react-dom/client';
import { createBrowserRouter, RouterProvider } from 'react-router-dom';
import { UnsavedChangesProvider } from './UnsavedChanges';
import { PortalDataProvider } from './PortalData';
import App from './App';
import { AuthProvider } from './auth';
import './index.css';
import './public.css';
import './theme.css';
import './workspace.css';

const router = createBrowserRouter([{
  path: '*',
  element: (
    <AuthProvider>
      <UnsavedChangesProvider>
        <PortalDataProvider>
          <App />
        </PortalDataProvider>
      </UnsavedChangesProvider>
    </AuthProvider>
  ),
}]);

createRoot(document.getElementById('root')).render(<RouterProvider router={router} />);
