module weather_add::WeatherData {
    use aptos_framework::signer;
    use aptos_framework::timestamp;

    /// Error codes
    const E_NOT_AUTHORIZED: u64 = 1;
    const E_WEATHER_DATA_NOT_FOUND: u64 = 2;

    /// Struct representing weather data for insurance contracts
    struct WeatherInfo has store, key {
        temperature: u64,        // Temperature in Celsius * 100 (to avoid decimals)
        humidity: u64,          // Humidity percentage
        rainfall: u64,          // Rainfall in mm * 100
        wind_speed: u64,        // Wind speed in km/h * 100
        last_updated: u64,      // Timestamp of last update
        oracle_address: address, // Address authorized to update data
    }

    /// Function to initialize weather data oracle (only callable once per account)
    public fun initialize_weather_oracle(
        oracle: &signer, 
        initial_temp: u64, 
        initial_humidity: u64,
        initial_rainfall: u64,
        initial_wind_speed: u64
    ) {
        let oracle_addr = signer::address_of(oracle);
        let weather_data = WeatherInfo {
            temperature: initial_temp,
            humidity: initial_humidity,
            rainfall: initial_rainfall,
            wind_speed: initial_wind_speed,
            last_updated: timestamp::now_seconds(),
            oracle_address: oracle_addr,
        };
        move_to(oracle, weather_data);
    }

    /// Function to update weather data (only callable by authorized oracle)
    public fun update_weather_data(
        oracle: &signer,
        oracle_address: address,
        new_temp: u64,
        new_humidity: u64,
        new_rainfall: u64,
        new_wind_speed: u64
    ) acquires WeatherInfo {
        let caller_addr = signer::address_of(oracle);
        let weather_data = borrow_global_mut<WeatherInfo>(oracle_address);
        
        // Ensure only authorized oracle can update
        assert!(weather_data.oracle_address == caller_addr, E_NOT_AUTHORIZED);
        
        // Update weather parameters
        weather_data.temperature = new_temp;
        weather_data.humidity = new_humidity;
        weather_data.rainfall = new_rainfall;
        weather_data.wind_speed = new_wind_speed;
        weather_data.last_updated = timestamp::now_seconds();
    }
}