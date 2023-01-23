using System;
using System.Net;
using System.Security.Claims;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Todo.Domain.Handlers;
using Todo.Domain.Infra.Contexts;
using Todo.Domain.Infra.Repositories;
using Todo.Domain.Repositories;

var builder = WebApplication.CreateBuilder(args);
var project = builder.Configuration["Firebase:ProjectId"];
var demo = string.IsNullOrWhiteSpace(project);
if (demo && !builder.Environment.IsDevelopment())
    throw new InvalidOperationException("Defina Firebase__ProjectId ou execute o perfil local.");

builder.Services.AddControllers();
builder.Services.AddProblemDetails();
builder.Services.AddDbContext<DataContext>(options => options.UseSqlite(
    builder.Configuration.GetConnectionString("Todo") ?? "Data Source=todo.db"));
builder.Services.AddScoped<ITarefaRepository, TodoRepository>();
builder.Services.AddScoped<TarefaHandler>();
builder.Services.AddCors(options => options.AddDefaultPolicy(policy =>
    policy.WithOrigins("http://localhost:4297", "http://localhost:8098",
                       "http://127.0.0.1:4297", "http://127.0.0.1:8098")
          .AllowAnyHeader().AllowAnyMethod()));

var auth = builder.Services.AddAuthentication("Bearer");
if (!demo)
{
    auth.AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;
        options.Authority = $"https://securetoken.google.com/{project}";
        options.Audience = project;
    });
}
builder.Services.AddAuthorizationBuilder().AddDefaultPolicy("Tarefas", policy =>
    policy.RequireAuthenticatedUser().RequireClaim("sub"));

var app = builder.Build();
using (var scope = app.Services.CreateScope())
    scope.ServiceProvider.GetRequiredService<DataContext>().Database.EnsureCreated();

app.UseExceptionHandler();
app.UseCors();
if (demo)
{
    app.Use(async (context, next) =>
    {
        if (context.Connection.RemoteIpAddress is not { } ip || !IPAddress.IsLoopback(ip))
        {
            context.Response.StatusCode = 403;
            return;
        }
        context.User = new ClaimsPrincipal(new ClaimsIdentity(
            [new Claim("sub", "demo-local")], "Demo"));
        await next();
    });
}
else
{
    app.UseAuthentication();
}
app.UseAuthorization();
app.MapGet("/health", () => new { status = "ok", demo });
app.MapControllers();
app.Run();
