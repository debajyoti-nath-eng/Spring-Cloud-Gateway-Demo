Feature: Items API
  The items service exposes its catalog over HTTP.

  Scenario: List items
    When the client requests "/api/items"
    Then the response has HTTP status 200
    And the JSON field "[0].name" equals "Keyboard"

  Scenario: Get an item by ID
    When the client requests "/api/items/1"
    Then the response has HTTP status 200
    And the JSON field "name" equals "Keyboard"

  Scenario: Unknown item ID
    When the client requests "/api/items/999"
    Then the response has HTTP status 404
