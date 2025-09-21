## Development
yarn install
yarn run dev:secopsys

# Clean build
Remove-Item -Recurse -Force node_modules
yarn cache clean
yarn install
yarn build

# Deploy
.\deploy.ps1