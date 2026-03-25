---
source: Generated Documentation
library: AdminLTE
package: admin-lte
topic: Usage Examples
fetched: 2026-03-24T10:30:00Z
official_docs: https://adminlte.io/docs
---

# AdminLTE 3.2+ Usage Examples with .NET 8

## Basic Page Structure

### Dashboard Layout Example
```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <title>AdminLTE 3 Dashboard</title>
    <meta content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no" name="viewport">
    
    <!-- AdminLTE CSS -->
    <link rel="stylesheet" href="~/adminlte/dist/css/adminlte.min.css">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="hold-transition sidebar-mini">
    <div class="wrapper">
        <!-- Navbar -->
        <nav class="main-header navbar navbar-expand navbar-white navbar-light">
            <ul class="navbar-nav">
                <li class="nav-item">
                    <a class="nav-link" data-widget="pushmenu" href="#" role="button"><i class="fas fa-bars"></i></a>
                </li>
            </ul>
        </nav>
        
        <!-- Main Sidebar -->
        <aside class="main-sidebar sidebar-dark-primary elevation-4">
            <a href="#" class="brand-link">
                <span class="brand-text font-weight-light">AdminLTE 3</span>
            </a>
            
            <div class="sidebar">
                <nav class="mt-2">
                    <ul class="nav nav-pills nav-sidebar flex-column" data-widget="treeview" role="menu">
                        <li class="nav-item">
                            <a href="#" class="nav-link active">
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
                            <h1>Dashboard</h1>
                        </div>
                    </div>
                </div>
            </section>
            
            <section class="content">
                <div class="container-fluid">
                    <div class="row">
                        <div class="col-lg-3 col-6">
                            <div class="small-box bg-info">
                                <div class="inner">
                                    <h3>150</h3>
                                    <p>New Orders</p>
                                </div>
                                <div class="icon">
                                    <i class="fas fa-shopping-cart"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </section>
        </div>
        
        <!-- Footer -->
        <footer class="main-footer">
            <div class="float-right d-none d-sm-inline">
                Version 3.2
            </div>
            <strong>Copyright &copy; 2026 AdminLTE.</strong> All rights reserved.
        </footer>
    </div>
    
    <!-- AdminLTE JS -->
    <script src="~/adminlte/dist/js/adminlte.min.js"></script>
</body>
</html>
```

## Integration Patterns

### 1. ASP.NET Core MVC Integration
Using AdminLTE with MVC controllers and views:
```csharp
// Controller
public class DashboardController : Controller
{
    public IActionResult Index()
    {
        return View();
    }
}

// In your view (Index.cshtml)
@{
    ViewData["Title"] = "Dashboard";
}

<div class="content-header">
    <div class="container-fluid">
        <div class="row mb-2">
            <div class="col-sm-6">
                <h1 class="m-0">Dashboard</h1>
            </div>
        </div>
    </div>
</div>

<div class="content">
    <div class="container-fluid">
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">User Statistics</h3>
                    </div>
                    <div class="card-body">
                        <div class="chart">
                            <canvas id="userChart" height="100"></canvas>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
```

### 2. SPA Integration
For Single Page Applications:
```html
<!-- Single Page Application structure -->
<div id="app">
    <div class="wrapper">
        <!-- AdminLTE components -->
        <nav class="main-header navbar navbar-expand navbar-white navbar-light">
            <!-- Navigation -->
        </nav>
        
        <aside class="main-sidebar sidebar-dark-primary elevation-4">
            <!-- Sidebar -->
        </aside>
        
        <div class="content-wrapper">
            <!-- Vue/React component here -->
            <router-view></router-view>
        </div>
    </div>
</div>
```

## Key Components and Features

### 1. Dashboard Widgets
AdminLTE provides reusable dashboard widgets:
```html
<!-- Info Box Widget -->
<div class="info-box">
    <span class="info-box-icon bg-info"><i class="far fa-user"></i></span>
    <div class="info-box-content">
        <span class="info-box-text">New Members</span>
        <span class="info-box-number">1,410</span>
    </div>
</div>

<!-- Small Box Widget -->
<div class="small-box bg-success">
    <div class="inner">
        <h3>53<sup style="font-size: 20px">%</sup></h3>
        <p>Bounce Rate</p>
    </div>
    <div class="icon">
        <i class="ion ion-stats-bars"></i>
    </div>
</div>
```

### 2. Charts Integration
Using Chart.js with AdminLTE:
```html
<script src="~/adminlte/plugins/chart.js/Chart.min.js"></script>
<script>
    var ctx = document.getElementById('myChart').getContext('2d');
    var chart = new Chart(ctx, {
        type: 'bar',
        data: {
            labels: ['Red', 'Blue', 'Yellow', 'Green', 'Purple', 'Orange'],
            datasets: [{
                label: '# of Votes',
                data: [12, 19, 3, 5, 2, 3],
                backgroundColor: [
                    'rgba(255, 99, 132, 0.2)',
                    'rgba(54, 162, 235, 0.2)',
                    'rgba(255, 205, 86, 0.2)',
                    'rgba(75, 192, 192, 0.2)',
                    'rgba(153, 102, 255, 0.2)',
                    'rgba(255, 159, 64, 0.2)'
                ]
            }]
        }
    });
</script>
```

## Configuration and Customization

### 1. Theme Customization
AdminLTE supports 6 different color skins:
```html
<body class="hold-transition skin-blue sidebar-mini">
```

Available skins:
- skin-blue
- skin-green
- skin-purple
- skin-yellow
- skin-red
- skin-black

### 2. Sidebar Options
```html
<!-- Fixed sidebar -->
<div class="main-sidebar sidebar-fixed elevation-4">

<!-- Collapsed sidebar -->
<div class="main-sidebar sidebar-collapse elevation-4">

<!-- Mini sidebar -->
<div class="main-sidebar sidebar-mini elevation-4">
```

### 3. Layout Options
AdminLTE supports several layout options:
- Fixed layout
- Boxed layout
- Sidebar mini  
- Collapsible sidebar
- Fixed footer
- Collapsible footer

## Best Practices for .NET 8 Integration

1. **Use Bundling**: Combine and minify assets for performance
2. **Responsive Design**: Ensure mobile responsiveness using Bootstrap 4 classes
3. **Security**: Follow .NET 8 security practices when integrating with backend services
4. **Caching**: Implement appropriate caching strategies for static files
5. **Accessibility**: Follow WCAG guidelines for accessibility in your implementations

## Troubleshooting Common Issues

1. **CSS Not Loading**: Ensure `UseStaticFiles()` is added in `Program.cs`
2. **JavaScript Errors**: Verify script paths and jQuery is loaded before AdminLTE JS
3. **Layout Issues**: Check Bootstrap grid system usage with AdminLTE's predefined classes
4. **Performance Issues**: Use lazy loading for charts and large components