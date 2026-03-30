package com.assistance.api.dashboard.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class DashboardStats {
    private Long totalUsers;
    private Long totalClients;
    private Long totalProviders;
    private Long totalTickets;
    private Long openTickets;
    private Long resolvedTickets;
    private Long closedTickets;
    private BigDecimal totalRevenue;
    private Double averageTicketResolutionTime;
    private Double averageProviderRating;
    private Double averageClientSatisfaction;
    private List<TicketCategoryStats> categoryStats;
    private List<PriorityStats> priorityStats;
}
