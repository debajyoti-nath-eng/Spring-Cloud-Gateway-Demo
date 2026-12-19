/*
 * Copyright (c) 2026 Debajyoti Nath. Licensed under the MIT License; see LICENSE.
 */
package com.example.items;

import io.cucumber.java.Before;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import io.restassured.response.Response;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;

import static io.restassured.RestAssured.given;
import static org.assertj.core.api.Assertions.assertThat;

public class ItemsApiStepDefinitions {

    @Autowired
    private Environment environment;

    private Response response;

    @Before
    public void configureApiClient() {
        int port = environment.getRequiredProperty("local.server.port", Integer.class);
        response = null;
        this.port = port;
    }

    private int port;

    @When("the client requests {string}")
    public void clientRequests(String path) {
        response = given()
                .baseUri("http://localhost")
                .port(port)
                .accept("application/json")
                .when()
                .get(path);
    }

    @Then("the response has HTTP status {int}")
    public void responseHasStatus(int expectedStatus) {
        assertThat(response).isNotNull();
        assertThat(response.statusCode()).isEqualTo(expectedStatus);
    }

    @Then("the JSON field {string} equals {string}")
    public void jsonFieldEquals(String jsonPath, String expectedValue) {
        assertThat(response).isNotNull();
        assertThat(response.jsonPath().getString(jsonPath)).isEqualTo(expectedValue);
    }
}
