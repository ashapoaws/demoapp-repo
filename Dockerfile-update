FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base
RUN apt-get update -y && apt-get upgrade -y
WORKDIR /app
EXPOSE 80

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
RUN apt-get update -y && apt-get upgrade -y
WORKDIR /src
COPY ["onepageapp.csproj", "."]
RUN dotnet restore "./onepageapp.csproj"
COPY . .
WORKDIR "/src/."
RUN dotnet build "onepageapp.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "onepageapp.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "onepageapp.dll"]