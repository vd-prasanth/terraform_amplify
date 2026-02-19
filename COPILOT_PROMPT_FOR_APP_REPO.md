# COPILOT PROMPT FOR APPLICATION REPOSITORY

**Copy and paste this entire prompt to GitHub Copilot in your application repository**

---

I need to create a web application that will be deployed using AWS Amplify (infrastructure managed by Terraform in a separate repository). Create a complete, production-ready frontend application with the following specifications:

## APPLICATION REQUIREMENTS

### Core Functionality
- **Topic Generator Interface**: A web UI where users can enter a topic (e.g., "strength training")
- **API Integration**: Call a backend API with the topic as a query parameter
- **Display Results**: Show the refined/related topics returned by the API (e.g., "leg strength training")
- **Modern UI/UX**: Clean, responsive design that works on desktop and mobile

### Technical Stack
- **Framework**: Use Vite + React (or Vue if you prefer)
- **Styling**: Use Tailwind CSS for modern, responsive design
- **API Communication**: Use Axios or Fetch API
- **Environment Variables**: Use Vite's env variable system (`import.meta.env.VITE_API_ENDPOINT`)
- **Build Output**: Must output to `dist/` folder

### Project Structure Required
```
project-root/
├── package.json              # Dependencies and build scripts
├── package-lock.json         # Locked dependencies
├── vite.config.js            # Vite configuration
├── index.html                # Entry HTML file
├── .env.example              # Environment variables template
├── .gitignore                # Git ignore file
├── README.md                 # Project documentation
├── src/
│   ├── main.jsx              # Application entry point
│   ├── App.jsx               # Main app component
│   ├── components/
│   │   ├── TopicInput.jsx    # Input component for topic
│   │   ├── ResultDisplay.jsx # Display results component
│   │   └── LoadingSpinner.jsx # Loading indicator
│   ├── services/
│   │   └── api.js            # API service layer
│   ├── styles/
│   │   └── index.css         # Global styles + Tailwind
│   └── utils/
│       └── constants.js      # App constants
└── public/                   # Static assets (favicon, etc.)
```

## CRITICAL BUILD REQUIREMENTS

### 1. package.json Configuration
Must include these scripts:
```json
{
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  }
}
```

### 2. Dependencies Required
```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "axios": "^1.6.0"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.2.0",
    "vite": "^5.0.0",
    "tailwindcss": "^3.4.0",
    "autoprefixer": "^10.4.16",
    "postcss": "^8.4.32"
  }
}
```

### 3. Environment Variables
Create `.env.example`:
```
VITE_API_ENDPOINT=https://your-backend-api.com/api
```

The actual `.env` file should NOT be committed to Git.
AWS Amplify will inject `VITE_API_ENDPOINT` during build from Terraform configuration.

### 4. Vite Configuration
```javascript
// vite.config.js
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  build: {
    outDir: 'dist',
    sourcemap: false,
    minify: 'esbuild'
  }
})
```

## API INTEGRATION SPECIFICATIONS

### API Service (src/services/api.js)
```javascript
const API_ENDPOINT = import.meta.env.VITE_API_ENDPOINT;

export async function getRelatedTopics(topic) {
  // Call backend API with topic as query parameter
  // Example: GET /api?topic=strength%20training
  // Handle errors gracefully
  // Return parsed JSON response
}
```

### Expected API Response Format
Assume the backend returns:
```json
{
  "originalTopic": "strength training",
  "relatedTopics": ["leg strength training", "upper body strength", "core strength"],
  "success": true
}
```

Adjust based on your actual backend response structure.

## UI/UX REQUIREMENTS

### Features to Include
1. **Input Form**:
   - Text input for topic entry
   - Submit button
   - Input validation (non-empty)
   - Clear/reset button

2. **Loading States**:
   - Show spinner/loader while API request is pending
   - Disable submit button during loading

3. **Results Display**:
   - Show original topic entered
   - Display list of related topics
   - Make each result clickable (could trigger new search)

4. **Error Handling**:
   - Display user-friendly error messages
   - Handle network errors
   - Handle API errors (4xx, 5xx)
   - Provide retry option

5. **Responsive Design**:
   - Mobile-first approach
   - Works on phones, tablets, desktops
   - Accessible (proper ARIA labels, keyboard navigation)

### Design Preferences
- Modern, clean interface
- Use a pleasant color scheme (blues/purples recommended)
- Proper spacing and typography
- Smooth transitions and animations
- Professional appearance

## GIT REPOSITORY REQUIREMENTS

### .gitignore Must Include
```
# Dependencies
node_modules/

# Build output
dist/
build/

# Environment variables
.env
.env.local
.env.production

# IDE
.vscode/
.idea/
*.swp

# OS
.DS_Store
Thumbs.db

# Logs
*.log
npm-debug.log*

# Testing
coverage/
```

### GitHub Repository Settings (if using GitHub)
1. **Branch Protection** (for main branch):
   - Require pull request reviews before merging
   - Require status checks to pass
   - Require branches to be up to date before merging

2. **Required Files in Root**:
   - README.md with setup instructions
   - LICENSE file (MIT recommended)
   - .gitignore
   - .env.example

### README.md Must Include
- Project description
- Prerequisites (Node.js version)
- Installation steps (`npm install`)
- Development server (`npm run dev`)
- Build command (`npm run build`)
- Environment variable setup
- API endpoint configuration
- Deployment notes (deployed via AWS Amplify)

## AWS AMPLIFY COMPATIBILITY

### Build Process Expectations
AWS Amplify will execute:
```bash
npm ci                # Install dependencies (uses package-lock.json)
npm run build         # Build production bundle
```

Output must be in `dist/` folder with:
- `index.html`
- `assets/` folder with JS/CSS bundles
- Any static assets from `public/`

### Environment Variables Available During Build
- `VITE_API_ENDPOINT` - Injected by Terraform
- `NODE_ENV` - Set to "production" by Amplify

### Routing Configuration
For Single Page Application routing:
- Use hash-based routing (`/#/page`) OR
- Ensure all routes serve `index.html` (Terraform handles this via Amplify custom rules)

## CODE QUALITY REQUIREMENTS

1. **Clean Code**:
   - Proper component structure
   - Meaningful variable/function names
   - Comments for complex logic
   - Consistent formatting

2. **Error Handling**:
   - Try-catch blocks for async operations
   - Graceful degradation
   - User-friendly error messages

3. **Performance**:
   - Lazy load components if needed
   - Optimize images
   - Minimize bundle size
   - Use production builds

4. **Security**:
   - Sanitize user input
   - No hardcoded secrets
   - HTTPS for API calls
   - Content Security Policy headers (if needed)

## TESTING REQUIREMENTS

### Manual Testing Checklist
- [ ] App builds successfully (`npm run build`)
- [ ] Dev server works (`npm run dev`)
- [ ] All dependencies install cleanly
- [ ] Environment variables load correctly
- [ ] API calls work with test endpoint
- [ ] Error states display properly
- [ ] Responsive design works on mobile
- [ ] Loading states appear during API calls
- [ ] Results render correctly

### Pre-Deployment Checklist
- [ ] No console errors in production build
- [ ] All assets load correctly
- [ ] Bundle size is reasonable (<500KB for JS)
- [ ] .env.example is committed, .env is not
- [ ] README is complete and accurate
- [ ] .gitignore includes all necessary patterns

## DELIVERABLES

Generate the following:

1. **Complete Project Structure** with all files
2. **package.json** with all dependencies and scripts
3. **Source Code** for all components and services
4. **Configuration Files** (vite.config.js, tailwind.config.js, etc.)
5. **Documentation** (README.md)
6. **Git Configuration** (.gitignore)
7. **Environment Template** (.env.example)

## EXAMPLE USER FLOW

1. User opens app → sees topic input form
2. User types "strength training" → clicks submit
3. App shows loading spinner
4. App calls API: `GET {API_ENDPOINT}?topic=strength%20training`
5. API returns related topics
6. App displays results in a nice list/grid
7. User can click a result to search again OR enter new topic

## ADDITIONAL NOTES

- This app will be deployed automatically via AWS Amplify when pushed to Git
- The Terraform infrastructure is managed in a separate repository
- Focus on creating a polished, production-ready application
- Assume backend API is already deployed and functional
- Make the UI impressive and professional

---

**START CREATING THE APPLICATION NOW with all these requirements.**
