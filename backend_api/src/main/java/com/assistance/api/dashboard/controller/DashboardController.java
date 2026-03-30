package com.assistance.api.dashboard.controller;

import com.assistance.api.dashboard.dto.DashboardStats;
import com.assistance.api.dashboard.service.DashboardService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;

@RestController
@RequestMapping("/api/dashboard")
@CrossOrigin(origins = "*", maxAge = 3600)
public class DashboardController {
    
    @Autowired
    private DashboardService dashboardService;
    
    @GetMapping("/stats")
    public ResponseEntity<DashboardStats> getDashboardStats() {
        DashboardStats stats = dashboardService.getDashboardStats();
        return new ResponseEntity<>(stats, HttpStatus.OK);
    }
    
    @GetMapping("/users/total")
    public ResponseEntity<Long> getTotalUsers() {
        Long totalUsers = dashboardService.getTotalUsers();
        return new ResponseEntity<>(totalUsers, HttpStatus.OK);
    }
    
    @GetMapping("/users/clients")
    public ResponseEntity<Long> getTotalClients() {
        Long totalClients = dashboardService.getTotalClients();
        return new ResponseEntity<>(totalClients, HttpStatus.OK);
    }
    
    @GetMapping("/users/providers")
    public ResponseEntity<Long> getTotalProviders() {
        Long totalProviders = dashboardService.getTotalProviders();
        return new ResponseEntity<>(totalProviders, HttpStatus.OK);
    }
    
    @GetMapping("/tickets/total")
    public ResponseEntity<Long> getTotalTickets() {
        Long totalTickets = dashboardService.getTotalTickets();
        return new ResponseEntity<>(totalTickets, HttpStatus.OK);
    }
    
    @GetMapping("/tickets/open")
    public ResponseEntity<Long> getOpenTicketsCount() {
        Long openTickets = dashboardService.getOpenTicketsCount();
        return new ResponseEntity<>(openTickets, HttpStatus.OK);
    }
    
    @GetMapping("/tickets/resolved")
    public ResponseEntity<Long> getResolvedTicketsCount() {
        Long resolvedTickets = dashboardService.getResolvedTicketsCount();
        return new ResponseEntity<>(resolvedTickets, HttpStatus.OK);
    }
    
    @GetMapping("/tickets/closed")
    public ResponseEntity<Long> getClosedTicketsCount() {
        Long closedTickets = dashboardService.getClosedTicketsCount();
        return new ResponseEntity<>(closedTickets, HttpStatus.OK);
    }
    
    @GetMapping("/revenue/total")
    public ResponseEntity<BigDecimal> getTotalRevenue() {
        BigDecimal totalRevenue = dashboardService.getTotalRevenue();
        return new ResponseEntity<>(totalRevenue, HttpStatus.OK);
    }
}
