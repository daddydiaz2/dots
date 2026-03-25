---
source: Generated Documentation
library: AdminLTE
package: admin-lte
topic: .NET 8 Integration
fetched: 2026-03-24T10:30:00Z
official_docs: https://adminlte.io/docs
---

# AdminLTE 3.2+ with .NET 8 Integration Guide

## Overview

AdminLTE is a free, responsive admin dashboard template built on Bootstrap 4. This guide explains how to integrate AdminLTE 3.2+ with .NET 8 projects locally without external dependencies.

## Installation and Setup

### 1. Prerequisites
- .NET 8 SDK installed
- Visual Studio 2022 or VS Code
- Node.js and NPM (for building AdminLTE)

### 2. Getting AdminLTE
You can obtain AdminLTE 3.2+ through several methods:

#### Option A: Download from GitHub
```bash
# Download the latest release
curl -L -o adminlte.zip https://github.com/ColorlibHQ/AdminLTE/archive/3.2.x.zip
# Extract the zip file
unzip adminlte.zip
```

#### Option B: Using npm
```bash
npm install admin-lte@3.2
```

### 3. Project Structure
In your .NET 8 project, organize the AdminLTE files as follows:
```
/YourProject
├── wwwroot
│   ├── adminlte
│   │   ├── dist
│   │   ├── plugins
│   │   └── index.html
│   └── css
│       └── site.css
├── Pages
│   └── _ViewImports.cshtml
├── Program.cs
└── appsettings.json
```

## Integration with .NET 8

### 1. Configure Static Files
In your `Program.cs` file, ensure static file serving is enabled:
```csharp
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

// Enable static file serving for AdminLTE
app.UseStaticFiles(); 

app.UseRouting();
app.UseAuthorization();
app.MapRazorPages();

app.Run();
```

### 2. Reference AdminLTE Assets
In your `_Layout.cshtml` file:
```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>@ViewData["Title"] - YourApp</title>
    
    <!-- AdminLTE CSS -->
    <link rel="stylesheet" href="~/adminlte/dist/css/adminlte.min.css">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    <!-- Custom CSS -->
    <link rel="stylesheet" href="~/css/site.css" asp-append-version="true" />
</head>
<body class="hold-transition sidebar-mini">
    <div class="wrapper">
        <!-- Navbar -->
        <nav class="main-header navbar navbar-expand navbar-white navbar-light">
            <!-- Navbar content -->
        </nav>
        
        <!-- Main Sidebar -->
        <aside class="main-sidebar sidebar-dark-primary elevation-4">
            <!-- Sidebar content -->
        </aside>
        
        <!-- Content Wrapper -->
        <div class="content-wrapper">
            <!-- Your content -->
        </div>
        
        <!-- Footer -->
        <footer class="main-footer">
            <!-- Footer content -->
        </footer>
    </div>
    
    <!-- AdminLTE JS -->
    <script src="~/adminlte/dist/js/adminlte.min.js"></script>
    
    <!-- jQuery -->
    <script src="~/lib/jquery/dist/jquery.min.js"></script>
    
    <!-- Custom JS -->
    <script src="~/js/site.js" asp-append-version="true"></script>
</body>
</html>
```

### 3. Create a Basic AdminLTE Page
In the `Pages` folder, create a simple Razor page:
```html
@page
@model IndexModel
@{
    ViewData["Title"] = "Dashboard";
}

<!-- Content Header -->
<div class="content-header">
    <div class="container-fluid">
        <div class="row mb-2">
            <div class="col-sm-6">
                <h1 class="m-0">Dashboard</h1>
            </div>
            <div class="col-sm-6">
                <ol class="breadcrumb float-sm-right">
                    <li class="breadcrumb-item"><a href="#">Home</a></li>
                    <li class="breadcrumb-item active">Dashboard</li>
                </ol>
            </div>
        </div>
    </div>
</div>

<!-- Main content -->
<section class="content">
    <div class="container-fluid">
        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">Sample Card</h3>
                    </div>
                    <div class="card-body">
                        <p>This is a sample page using AdminLTE with .NET 8.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>
```

## Local Development Setup

### 1. Running the Application
```bash
# Build and run the .NET 8 application
dotnet run

# Or build first
dotnet build
dotnet run --project YourProject.csproj
```

### 2. Customizing AdminLTE
To modify AdminLTE:
1. Copy the `dist` folder to your project's `wwwroot/adminlte` folder
2. Modify CSS in `dist/css/AdminLTE.css` or create your own custom styles
3. Use Bootstrap 4 components with AdminLTE styles
4. Customize via the `adminlte.css` or create a new CSS file

### 3. Using with .NET 8 MVC
If using MVC instead of Razor Pages:
```csharp
// In Startup.cs or Program.cs
services.AddControllersWithViews();
```

Then reference AdminLTE in your `_Layout.cshtml` within your MVC views.

## Key Considerations

1. **Static File Serving**: Ensure `UseStaticFiles()` is called in the middleware pipeline
2. **Path References**: Use `~/` for relative paths to ensure proper linking
3. **No External Dependencies**: All assets are served locally for complete independence
4. **Layout Customization**: AdminLTE's flexible layout system works with modern ASP.NET Core
5. **Bootstrap 4**: AdminLTE 3.2 is built on Bootstrap 4, so ensure compatibility

## Troubleshooting

### Common Issues
1. **404 Errors**: Ensure static files are correctly configured in `Program.cs`
2. **Style Not Applying**: Verify CSS paths and use correct `~` syntax for relative paths
3. **JavaScript Not Working**: Check that JS files are properly referenced in `_Layout.cshtml`
4. **Layout Problems**: Ensure proper Bootstrap 4 structure in HTML

### Testing Locally
- Run locally with `dotnet run`
- Inspect browser console for errors
- Ensure all file paths are correct using browser developer tools