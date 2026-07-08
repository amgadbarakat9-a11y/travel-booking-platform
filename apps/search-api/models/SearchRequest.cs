public class FlightSearchRequest
{
public string Origin
{ get; set; } = string.Empty;
public string Destination { get; set; } = string.Empty;
public DateTime DepartDate { get; set; }
public DateTime? ReturnDate { get; set; } // nullable = one-way ‫أو‬ round-trip
public int Passengers { get; set; } = 1;
public string CabinClass { get; set; } = "Economy";
}
public class HotelSearchRequest
{
public string City
{ get; set; } = string.Empty;
public DateTime CheckIn { get; set; }
public DateTime CheckOut { get; set; }
public int Guests { get; set; } = 1;
public int Rooms
{ get; set; } = 1;
public decimal? MaxPricePerNight { get; set; }
}
public class Flight
{
public int
Id
{ get; set; }
public string
FlightNumber { get; set; } = string.Empty;
public string
Airline
{ get; set; } = string.Empty;
public string
Origin
{ get; set; } = string.Empty;
public string
Destination
{ get; set; } = string.Empty;
public DateTime DepartureTime { get; set; }
public DateTime ArrivalTime
{ get; set; }
public decimal Price
{ get; set; }
public int
SeatsAvailable { get; set; }
public string
CabinClass
{ get; set; } = string.Empty;
}
public class Hotel
{
public int
Id
{ get; set; }
public string Name
{ get; set; } = string.Empty;
public string City
{ get; set; } = string.Empty;
public string Address
{ get; set; } = string.Empty;
public decimal PricePerNight { get; set; }
public int
StarRating
{ get; set; }
public int
RoomsAvailable { get; set; }
public double Latitude
{ get; set; }
public double Longitude
{ get; set; }
}