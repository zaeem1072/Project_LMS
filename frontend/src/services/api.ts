import axios from 'axios';

const createApiInstance = () => {
  const hostname = window.location.hostname;
  let baseURL = '';

  if (hostname.includes('.lvh.me')) {
    const subdomain = hostname.split('.')[0];
    baseURL = `http://${subdomain}.lvh.me:3000`;
  } else if (hostname === 'localhost' || hostname === '127.0.0.1') {
    baseURL = 'http://localhost:3000';
  }

  const api = axios.create({
    baseURL,
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  });

  api.interceptors.request.use((config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    
    const hostname = window.location.hostname;
    if (hostname.includes('.lvh.me')) {
      config.headers['X-Tenant-Subdomain'] = hostname.split('.')[0];
    } else if (hostname.includes('.lms.test')) {
      config.headers['X-Tenant-Subdomain'] = hostname.split('.')[0];
    }
    
    return config;
  });

  api.interceptors.response.use(
    (response) => response,
    (error) => {
      if (error.response?.status === 401) {
        const isAuthEndpoint = error.config?.url?.includes('/login') || 
                              error.config?.url?.includes('/signup') ||
                              error.config?.url?.includes('/users');
        
        if (!isAuthEndpoint) {
          localStorage.removeItem('token');
          localStorage.removeItem('isAuthenticated');
          localStorage.removeItem('userRole');
          window.location.href = '/login';
        }
      } else if (error.response?.status === 403) {
        const errorData = error.response.data;
        if (errorData?.error === 'Access Denied') {
          console.log('[SECURITY] Access denied - redirecting to correct university');
          
          localStorage.removeItem('token');
          localStorage.removeItem('isAuthenticated');
          localStorage.removeItem('userRole');
          
          alert(`Access Denied!\n\nYou belong to ${errorData.user_university} and cannot access ${errorData.current_university}.\n\nRedirecting to your university...`);
          
          if (errorData.redirect_url) {
            window.location.href = errorData.redirect_url;
          } else {
            window.location.href = '/login';
          }
        }
      }
      return Promise.reject(error);
    }
  );

  return api;
};

export const api = createApiInstance();

export const universityAPI = {
  getBySubdomain: async (subdomain: string) => {
    const response = await api.get(`/api/v1/universities/${subdomain}`);
    return response.data;
  },

  getAll: async () => {
    const response = await api.get('/api/v1/universities');
    return response.data;
  },
};

export default api;
