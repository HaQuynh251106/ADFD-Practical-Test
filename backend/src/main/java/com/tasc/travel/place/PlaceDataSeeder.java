package com.tasc.travel.place;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class PlaceDataSeeder {

    @Bean
    CommandLineRunner loadPlaces(PlaceRepository places) {
        return args -> places.saveAll(java.util.List.of(
                new Place("Hội An", "Quảng Nam, Việt Nam", 4.8,
                        "https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&w=900&q=80", 1),
                new Place("Sài Gòn", "Hồ Chí Minh, Việt Nam", 4.6,
                        "https://images.unsplash.com/photo-1583417319070-4a69db38a482?auto=format&fit=crop&w=900&q=80", 2),
                new Place("Cầu Rồng", "Đà Nẵng, Việt Nam", 4.7,
                        "https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&w=900&q=80", 3),
                new Place("Đà Lạt", "Lâm Đồng, Việt Nam", 4.9,
                        "https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=900&q=80", 4),
                new Place("Vịnh Hạ Long", "Quảng Ninh, Việt Nam", 4.8,
                        "https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=900&q=80", 5),
                new Place("Phú Quốc", "Kiên Giang, Việt Nam", 4.7,
                        "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80", 6)
        ));
    }
}
