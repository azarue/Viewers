# Secopsys Viewer 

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

# URL
```
[[SCHEME]]://[[HOST]]/secopsys-viewer?StudyInstanceUIDs=[[STUDY_INSTANCE_ID]]&SeriesInstanceUIDs=[[SERIES_INSTANCE_ID]]&token=[[TOKEN]]
```

# Deployment
```
.\deploy.ps1
```