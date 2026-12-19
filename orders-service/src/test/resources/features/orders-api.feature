Feature: Orders API
  The orders service exposes its sample orders over HTTP.

  Scenario: List orders
    When the client requests "/api/orders"
    Then the response has HTTP status 200
    And the JSON field "[0].status" equals "PROCESSING"

  Scenario: Get an order by ID
    When the client requests "/api/orders/1001"
    Then the response has HTTP status 200
    And the JSON field "status" equals "PROCESSING"

  Scenario: Unknown order ID
    When the client requests "/api/orders/999"
    Then the response has HTTP status 404
