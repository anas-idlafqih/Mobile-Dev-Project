package com.assistance.api.tickets.repository;

import com.assistance.api.tickets.entity.TicketComment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface TicketCommentRepository extends JpaRepository<TicketComment, Long> {
    List<TicketComment> findByTicketId(Long ticketId);
    List<TicketComment> findByUserId(Long userId);
    List<TicketComment> findByTicketIdAndIsInternal(Long ticketId, Boolean isInternal);
}
