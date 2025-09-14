# OHIF Viewer Development Guide for AI Agents

## Project Architecture

This is OHIF (Open Health Imaging Foundation) - a zero-footprint medical imaging viewer built as a modular React PWA with an extension-based architecture.

### Monorepo Structure
- **`platform/`**: Core framework components
  - `platform/app/`: Main PWA application entry point
  - `platform/core/`: Framework services, managers, and utilities (view-agnostic)  
  - `platform/ui/`: Reusable React components
  - `platform/i18n/`: Internationalization
- **`extensions/`**: Feature modules providing viewers, tools, data sources, panels
- **`modes/`**: Workflow configurations combining extensions for specific use cases
- **`addOns/`**: External third-party integrations

### Extension System

Extensions are the core architectural pattern - everything is built as extensions:

```typescript
// Extension structure in extensions/*/src/index.ts
export default {
  id: '@ohif/extension-name',
  getModules: () => ({
    // Module types: viewportModule, panelModule, sopClassHandlerModule, 
    // toolbarModule, commandsModule, dataSourcesModule, etc.
  }),
  preRegistration: ({ servicesManager, extensionManager }) => {
    // Setup/initialization logic
  }
}
```

**Key Extensions:**
- `@ohif/extension-default`: Core UI components, data sources, layout templates
- `@ohif/extension-cornerstone`: 2D/3D medical imaging viewport powered by Cornerstone3D
- `@ohif/extension-measurement-tracking`: Annotation tools and measurement tracking

### Modes

Modes define complete workflows by combining extensions. Located in `modes/*/src/index.ts`:

```typescript
// Mode structure
const mode = {
  id: 'mode-name',
  modeFactory: ({ modeConfiguration }) => ({
    id,
    displayName: 'Mode Display Name',
    onModeEnter: ({ servicesManager, extensionManager }) => {
      // Initialize tools, toolbar, services
    },
    routes: [{ 
      path: 'route-path',
      layoutTemplate: ({ servicesManager }) => ({ /* layout config */ })
    }],
    extensionDependencies: ['@ohif/extension-default', '@ohif/extension-cornerstone']
  })
}
```

## Development Workflows

### Local Development
- **`yarn dev`**: Start development server (uses Lerna to coordinate monorepo)
- **`yarn dev:fast`**: Faster dev build using RSBuild (recommended for iteration)
- **`yarn dev:secopsys`**: Development with custom SecOpSys configuration

### Build Process
- **`yarn build`**: Production build (`lerna run build:viewer --stream`)
- **`yarn build:dev`**: Development build
- Uses Webpack with custom configuration in `.webpack/webpack.base.js`
- Plugin imports are dynamically generated at build time in `pluginImports.js`

### Package Management
- Lerna monorepo with Yarn workspaces
- All packages linked locally during development
- Run `yarn install` from root to bootstrap entire monorepo

## Core Services Architecture

OHIF uses a Service Manager pattern to coordinate cross-cutting concerns:

```typescript
// Key services accessed via servicesManager.services
const {
  measurementService,    // Manage medical annotations/measurements
  hangingProtocolService, // Viewport layout protocols
  viewportGridService,   // Viewport arrangement 
  uiModalService,        // Modal dialogs
  displaySetService,     // DICOM series organization
  toolGroupService,      // Cornerstone tool management
  toolbarService         // Dynamic toolbar configuration
} = servicesManager.services;
```

## Configuration Patterns

### App Configuration
Located in `platform/app/public/config/*.js`:
- Extensions and modes registered via `extensions: []` and `modes: []` arrays
- Environment-specific configs (default.js, docker-nginx-orthanc.js, etc.)
- Config loaded via `window.config` at runtime

### Extension Registration
Extensions must be imported in `platform/app/src/index.js` and added to modes array:

```javascript
import modeMyCustomMode from '@ohif/mode-my-custom-mode';
const modes = [modeLongitudinal, modeMyCustomMode]; // Add here
```

## Creating New Extensions/Modes

### New Mode Checklist
1. Create `modes/my-mode/` directory with proper `package.json`
2. Implement `src/index.ts` with mode factory and extension dependencies  
3. Copy required files from existing mode (e.g., `toolbarButtons.ts`)
4. Add import and register in `platform/app/src/index.js`
5. Run `yarn install` to link new package

### Extension Dependencies
Modes must declare `extensionDependencies` array with required extensions:
```typescript
extensionDependencies: [
  '@ohif/extension-default',        // Always required
  '@ohif/extension-cornerstone',    // For medical imaging viewports
  '@ohif/extension-measurement-tracking' // For annotations
]
```

## DICOM Integration Patterns

- **Data Sources**: Extensions provide DICOM data source modules (DICOMWeb, local files)
- **SOP Class Handlers**: Define how different DICOM types are processed/displayed
- **Hanging Protocols**: JSON configs defining viewport layouts for study types
- **Display Sets**: Logical grouping of DICOM instances for viewing

## Common Error Patterns

- **"Module not found @ohif/mode-*"**: Mode not imported in `platform/app/src/index.js`
- **"Evaluate function not found cornerstone.*"**: Missing extension dependencies in mode
- **Build failures**: Often caused by dependency version mismatches (ajv, webpack plugins)

## Testing & Docker

- **E2E Tests**: Playwright tests in `tests/` directory
- **Docker**: Multi-stage build in `Dockerfile` (Node build → Nginx serve)
- **Linting**: ESLint with custom aliases resolution for monorepo imports

Focus on the extension/mode system - it's the key abstraction that makes OHIF highly configurable while maintaining a consistent architecture.
