package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.nio.charset.StandardCharsets;
import java.util.EnumSet;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MvcResult;

class EventDocumentControllerTest extends EventApiTest {

    @Autowired
    EventAccess access;

    private static final byte[] PDF = "%PDF-1.7\nnormas de la sede".getBytes(StandardCharsets.US_ASCII);

    @Test
    void eachDocumentReachesOnlyTheStaffItIsMeantFor() throws Exception {
        var forAll = add("Horarios", "", "club1");
        var forMatManagers = add("Guía del encargado", "MAT", "club1");

        call(get(url()), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
        call(get(url()), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
        call(get(url()), "ayudante1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].name").value("Horarios"));

        call(get(url() + "/" + forMatManagers), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.APPLICATION_PDF))
                .andExpect(content().bytes(PDF));
        call(get(url() + "/" + forMatManagers), "ayudante1").andExpect(status().isNotFound());
        call(get(url() + "/" + forAll), "ayudante1").andExpect(status().isOk());
        call(get(url() + "/" + forAll), outsider(), PASSWORD).andExpect(status().isNotFound());
    }

    @Test
    void onlyTheClubManagesThem() throws Exception {
        var id = add("Mapa", "", "club1");
        send("Otro", "", PDF, "arbitro1").andExpect(status().isForbidden());
        send("Otro", "", PDF, "ayudante1").andExpect(status().isForbidden());
        send("Otro", "", "texto".getBytes(StandardCharsets.UTF_8), "club1").andExpect(status().isBadRequest());
        send(" ", "", PDF, "club1").andExpect(status().isBadRequest());
        call(delete(url() + "/" + id), "arbitro1").andExpect(status().isForbidden());

        call(patch(url() + "/" + id).contentType(MediaType.APPLICATION_JSON).content("""
                {"name":"Mapa del pabellón","description":"Plano","audience":["GROUP_MAKER"]}"""), "club1")
                .andExpect(status().isNoContent());
        call(get(url()), "arbitro1").andExpect(jsonPath("$.length()").value(0));
        call(get(url()), "ayudante1").andExpect(jsonPath("$[0].name").value("Mapa del pabellón"));

        call(delete(url() + "/" + id), "club1").andExpect(status().isNoContent());
        call(get(url()), "club1").andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void aHelperReadsThoseOfTheKindTheirPermissionsAre() throws Exception {
        add("Para todos", "", "club1");
        add("Grupos", "GROUP_MAKER", "club1");
        add("Premios", "PODIUM_HELPER", "club1");
        add("Mirar", "VIEWER", "club1");
        var helper = accountId("ayudante1");

        access.setPermissions(eventId, helper, EnumSet.of(EventPermission.PODIUMS));
        assertSeen("Para todos", "Premios");

        access.setPermissions(eventId, helper, EnumSet.of(EventPermission.VIEW));
        assertSeen("Para todos", "Mirar");

        // A mix of their own reaches every kind it covers, and no other.
        access.setPermissions(
                eventId,
                helper,
                EnumSet.of(
                        EventPermission.GROUPS,
                        EventPermission.TEAMS,
                        EventPermission.MEASURES,
                        EventPermission.PODIUMS));
        assertSeen("Para todos", "Grupos", "Premios");
    }

    private void assertSeen(String... names) throws Exception {
        var json = call(get(url()), "ayudante1")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        assertThat(JsonPath.<List<String>>read(json, "$[*].name")).containsExactlyInAnyOrder(names);
    }

    private String add(String name, String audience, String user) throws Exception {
        MvcResult result = send(name, audience, PDF, user).andReturn();
        org.junit.jupiter.api.Assertions.assertEquals(201, result.getResponse().getStatus());
        return result.getResponse().getContentAsString().replace("\"", "");
    }

    private org.springframework.test.web.servlet.ResultActions send(
            String name, String audience, byte[] bytes, String user) throws Exception {
        var request = multipart(url())
                .file(new MockMultipartFile("file", "doc.pdf", "application/pdf", bytes))
                .param("name", name)
                .param("audience", audience);
        var token = auth.login(user, user, "127.0.0.1").accessToken();
        return mvc.perform(request.header(HttpHeaders.AUTHORIZATION, "Bearer " + token));
    }

    private String url() {
        return "/api/v1/events/" + eventId + "/documents";
    }
}
