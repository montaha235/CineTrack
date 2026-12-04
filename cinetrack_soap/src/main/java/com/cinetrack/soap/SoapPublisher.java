package com.cinetrack.soap;

import jakarta.xml.ws.Endpoint;

public class SoapPublisher {

    public static void main(String[] args) {

        String url = "http://localhost:8081/cinetrack/soap";

        Endpoint.publish(url, new CinemaSoapService());

        System.out.println("==================================");
        System.out.println("CineTrack SOAP Service started!");
        System.out.println("Service URL: " + url);
        System.out.println("WSDL URL: " + url + "?wsdl");
        System.out.println("==================================");
    }
}
