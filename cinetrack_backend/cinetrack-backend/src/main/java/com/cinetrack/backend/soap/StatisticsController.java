package com.cinetrack.backend.soap;

import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@RestController
@RequestMapping("/api/statistics")
public class StatisticsController {

    private final SoapClient soapClient;

    public StatisticsController(SoapClient soapClient) {
        this.soapClient = soapClient;
    }

    private String extractResult(String xml) {
        Pattern pattern = Pattern.compile(
            "<return>(.*?)</return>",
            Pattern.DOTALL
        );

        Matcher matcher = pattern.matcher(xml);

        if (matcher.find()) {
            return matcher.group(1).trim();
        }

        return xml;
    }

    @GetMapping("/moyenne")
    public String moyenne(Authentication authentication) {

        String email = authentication.getName();

        String request =
            "<soapenv:Envelope xmlns:soapenv=\"http://schemas.xmlsoap.org/soap/envelope/\" " +
            "xmlns:cin=\"http://soap.cinetrack.com/\">" +
            "<soapenv:Header/>" +
            "<soapenv:Body>" +
            "<cin:noteMoyenne>" +
            "<idUtilisateur>" + email + "</idUtilisateur>" +
            "</cin:noteMoyenne>" +
            "</soapenv:Body>" +
            "</soapenv:Envelope>";

        return extractResult(soapClient.callSoap(request));
    }

    @GetMapping("/repartition")
    public String repartition(Authentication authentication) {

        String email = authentication.getName();

        String request =
            "<soapenv:Envelope xmlns:soapenv=\"http://schemas.xmlsoap.org/soap/envelope/\" " +
            "xmlns:cin=\"http://soap.cinetrack.com/\">" +
            "<soapenv:Header/>" +
            "<soapenv:Body>" +
            "<cin:repartitionParStatut>" +
            "<idUtilisateur>" + email + "</idUtilisateur>" +
            "</cin:repartitionParStatut>" +
            "</soapenv:Body>" +
            "</soapenv:Envelope>";

        return extractResult(soapClient.callSoap(request));
    }
}
