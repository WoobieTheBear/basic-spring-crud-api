package ch.black.util.security.auth.controllers;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
public class LoginWebController {

    @GetMapping("/login")
    public String showLoginPage() {
        return "security/login";
    }

    @RequestMapping("/accessDenied")
    public String accessDenied() {
        return "security/access-denied";
    }

}
