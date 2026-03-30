-- =============================================
-- PortfolioProject(DA) - SQL Data Analysis Examples
-- Author: Abdelrahman Abushamaleh
-- Purpose: Showcase SQL skills for data analysis
-- =============================================

USE [PortfolioProject(DA)];
GO

-- =========================================================
-- SECTION 1: Basic CovidDeaths Queries
-- Examples of simple SELECTs and calculations
-- =========================================================

 SELECT * FROM CovidDeaths;

-- Example: Death percentage per country (Saudi Arabia)
 SELECT Location, date, total_cases, total_deaths, 
        (total_deaths/total_cases)*100 AS DeathPercentage
 FROM CovidDeaths
 WHERE Location LIKE '%saudi%'
 ORDER BY Location, date;

-- Example: Infection percentage per country
 SELECT Location, date, population, total_cases, 
        (total_cases/population)*100 AS InfectionPercentage
 FROM CovidDeaths
 WHERE Location LIKE '%saudi%'
 ORDER BY Location, date;

-- Example: Highest infection percentage per location
 SELECT Location, population, MAX(total_cases) AS MaxCases, 
        MAX((total_cases/population)*100) AS HighestInfectionPercentage
 FROM CovidDeaths
 GROUP BY Location, population
 ORDER BY HighestInfectionPercentage DESC;

-- =========================================================
-- SECTION 2: Aggregations and Grouping
-- Examples using GROUP BY and MAX/SUM
-- =========================================================

-- Max total deaths per location (continent not null)
 SELECT Location, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
 FROM CovidDeaths
 WHERE continent IS NOT NULL
 GROUP BY Location
 ORDER BY TotalDeathCount DESC;

-- Max total deaths per continent
 SELECT continent, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
 FROM CovidDeaths
 WHERE continent IS NOT NULL
 GROUP BY continent
 ORDER BY TotalDeathCount DESC;

-- Max total deaths where continent is null
 SELECT Location, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
 FROM CovidDeaths
 WHERE continent IS NULL
 GROUP BY Location
 ORDER BY TotalDeathCount DESC;

-- Daily aggregated cases and deaths with death percentage
 SELECT date, SUM(new_cases) AS TotalCases, 
        SUM(CAST(new_deaths AS INT)) AS TotalDeaths, 
        SUM(CAST(new_deaths AS INT))/SUM(new_cases)*100 AS DeathPercentage
 FROM CovidDeaths
 WHERE continent IS NOT NULL
 GROUP BY date
 ORDER BY date;

-- =========================================================
-- SECTION 3: Joining Tables
-- Examples of joining CovidDeaths and CovidVaccinations
-- =========================================================

-- Join deaths and vaccinations
 SELECT *
 FROM CovidDeaths dea
 JOIN CovidVaccinations vac
   ON dea.location = vac.location
   AND dea.date = vac.date;

-- Select specific columns with join
 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
 FROM CovidDeaths dea
 JOIN CovidVaccinations vac
   ON dea.location = vac.location
   AND dea.date = vac.date
 WHERE dea.continent IS NOT NULL
 ORDER BY dea.location, dea.date;

-- =========================================================
-- SECTION 4: Window Functions
-- Example: cumulative (rolling) vaccinations per location
-- =========================================================

-- Using window function directly
 SELECT 
     dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
     SUM(CONVERT(INT, vac.new_vaccinations)) 
         OVER (PARTITION BY dea.location 
               ORDER BY CAST(dea.date AS DATE) 
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RollingVaccinations
 FROM CovidDeaths dea
 JOIN CovidVaccinations vac
   ON dea.location = vac.location
   AND dea.date = vac.date
 WHERE dea.continent IS NOT NULL
 ORDER BY dea.location, dea.date;

-- =========================================================
-- SECTION 5: CTE Example
-- Using Common Table Expressions to calculate rolling vaccinations
-- =========================================================

 WITH PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingVaccinations) AS
 (
   SELECT 
       dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
       SUM(CONVERT(INT, vac.new_vaccinations)) 
           OVER (PARTITION BY dea.location 
                 ORDER BY CAST(dea.date AS DATE)
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RollingVaccinations
   FROM CovidDeaths dea
   JOIN CovidVaccinations vac
       ON dea.location = vac.location
       AND dea.date = vac.date
   WHERE dea.continent IS NOT NULL
 )
 SELECT *, (RollingVaccinations/Population)*100 AS RollingVacPercentage
 FROM PopvsVac;

-- =========================================================
-- SECTION 6: Views
-- Create a view to showcase cumulative vaccination calculation
-- =========================================================

CREATE VIEW PercentPopulationVaccinated AS
SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CONVERT(INT, vac.new_vaccinations)) 
        OVER (PARTITION BY dea.location 
              ORDER BY CAST(dea.date AS DATE)
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RollingVaccinations
FROM CovidDeaths dea
JOIN CovidVaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

-- Example: use the view to calculate vaccination percentage
 SELECT *, (RollingVaccinations/Population)*100 AS RollingVacPercentage
 FROM PercentPopulationVaccinated
 ORDER BY location, date;