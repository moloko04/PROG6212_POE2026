# ==========================================
# 1. Build Stage
# ==========================================
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy the solution and project files first (Leverages Docker caching)
COPY ["RaceDay.sln", "./"]
COPY ["RaceDay.Web/RaceDay.Web.csproj", "RaceDay.Web/"]
COPY ["RaceDay.API/RaceDay.API.csproj", "RaceDay.API/"]
COPY ["RaceDay.API.Tests/RaceDay.API.Tests.csproj", "RaceDay.API.Tests/"]

# Restore packages for the whole solution
RUN dotnet restore "RaceDay.sln"

# Copy the rest of the files
COPY . .

# Build and publish ONLY the Web project
WORKDIR "/src/RaceDay.Web"
RUN dotnet build "RaceDay.Web.csproj" -c Release -o /app/build
RUN dotnet publish "RaceDay.Web.csproj" -c Release -o /app/publish /p:UseAppHost=false

# ==========================================
# 2. Runtime Stage
# ==========================================
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

# Expose ports
EXPOSE 8080
EXPOSE 8081

# Copy the published files from the build stage
COPY --from=build /app/publish .

# Set the entry point to run the Web app
ENTRYPOINT ["dotnet", "RaceDay.Web.dll"]