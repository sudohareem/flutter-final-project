$ErrorActionPreference = 'Stop'

# Create directories
$dirs = @(
    "lib/data/datasources/places",
    "lib/data/datasources/weather",
    "lib/data/models/places",
    "lib/data/models/weather",
    "lib/data/repositories",
    "lib/data/network",
    "lib/domain/entities/places",
    "lib/domain/entities/weather",
    "lib/domain/repositories",
    "lib/domain/usecases",
    "lib/presentation/screens",
    "lib/presentation/widgets",
    "lib/presentation/providers/places",
    "lib/presentation/providers/weather",
    "lib/presentation/theme",
    "lib/presentation/router"
)

foreach ($dir in $dirs) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

# Move files
Move-Item -Path "lib/features/places/data/datasources/*" -Destination "lib/data/datasources/places/" -Force
Move-Item -Path "lib/features/weather/data/datasources/*" -Destination "lib/data/datasources/weather/" -Force
Move-Item -Path "lib/features/places/data/models/*" -Destination "lib/data/models/places/" -Force
Move-Item -Path "lib/features/weather/data/models/*" -Destination "lib/data/models/weather/" -Force
Move-Item -Path "lib/features/places/data/repositories/*" -Destination "lib/data/repositories/" -Force
Move-Item -Path "lib/core/network/*" -Destination "lib/data/network/" -Force

Move-Item -Path "lib/features/places/domain/entities/*" -Destination "lib/domain/entities/places/" -Force
Move-Item -Path "lib/features/weather/domain/entities/*" -Destination "lib/domain/entities/weather/" -Force
Move-Item -Path "lib/features/places/domain/repositories/*" -Destination "lib/domain/repositories/" -Force
Move-Item -Path "lib/features/places/domain/usecases/*" -Destination "lib/domain/usecases/" -Force

Move-Item -Path "lib/features/places/presentation/screens/*" -Destination "lib/presentation/screens/" -Force
Move-Item -Path "lib/features/places/presentation/widgets/*" -Destination "lib/presentation/widgets/" -Force
Move-Item -Path "lib/features/places/presentation/providers/*" -Destination "lib/presentation/providers/places/" -Force
Move-Item -Path "lib/features/weather/presentation/providers/*" -Destination "lib/presentation/providers/weather/" -Force

Move-Item -Path "lib/core/theme/*" -Destination "lib/presentation/theme/" -Force
Move-Item -Path "lib/core/router/*" -Destination "lib/presentation/router/" -Force

# Delete old directories
Remove-Item -Path "lib/features" -Recurse -Force
Remove-Item -Path "lib/core" -Recurse -Force

Write-Host "Files moved successfully."

# Update imports in all Dart files
$files = Get-ChildItem -Path "lib" -Filter "*.dart" -Recurse

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw

    # Package imports replacements
    $content = $content -replace 'package:final_project/features/places/data/datasources', 'package:final_project/data/datasources/places'
    $content = $content -replace 'package:final_project/features/weather/data/datasources', 'package:final_project/data/datasources/weather'
    $content = $content -replace 'package:final_project/features/places/data/models', 'package:final_project/data/models/places'
    $content = $content -replace 'package:final_project/features/weather/data/models', 'package:final_project/data/models/weather'
    $content = $content -replace 'package:final_project/features/places/data/repositories', 'package:final_project/data/repositories'
    $content = $content -replace 'package:final_project/core/network', 'package:final_project/data/network'
    
    $content = $content -replace 'package:final_project/features/places/domain/entities', 'package:final_project/domain/entities/places'
    $content = $content -replace 'package:final_project/features/weather/domain/entities', 'package:final_project/domain/entities/weather'
    $content = $content -replace 'package:final_project/features/places/domain/repositories', 'package:final_project/domain/repositories'
    $content = $content -replace 'package:final_project/features/places/domain/usecases', 'package:final_project/domain/usecases'
    
    $content = $content -replace 'package:final_project/features/places/presentation/screens', 'package:final_project/presentation/screens'
    $content = $content -replace 'package:final_project/features/places/presentation/widgets', 'package:final_project/presentation/widgets'
    $content = $content -replace 'package:final_project/features/places/presentation/providers', 'package:final_project/presentation/providers/places'
    $content = $content -replace 'package:final_project/features/weather/presentation/providers', 'package:final_project/presentation/providers/weather'
    $content = $content -replace 'package:final_project/core/theme', 'package:final_project/presentation/theme'
    $content = $content -replace 'package:final_project/core/router', 'package:final_project/presentation/router'

    # Relative imports are tricky. The safest is to convert all relative imports inside `lib` to package imports.
    # We will let flutter analyze tell us what relative imports are broken and we can fix them.
    # Actually, let's blindly try to fix some common relative imports:
    $content = $content -replace "'../../domain/entities/place.dart'", "'package:final_project/domain/entities/places/place.dart'"
    $content = $content -replace "'../../domain/repositories/places_repository.dart'", "'package:final_project/domain/repositories/places_repository.dart'"
    $content = $content -replace "'../datasources/places_remote_data_source.dart'", "'package:final_project/data/datasources/places/places_remote_data_source.dart'"
    $content = $content -replace "'../datasources/places_local_data_source.dart'", "'package:final_project/data/datasources/places/places_local_data_source.dart'"
    $content = $content -replace "'../repositories/places_repository.dart'", "'package:final_project/domain/repositories/places_repository.dart'"
    $content = $content -replace "'../entities/place.dart'", "'package:final_project/domain/entities/places/place.dart'"
    $content = $content -replace "'places_provider.dart'", "'package:final_project/presentation/providers/places/places_provider.dart'"

    [IO.File]::WriteAllText($file.FullName, $content)
}

Write-Host "Imports updated."
