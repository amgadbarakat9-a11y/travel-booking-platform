using Microsoft.AspNetCore.Mvc;
[ApiController]
[Route("api/search")]
public class SearchController : ControllerBase
{
private readonly IFlightSearchService _flightService;
private readonly IHotelSearchService _hotelService;
private readonly ILogger<SearchController> _logger;public SearchController(
IFlightSearchService flightService,
IHotelSearchService hotelService,
ILogger<SearchController> logger)
{
_flightService = flightService;
_hotelService = hotelService;
_logger
= logger;
}
01&passengers=2
[HttpGet("flights")]
public async Task<IActionResult> SearchFlights([FromQuery] FlightSearchRequest
request)
{
if (string.IsNullOrEmpty(request.Origin) ||
string.IsNullOrEmpty(request.Destination))
return BadRequest(new { error = "Origin and Destination are required"
});
if (request.DepartDate < DateTime.Today)
return BadRequest(new { error = "Departure date cannot be in the past"
});
if (request.Passengers < 1 || request.Passengers > 9)
return BadRequest(new { error = "Passengers must be between 1 and 9" });
_logger.LogInformation(
"Flight search: {Origin} → {Destination} on {Date} for {Pax} pax",
request.Origin, request.Destination,
request.DepartDate.ToString("yyyy-MM-dd"),
request.Passengers);
var flights = await _flightService.SearchFlightsAsync(request);
return Ok(new {
results = flights,
count
= flights.Count(),
searchedAt = DateTime.UtcNow
});
}
05&guests=2
[HttpGet("hotels")]
public async Task<IActionResult> SearchHotels([FromQuery] HotelSearchRequest
request)
{if (string.IsNullOrEmpty(request.City))
return BadRequest(new { error = "City is required" });
if (request.CheckOut <= request.CheckIn)
return BadRequest(new { error = "Check-out must be after check-in" });
var hotels = await _hotelService.SearchHotelsAsync(request);
var nights = (request.CheckOut - request.CheckIn).Days;
return Ok(new {
results = hotels.Select(h => new {
h.Id, h.Name, h.City, h.Address,
h.StarRating, h.RoomsAvailable,
pricePerNight = h.PricePerNight,
totalPrice
= h.PricePerNight * nights * request.Rooms,
nights
}),
count
= hotels.Count(),
searchedAt = DateTime.UtcNow
});
}
}