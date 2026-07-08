using Azure.Identity;
using Azure.Security.KeyVault.Secrets;
using Microsoft.EntityFrameworkCore;
using StackExchange.Redis;
var builder = WebApplication.CreateBuilder(args);
var credential = new DefaultAzureCredential();
builder.Services.AddDbContext<BookingDbContext>(options => {
var connectionString = builder.Configuration
.GetConnectionString("DefaultConnection");
options.UseSqlServer(connectionString);
});
builder.Services.AddSingleton<IConnectionMultiplexer>(sp => {
var redisConnectionString = builder.Configuration
.GetConnectionString("Redis");
return ConnectionMultiplexer.Connect(redisConnectionString);
});
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddHealthChecks()
.AddSqlServer(builder.Configuration.GetConnectionString("DefaultConnectio
n"))
.AddRedis(builder.Configuration.GetConnectionString("Redis"));
var app = builder.Build();
app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();
app.MapHealthChecks("/health");
app.Run();