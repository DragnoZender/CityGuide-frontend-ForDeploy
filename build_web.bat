@echo off
echo Building CityGuide for Web Production...
echo.
flutter build web --release
echo.
echo Build complete! Output is in build\web folder
echo To serve locally, run: python -m http.server 8080 -d build\web
pause
