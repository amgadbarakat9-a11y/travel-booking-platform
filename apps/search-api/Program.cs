using Azure.Identity;
using Microsoft.EntityFrameworkCore;
using StackExchange.Redis;
var builder = WebApplication.CreateBuilder(args);
var credential = new DefaultAzureCredential();
builder.Services.AddDbContext<SearchDbContext>(options => {
var connectionString = builder.Configuration
.GetConnectionString("DefaultConnection");
options.UseSqlServer(connectionString, sqlOptions => {
sqlOptions.EnableRetryOnFailure(
maxRetryCount: 3,
maxRetryDelay: TimeSpan.FromSeconds(30),
errorNumbersToAdd: null);
});
});
builder.Services.AddSingleton<IConnectionMultiplexer>(sp => {
var redisConnectionString = builder.Configuration
.GetConnectionString("Redis");var config = ConfigurationOptions.Parse(redisConnectionString);
config.AbortOnConnectFail = false;
config.ConnectRetry = 3;
config.ReconnectRetryPolicy = new ExponentialRetry(5000);
return ConnectionMultiplexer.Connect(config);
});
builder.Services.AddScoped<IFlightSearchService, FlightSearchService>();
builder.Services.AddScoped<IHotelSearchService, HotelSearchService>();
builder.Services.AddHealthChecks()
.AddSqlServer(
connectionString:
builder.Configuration.GetConnectionString("DefaultConnection"),
name: "sql",
tags: new[] { "db", "sql" })
.AddRedis(
redisConnectionString: builder.Configuration.GetConnectionString("Redis"),
name: "redis",
tags: new[] { "cache", "redis" });
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c => {
c.SwaggerDoc("v1", new() { Title = "Search API", Version = "v1" });
});
builder.Services.AddCors(options => {
options.AddPolicy("AllowFrontend", policy => {
policy.WithOrigins(
"https://travel-dev.local",
"http://localhost:4200" // Angular dev server
)
.AllowAnyHeader().AllowAnyMethod();
});
});
var app = builder.Build();
if (app.Environment.IsDevelopment())
{
app.UseSwagger();
app.UseSwaggerUI();
}
app.UseHttpsRedirection();
app.UseCors("AllowFrontend");
app.UseAuthorization();
app.MapControllers();
app.MapHealthChecks("/health");
app.MapHealthChecks("/health/detail", new() {
ResponseWriter = async (context, report) => {
context.Response.ContentType = "application/json";
var result = new {
status = report.Status.ToString(),
checks = report.Entries.Select(e => new {
name = e.Key,
status = e.Value.Status.ToString(),
duration = e.Value.Duration.TotalMilliseconds
})
};
await context.Response.WriteAsJsonAsync(result);
}
});
app.Run();