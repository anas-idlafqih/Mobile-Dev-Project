package com.assistance.api.tickets.dto;

/**
 * DTO for resolve ticket request body.
 * Flutter sends: {"resolution": "texte..."}
 */
public class ResolveRequest {
    private String resolution;

    public ResolveRequest() {}

    public ResolveRequest(String resolution) {
        this.resolution = resolution;
    }

    public String getResolution() {
        return resolution;
    }

    public void setResolution(String resolution) {
        this.resolution = resolution;
    }
}
