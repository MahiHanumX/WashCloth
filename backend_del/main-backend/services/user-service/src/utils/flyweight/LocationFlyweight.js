class SharedLocationData {
    constructor(city, state, country) {
        this.city = city;
        this.state = state;
        this.country = country;
    }
}

class LocationFactory {
    constructor() {
        this.locations = {}; // Cache
    }

    getLocation(city, state, country) {
        const key = `${city}-${state}-${country}`;
        if (!this.locations[key]) {
            this.locations[key] = new SharedLocationData(city, state, country);
        }
        return this.locations[key];
    }

    getCount() {
        return Object.keys(this.locations).length;
    }
}

// Context
class AddressContext {
    constructor(street, zip, locationShared) {
        this.street = street;
        this.zip = zip;
        this.location = locationShared; // Reference to flyweight
    }

    getFullAddress() {
        return `${this.street}, ${this.location.city}, ${this.location.state} ${this.zip}, ${this.location.country}`;
    }
}

module.exports = { LocationFactory, AddressContext };
