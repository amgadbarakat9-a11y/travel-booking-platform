public interface IFlightSearchService
{
Task<IEnumerable<Flight>> SearchFlightsAsync(FlightSearchRequest request);
}
public interface IHotelSearchService
{
Task<IEnumerable<Hotel>> SearchHotelsAsync(HotelSearchRequest request);
}
public class FlightSearchService : IFlightSearchService
{
private readonly SearchDbContext _db;
private readonly IConnectionMultiplexer _redis;
private readonly ILogger<FlightSearchService> _logger;
public FlightSearchService(
SearchDbContext db,
IConnectionMultiplexer redis,
ILogger<FlightSearchService> logger)
{
_db
= db;
_redis = redis;
_logger = logger;
}
public async Task<IEnumerable<Flight>> SearchFlightsAsync(FlightSearchRequest
req)
{
var cacheKey =
$"flights:{req.Origin}:{req.Destination}:{req.DepartDate:yyyyMMdd}:{req.CabinClass}";
var cache = _redis.GetDatabase();
try
{
var cached = await cache.StringGetAsync(cacheKey);
if (cached.HasValue)
{
_logger.LogInformation("Cache HIT: {Key}", cacheKey);
return System.Text.Json.JsonSerializer.Deserialize<IEnumerable<Flight>>(cached!) ?? [];
}
}
catch (RedisException ex)
{
_logger.LogWarning(ex, "Redis unavailable, falling back to DB");
}
_logger.LogInformation("Cache MISS: {Key} — querying DB", cacheKey);
var flights = await _db.Flights
.Where(f =>
f.Origin
== req.Origin &&
f.Destination
== req.Destination &&
f.DepartureTime.Date == req.DepartDate.Date &&
f.CabinClass
== req.CabinClass &&
f.SeatsAvailable >= req.Passengers)
.OrderBy(f => f.Price)
.Take(50)
.AsNoTracking()
.ToListAsync();
if (flights.Any())
{
try
{
var serialized = System.Text.Json.JsonSerializer.Serialize(flights);
await cache.StringSetAsync(
cacheKey,
serialized,
TimeSpan.FromSeconds(60));
}
catch (RedisException ex)
{
_logger.LogWarning(ex, "Failed to cache results");
}
}
return flights;
}
}public class HotelSearchService : IHotelSearchService
{
private readonly SearchDbContext _db;
private readonly IConnectionMultiplexer _redis;
private readonly ILogger<HotelSearchService> _logger;
public HotelSearchService(
SearchDbContext db,
IConnectionMultiplexer redis,
ILogger<HotelSearchService> logger)
{
_db
= db;
_redis = redis;
_logger = logger;
}
public async Task<IEnumerable<Hotel>> SearchHotelsAsync(HotelSearchRequest req)
{
var cacheKey =
$"hotels:{req.City}:{req.CheckIn:yyyyMMdd}:{req.CheckOut:yyyyMMdd}:{req.Rooms}";
var cache = _redis.GetDatabase();
try
{
var cached = await cache.StringGetAsync(cacheKey);
if (cached.HasValue)
{
_logger.LogInformation("Cache HIT: {Key}", cacheKey);
return System.Text.Json.JsonSerializer
.Deserialize<IEnumerable<Hotel>>(cached!) ?? [];
}
}
catch (RedisException ex)
{
_logger.LogWarning(ex, "Redis unavailable");
}
var query = _db.Hotels
.Where(h => h.City == req.City && h.RoomsAvailable >= req.Rooms);
if (req.MaxPricePerNight.HasValue)
query = query.Where(h => h.PricePerNight <= req.MaxPricePerNight.Value);
var hotels = await query
.OrderBy(h => h.PricePerNight)
.Take(20)
.AsNoTracking().ToListAsync();
if (hotels.Any())
{
try
{
await cache.StringSetAsync(
cacheKey,
System.Text.Json.JsonSerializer.Serialize(hotels),
TimeSpan.FromMinutes(5));
}
catch (RedisException ex)
{
_logger.LogWarning(ex, "Failed to cache hotel results");
}
}
return hotels;
}
}