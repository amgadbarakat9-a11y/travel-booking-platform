using Microsoft.AspNetCore.Mvc;
using StackExchange.Redis;
[ApiController]
[Route("api/booking")]
public class BookingController : ControllerBase
{
private readonly BookingDbContext _db;
private readonly IConnectionMultiplexer _redis;
private readonly ILogger<BookingController> _logger;
public BookingController(
BookingDbContext db,
IConnectionMultiplexer redis,
ILogger<BookingController> logger)
{
_db = db;
_redis = redis;_logger = logger;
}
[HttpGet("{id}")]
public async Task<IActionResult> GetBooking(int id)
{
var cacheKey = $"booking:{id}";
var cache = _redis.GetDatabase();
var cached = await cache.StringGetAsync(cacheKey);
if (cached.HasValue)
{
_logger.LogInformation("Cache hit for booking {Id}",
id);
return
Ok(System.Text.Json.JsonSerializer.Deserialize<Booking>(cached));
}
var booking = await _db.Bookings.FindAsync(id);
if (booking == null) return NotFound();
await cache.StringSetAsync(
cacheKey,
System.Text.Json.JsonSerializer.Serialize(booking),
TimeSpan.FromMinutes(5));
return Ok(booking);
}
[HttpPost]
public async Task<IActionResult> CreateBooking([FromBody]
CreateBookingRequest request)
{
var booking = new Booking
{
FlightId
= request.FlightId,
UserId
= request.UserId,
CreatedAt
= DateTime.UtcNow,
Status
= "Pending"
};_db.Bookings.Add(booking);
await _db.SaveChangesAsync();
_logger.LogInformation("Booking created: {BookingId}",
booking.Id);
return CreatedAtAction(nameof(GetBooking), new { id =
booking.Id }, booking);
}
}