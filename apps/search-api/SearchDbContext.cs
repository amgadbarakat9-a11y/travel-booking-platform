using Microsoft.EntityFrameworkCore;
public class SearchDbContext : DbContext
{
public SearchDbContext(DbContextOptions<SearchDbContext> options)
: base(options) { }
public DbSet<Flight> Flights { get; set; }
public DbSet<Hotel> Hotels { get; set; }
protected override void OnModelCreating(ModelBuilder modelBuilder)
{
modelBuilder.Entity<Flight>(
entity => {
entity.HasIndex(f => new { f.Origin, f.Destination, f.DepartureTime
})
.HasDatabaseName("IX_Flights_Search");
});
modelBuilder.Entity<Hotel>(
entity => {
entity.HasIndex(h => h.City)
.HasDatabaseName("IX_Hotels_City");
});
}
}