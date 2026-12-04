package com.cinetrack.backend.soap;

import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Service
public class SoapClient {

    private final RestTemplate restTemplate = new RestTemplate();

    private static final String SOAP_URL =
            "http://localhost:8083/cinetrack/soap";
    public String callSoap(String soapRequest) {

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.TEXT_XML);

        HttpEntity<String> request =
                new HttpEntity<>(soapRequest, headers);

        return restTemplate.postForObject(
                SOAP_URL,
                request,
                String.class
        );
    }
}
