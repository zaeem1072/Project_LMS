import { api } from './api';

export const authService = {

  login: async (email: string, password: string) => {
    try {
      const response = await api.post('/login', {
        user: { email, password }
      });

      // console.log(response)

      const token = response.headers?.authorization?.replace('Bearer ', '') || '';

      if (response.data?.data?.email) {
        localStorage.setItem('isAuthenticated', 'true')
        localStorage.setItem('userRole', response.data.data.role || '')
        localStorage.setItem('token', token || '')
      }

      const { role, email: userEmail } = response.data.user;
      return { success: true, role, email: userEmail };

    } catch (error: any) {
      console.error('Login error:', error.response?.data || error.message);
      const errorMessage = error.response?.data?.error || 
                          error.response?.data?.errors || 
                          error.response?.data?.message ||
                          'Invalid email or password';
      
      return {
        success: false,
        error: Array.isArray(errorMessage) ? errorMessage.join(', ') : errorMessage
      };
    }
  },

  register: async (email: string, password: string, role: string) => {
    try {
      const response = await api.post('/signup', {
        user: { email, password, password_confirmation: password, role }
      });

      // console.log(response)
      // console.log(response.headers?.authorization)
      const token = response.headers?.authorization?.replace('Bearer ', '') || '';

      if (response.data?.data?.email) {
        localStorage.setItem('isAuthenticated', 'true')
        localStorage.setItem('userRole', response.data.data.role || '')
        localStorage.setItem('token', token || '')
      }

      return { success: true };
    } catch (error: any) {
      if (error.response?.status === 422) {
        return { success: false, errors: error.response.data?.errors || ['Registration failed'] };
      }
      return { success: false, errors: ['Registration failed. Please try again.'] };
    }
  },


  logout: async () => {
    try {
      await api.delete('/logout');

      localStorage.removeItem('isAuthenticated');
      localStorage.removeItem('userRole');
      localStorage.removeItem('token');
      console.log('Logout successful');

      return { success: true };
    } catch (error: any) {
      console.error('Logout error:', error.response?.data || error.message);
      if (error.response?.status === 204) {
        console.log('Logout successful (204 No Content)');
        return { success: true };
      }
      return { success: true };
    }
  }
};
