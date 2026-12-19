package dev.rgal.brackety.event;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MvcResult;

class EventDocumentControllerTest extends EventApiTest {

    private static final byte[] PDF = "%PDF-1.7\nnormas de la sede".getBytes(StandardCharsets.US_ASCII);

    @Test
    void eachDocumentReachesOnlyTheStaffItIsMeantFor() throws Exception {
        var forAll = add("Horarios", "", "club1");
        var forMatManagers = add("Guía del encargado", "MAT_MANAGER", "club1");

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
                {"name":"Mapa del pabellón","description":"Plano","audience":["GROUPER"]}"""), "club1")
                .andExpect(status().isNoContent());
        call(get(url()), "arbitro1").andExpect(jsonPath("$.length()").value(0));
        call(get(url()), "ayudante1").andExpect(jsonPath("$[0].name").value("Mapa del pabellón"));

        call(delete(url() + "/" + id), "club1").andExpect(status().isNoContent());
        call(get(url()), "club1").andExpect(jsonPath("$.length()").value(0));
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
