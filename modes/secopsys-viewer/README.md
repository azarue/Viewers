# secopsys-viewer 
## Description 
Custom mode for Secopsys 
## Author 
ACSE Studio 
## License 
MIT
# Instructions
Run ```yarn build``` to make the project recognize the mode 

# Maintenance
```
Remove-Item -Recurse -Force node_modules
Remove-Item yarn.lock -ErrorAction SilentlyContinue
yarn install
yarn build
```