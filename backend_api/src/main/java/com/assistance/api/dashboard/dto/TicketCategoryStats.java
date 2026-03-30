package com.assistance.api.dashboard.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class TicketCategoryStats {
    private String category;
    private Long count;
    private Long resolved;
    private Long pending;
}
