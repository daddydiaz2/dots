---
source: Generated Documentation
library: AdminLTE
package: admin-lte
topic: Local Development Setup
fetched: 2026-03-24T10:30:00Z
official_docs: https://adminlte.io/docs
---

# Local Development Setup for AdminLTE 3.2+ with .NET 8

## Prerequisites

Before setting up AdminLTE with .NET 8, ensure you have:

1. **.NET 8 SDK** installed
2. **Visual Studio 2022** or **Visual Studio Code** with C# extensions
3. **Node.js** and **NPM** (for building AdminLTE components if needed)
4. Basic understanding of HTML, CSS, and JavaScript
5. Familiarity with Bootstrap 4 and ASP.NET Core fundamentals

## Setting Up the Development Environment

### 1. Create a New .NET 8 Project

```bash
# Create a new Razor Pages application
dotnet new razor -n AdminLTEWithDotNet8
cd AdminLTEWithDotNet8

# Alternatively, create an MVC application
dotnet new mvc -n AdminLTEWithDotNet8
cd AdminLTEWithDotNet8
```

### 2. Download and Configure AdminLTE

#### Option A: Manual Download
```bash
# Download AdminLTE 3.2+ from GitHub
curl -L -o adminlte.zip https://github.com/ColorlibHQ/AdminLTE/archive/3.2.x.zip
unzip adminlte.zip
# Copy the contents of AdminLTE-3.2.x to your wwwroot/adminlte folder
mkdir wwwroot\adminlte
# Copy dist, plugins, and other files to wwwroot\adminlte
```

#### Option B: Using Package Manager
```bash
# For more control, download the package and manually copy
npm install admin-lte@3.2
# Copy the contents to your wwwroot folder
```

### 3. Configure Project Structure

Organize your project files as follows:
```
/YourProject
├── wwwroot/
│   ├── adminlte/
│   │   ├── dist/
│   │   │   ├── css/
│   │   │   └── js/
│   │   ├── plugins/
│   │   └── index.html
│   ├── css/
│   │   └── site.css
│   └── js/
│       └── site.js
├── Pages/
│   ├── _Layout.cshtml
│   └── Index.cshtml
├── Program.cs
└── appsettings.json
```

### 4. Configure Middleware in Program.cs

```csharp
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddRazorPages();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    app.UseHsts();
}

// Enable static file serving for AdminLTE and other assets
app.UseStaticFiles(); // Important for serving wwwroot files

// Other middleware
app.UseRouting();
app.UseAuthorization();
app.MapRazorPages();

app.Run();
```

### 5. Create a Custom Layout File

In `Pages/_Layout.cshtml`, create a layout that integrates AdminLTE:

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>@ViewData["Title"] - AdminLTE .NET 8</title>
    
    <!-- AdminLTE CSS -->
    <link rel="stylesheet" href="~/adminlte/dist/css/adminlte.min.css">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    <!-- Google Font -->
    <link rel="stylesheet" href="https://fonts.googleapis.com/css?family=Source+Sans+Pro:300,400,400i,700&display=swap">
    
    <!-- Custom CSS -->
    <link rel="stylesheet" href="~/css/site.css" asp-append-version="true" />
</head>
<body class="hold-transition sidebar-mini">
    <div class="wrapper">
        <!-- Navbar -->
        <nav class="main-header navbar navbar-expand navbar-white navbar-light">
            <ul class="navbar-nav">
                <li class="nav-item">
                    <a class="nav-link" data-widget="pushmenu" href="#" role="button">
                        <i class="fas fa-bars"></i>
                    </a>
                </li>
            </ul>
        </nav>
        
        <!-- Main Sidebar -->
        <aside class="main-sidebar sidebar-dark-primary elevation-4">
            <a href="#" class="brand-link">
                <span class="brand-text font-weight-light">AdminLTE .NET 8</span>
            </a>
            
            <div class="sidebar">
                <nav class="mt-2">
                    <ul class="nav nav-pills nav-sidebar flex-column" data-widget="treeview" role="menu">
                        <li class="nav-item">
                            <a href="/" class="nav-link">
                                <i class="nav-icon fas fa-tachometer-alt"></i>
                                <p>Dashboard</p>
                            </a>
                        </li>
                        <li class="nav-item">
                            <a href="#" class="nav-link">
                                <i class="nav-icon fas fa-th"></i>
                                <p>Widgets</p>
                            </a>
                        </li>
                        <li class="nav-item">
                            <a href="#" class="nav-link">
                                <i class="nav-icon fas fa-copy"></i>
                                <p>Layout Options</p>
                            </a>
                        </li>
                    </ul>
                </nav>
            </div>
        </aside>
        
        <!-- Content Wrapper -->
        <div class="content-wrapper">
            <section class="content-header">
                <div class="container-fluid">
                    <div class="row mb-2">
                        <div class="col-sm-6">
                            <h1>@ViewData["Title"]</h1>
                        </div>
                        <div class="col-sm-6">
                            <ol class="breadcrumb float-sm-right">
                                <li class="breadcrumb-item"><a href="#">Home</a></li>
                                <li class="breadcrumb-item active">@ViewData["Title"]</li>
                            </ol>
                        </div>
                    </div>
                </div>
            </section>
            
            <section class="content">
                <div class="container-fluid">
                    @RenderBody()
                </div>
            </section>
        </div>
        
        <!-- Footer -->
        <footer class="main-footer">
            <div class="float-right d-none d-sm-inline">
                Version 3.2
            </div>
            <strong>Copyright &copy; 2026 AdminLTE .NET 8 Integration.</strong> All rights reserved.
        </footer>
    </div>
    
    <!-- AdminLTE JS -->
    <script src="~/adminlte/dist/js/adminlte.min.js"></script>
    
    <!-- jQuery -->
    <script src="~/lib/jquery/dist/jquery.min.js"></script>
    
    <!-- Custom JS -->
    <script src="~/js/site.js" asp-append-version="true"></script>
    
    @await RenderSectionAsync("Scripts", required: false)
</body>
</html>
```

## Development Workflow

### 1. Running the Application

```bash
# Run the application
dotnet run

# Or with specific configuration
dotnet run --configuration Debug

# Run with watch mode for development
dotnet watch run
```

### 2. Development Tools

#### Visual Studio Code Integration
1. Install C# extension for Visual Studio Code
2. Enable IntelliSense for Razor pages and C#
3. Use debugging tools to step through code
4. Set breakpoints in both backend C# code and frontend JavaScript

#### Browser Development Tools
1. Use Chrome DevTools or Firefox Developer Tools
2. Inspect and modify CSS and HTML in real time
3. Debug JavaScript using the console
4. Check Network tab to ensure assets are loading correctly

### 3. File Watching and Compilation

For development, consider using a file watcher to monitor changes:

```json
// In launchSettings.json
{
  "profiles": {
    "AdminLTEWithDotNet8": {
      "commandName": "Project",
      "dotnetRunMessages": true,
      "launchBrowser": true,
      "applicationUrl": "https://localhost:5001;http://localhost:5000",
      "environmentVariables": {
        "ASPNETCORE_ENVIRONMENT": "Development"
      }
    }
  }
}
```

## Testing and Debugging

### 1. Browser Console Debugging
Always check the browser's developer console for:
- JS errors
- Failed asset loads (CSS/JS)
- Network request issues
- Console.log outputs from code

### 2. Local Development Environment
Ensure that your environment is fully local:
- All dependencies (CSS, JS, images) are served from local files
- No internet connectivity required after setup
- Proper use of `~/` in path references for relative URLs

### 3. Common Issues and Solutions

| Issue | Solution |
|-------|----------|
| Styles not applying | Verify correct paths in `_Layout.cshtml` and `UseStaticFiles()` in `Program.cs` |
| JavaScript not working | Ensure jQuery loads before AdminLTE JavaScript |
| Layout problems | Check HTML structure matches AdminLTE requirements |
| Responsive issues | Confirm viewport meta tag is present |

## Performance Considerations

### 1. Asset Optimization
- Minimize CSS and JavaScript files
- Use only required plugins
- Implement lazy loading for heavy components
- Compress assets for production

### 2. Development vs Production
In development mode, you can:
- Serve unminified assets for easier debugging
- Enable detailed error pages
- Use full source maps for JavaScript debugging

In production:
- Use minified assets
- Implement proper caching strategies
- Consider CDN for static assets (though you want local for no external dependencies)

## Local Configuration Examples

### Sample index.cshtml for Razor Pages
```html
@page
@model IndexModel
@{
    ViewData["Title"] = "Home Page";
}

<div class="content">
    <div class="container-fluid">
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">Welcome to AdminLTE with .NET 8</h3>
                    </div>
                    <div class="card-body">
                        <p>This is a sample page using AdminLTE theme with ASP.NET Core 8.</p>
                        <p>Features:</p>
                        <ul>
                            <li>Responsive design</li>
                            <li>Bootstrap 4 compatibility</li>
                            <li>AdminLTE components</li>
                            <li>Local development environment</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
```

## Deployment to Local Machine

1. After development and testing locally:
   - Build the application: `dotnet build`
   - Run locally: `dotnet run`
   - No external CDN dependencies required
   - All assets served from local file system
    
2. For deployment to another local environment:
   - Copy the entire project folder
   - Ensure .NET 8 runtime is installed
   - No special network configuration required
   - Assets are served locally without network access

This setup provides a complete, self-contained local development environment for AdminLTE 3.2+ with .NET 8 that operates completely without external dependencies.