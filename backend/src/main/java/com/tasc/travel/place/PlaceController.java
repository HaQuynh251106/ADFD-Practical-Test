package com.tasc.travel.place;

import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/places")
public class PlaceController {

    private final PlaceRepository placeRepository;

    public PlaceController(PlaceRepository placeRepository) {
        this.placeRepository = placeRepository;
    }

    // Assignment endpoint: GET /api/places/getAllPlace
    @GetMapping("/getAllPlace")
    public List<Place> getAllPlace() {
        return placeRepository.findAllByOrderByDisplayOrderAsc();
    }
}
