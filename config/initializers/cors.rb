Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
  origins 'http://localhost:*',
          'http://127.0.0.1:*',
          'http://comsats.lvh.me:*',
          'http://lums.lvh.me:*',
          'http://nust.lvh.me:*',
          'http://fast.lvh.me:*',
          /\Ahttp:\/\/.*\.lvh\.me(:\d+)?\z/,
          /\Ahttp:\/\/.*\.lms\.test(:\d+)?\z/

    resource '*',
             headers: :any,
             methods: %i[get post put patch delete options head],
             expose: [:Authorization],
             credentials: true
  end
end
