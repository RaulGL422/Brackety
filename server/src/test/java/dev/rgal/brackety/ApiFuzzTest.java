package dev.rgal.brackety;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;

import dev.rgal.brackety.event.EventApiTest;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.request.AbstractMockHttpServletRequestBuilder;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;

/**
 * Server battery, «Ataques» (docs/04-testing.md, GR-8): malformed input never crashes the server. Every endpoint,
 * reached as the club (the strongest role, so authorisation is passed and the parsing is what answers), gets garbage
 * path ids and, where it takes a body, a fixed set of broken and hostile JSON bodies. The one rule: no answer is a
 * 5xx. The payloads are fixed, so a failure repeats. The permission matrix already covers well-formed bodies with
 * the wrong role; this covers well-authorised calls with hostile input.
 */
class ApiFuzzTest extends EventApiTest {

    @Autowired
    @org.springframework.beans.factory.annotation.Qualifier("requestMappingHandlerMapping")
    RequestMappingHandlerMapping mapping;

    private static final Pattern VARIABLE = Pattern.compile("\\{(\\w+)}");

    // An id a path takes that is not the real one: not a UUID, huge, negative, a traversal, an injection, blank.
    private static final List<String> BAD_IDS = List.of(
            "not-a-uuid",
            "0",
            "-1",
            "99999999999999999999999999",
            "..%2F..%2Fetc%2Fpasswd",
            "'%20OR%201=1--",
            "%00",
            "🥋");

    // Bodies a client should never send: broken JSON, the wrong shape, the wrong types, extremes, hidden characters.
    private static final List<String> BAD_BODIES = List.of(
            "",
            "{",
            "[]",
            "null",
            "\"text\"",
            "123",
            "{\"\":\"\"}",
            "{\"x\":}",
            "{\"x\": 1e309}",
            "{\"x\": 99999999999999999999999999}",
            "{\"x\": -1}",
            "{\"name\": \"" + "A".repeat(100_000) + "\"}",
            "{\"name\": \"\u0000​﻿🥋\"}",
            "{\"a\":" + "[".repeat(2_000) + "]".repeat(2_000) + "}",
            "{\"permissions\": \"not-a-list\"}",
            "{\"x\": true, \"x\": false}");

    private String token;

    @Test
    void noEndpointAnswersWithA500ToHostileInput() throws Exception {
        token = auth.login("club1", "club1", "127.0.0.1").accessToken();
        var failures = new TreeSet<String>();
        var calls = new ArrayList<Call>();
        mapping.getHandlerMethods().forEach((info, method) -> {
            for (var path : info.getPatternValues()) {
                if (path.startsWith("/api/v1/test/") || path.startsWith("/api/v1/admin/")) {
                    continue;
                }
                for (var verb : info.getMethodsCondition().getMethods()) {
                    var takesBody = verb.asHttpMethod().equals(HttpMethod.POST)
                            || verb.asHttpMethod().equals(HttpMethod.PUT)
                            || verb.asHttpMethod().equals(HttpMethod.PATCH);
                    calls.add(new Call(verb.asHttpMethod(), path, takesBody));
                }
            }
        });

        for (var call : calls) {
            // A garbage id in each spot, one broken body at a time (a body endpoint also gets a valid-shaped {}).
            for (var badId : BAD_IDS) {
                var url = VARIABLE.matcher(call.path()).replaceAll(badId);
                if (call.takesBody()) {
                    for (var body : BAD_BODIES) {
                        hit(failures, call.method(), url, body);
                    }
                } else {
                    hit(failures, call.method(), url, null);
                }
            }
        }

        assertThat(failures).as("endpoints that crashed on hostile input").isEmpty();
    }

    private void hit(TreeSet<String> failures, HttpMethod method, String url, String body) throws Exception {
        AbstractMockHttpServletRequestBuilder builder =
                request(method, "/" + url.replaceFirst("^/", "")).header(HttpHeaders.AUTHORIZATION, "Bearer " + token);
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        var status = mvc.perform(builder).andReturn().getResponse().getStatus();
        if (status >= 500) {
            failures.add("%s %s -> %d (body: %s)"
                    .formatted(
                            method,
                            url,
                            status,
                            body == null ? "none" : body.substring(0, Math.min(40, body.length()))));
        }
    }

    private record Call(HttpMethod method, String path, boolean takesBody) {}
}
