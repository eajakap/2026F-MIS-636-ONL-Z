package com.ajay.supplierdb;

import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class SupplierController {
    private final JdbcTemplate jdbc;
    public SupplierController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    @GetMapping("/health")
    public Map<String, Object> health() {
        return jdbc.queryForMap("select current_database() as database, current_user as username, now() as checked_at");
    }

    @GetMapping("/suppliers")
    public List<Map<String, Object>> suppliers() {
        return jdbc.queryForList("select supplier_id, supplier_code, legal_name, supplier_type, risk_rating, supplier_status from supplier order by supplier_code");
    }

    @GetMapping("/supplier-performance")
    public List<Map<String, Object>> performance() {
        return jdbc.queryForList("select * from vw_supplier_delivery_quality order by supplier_code");
    }
}
