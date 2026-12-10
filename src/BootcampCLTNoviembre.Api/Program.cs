using System.Text.Json.Serialization;
using BootcampCLTNoviembre.Api.Endpoints;
using BootcampCLTNoviembre.Api.ExceptionHandling;
using BootcampCLTNoviembre.Application;
using BootcampCLTNoviembre.Infrastructure;
using Scalar.AspNetCore;
using BootcampCLTNoviembre.Application.Products;

var builder = WebApplication.CreateBuilder(args);

builder.Services.ConfigureHttpJsonOptions(o => o.SerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddOpenApi();
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<GlobalExceptionHandler>();

var minimumStock = builder.Configuration.GetValue<int?>("ProductSettings:MinimumStock");

if (minimumStock is null or < 0)
    throw new InvalidOperationException(
        "ProductSettings:MinimumStock debe ser un entero mayor o igual a cero.");

builder.Services.AddSingleton(new ProductSettings(minimumStock.Value));
// Composition Root: Application (mediator, handlers, validadores) + Infrastructure (EF Core + PostgreSQL)
builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);


var app = builder.Build();

app.UseExceptionHandler();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.MapScalarApiReference();
}

app.MapProductsEndpoints();

app.Run();