import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider } from './presentation/context/AuthContext';
import LoginPage from './presentation/pages/LoginPage';
import DashboardPage from './presentation/pages/DashboardPage';
import CategoriesPage from './presentation/pages/CategoriesPage';
import ServicesPage from './presentation/pages/ServicesPage';
import AddCategoryPage from './presentation/pages/AddCategoryPage';
import AddServicePage from './presentation/pages/AddServicePage';
import ProtectedRoute from './presentation/components/ProtectedRoute';
import './index.css';

function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          {/* Protected Routes */}
          <Route element={<ProtectedRoute />}>
            <Route path="/dashboard" element={<DashboardPage />} />
            <Route path="/categories" element={<CategoriesPage />} />
            <Route path="/categories/add" element={<AddCategoryPage />} />
            <Route path="/services" element={<ServicesPage />} />
            <Route path="/services/add" element={<AddServicePage />} />
            {/* Admin only example */}
            <Route element={<ProtectedRoute allowedRoles={['ADMIN']} />}>
              {/* <Route path="/admin" element={<AdminPage />} /> */}
            </Route>
          </Route>

          <Route path="/" element={<Navigate to="/login" replace />} />
          <Route path="*" element={<Navigate to="/login" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}

export default App;
