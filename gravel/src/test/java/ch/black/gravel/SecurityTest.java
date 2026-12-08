package ch.black.gravel;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.authentication.TestingAuthenticationToken;
import org.springframework.security.core.context.SecurityContextImpl;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ContextConfiguration;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.web.context.HttpSessionSecurityContextRepository.SPRING_SECURITY_CONTEXT_KEY;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import ch.black.gravel.services.PersonService;
import ch.black.util.security.auth.services.AuthEntityService;

@SpringBootTest
@AutoConfigureMockMvc
@ContextConfiguration(classes = GravelWebTestConfig.class)
class SecurityTest {

    @Autowired
    private MockMvc mvc;

    @MockBean
    private PersonService personService;

    @MockBean
    private AuthEntityService authEntityService;

    @Test
    @WithMockUser(authorities = {"USER", "POWER", "ADMIN"})
    void deleteNeedsPostWithCsrfToken() throws Exception {
        mvc.perform(get("/people/delete").param("personId", "1")).andExpect(status().isForbidden());
        mvc.perform(post("/people/delete").param("personId", "1")).andExpect(status().isForbidden());
        verify(personService, never()).delete(anyLong());

        mvc.perform(post("/people/delete").param("personId", "1").with(csrf())).andExpect(status().is3xxRedirection());
        verify(personService).delete(1L);
    }

    @Test
    void apiIgnoresTheWebSession() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute(SPRING_SECURITY_CONTEXT_KEY,
            new SecurityContextImpl(new TestingAuthenticationToken("susan", null, "USER", "POWER", "ADMIN")));

        // the same session is accepted by the web pages
        mvc.perform(get("/people/list").session(session)).andExpect(status().isOk());
        mvc.perform(get("/api/test").session(session)).andExpect(status().isUnauthorized());
    }

    @Test
    void signupRejectsShortPasswords() throws Exception {
        mvc.perform(
            post("/processSignup").with(csrf())
            .param("name", "tester").param("email", "tester@test.com").param("password", "12345678")
        ).andExpect(model().attributeHasFieldErrors("user", "password"));
        verify(authEntityService, never()).save(any());
    }
}
