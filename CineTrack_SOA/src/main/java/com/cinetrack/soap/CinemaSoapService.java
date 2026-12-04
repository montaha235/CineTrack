
package com.cinetrack.soap;

import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebService(
        serviceName = "CinemaSoapService",
        targetNamespace = "http://soap.cinetrack.com/"
)
public class CinemaSoapService {

    @WebMethod(operationName = "noteMoyenne")
    public double noteMoyenne(
            @WebParam(name = "idUtilisateur") String idUtilisateur) {

        String sql = """
                SELECT AVG(user_rating)
                FROM watchlist
                WHERE user_id = ?
                AND user_rating IS NOT NULL
                """;

        try (Connection conn = CinemaDatabase.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            System.out.println("========== SOAP DEBUG ==========");
            System.out.println("Email reçu : [" + idUtilisateur + "]");
            System.out.println("Database : " + conn.getCatalog());

            stmt.setString(1, idUtilisateur);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    double moyenne = rs.getDouble(1);

                    System.out.println("Moyenne trouvée : " + moyenne);
                    System.out.println("================================");

                    return moyenne;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0.0;
    }

    @WebMethod(operationName = "repartitionParStatut")
    public String repartitionParStatut(
            @WebParam(name = "idUtilisateur") String idUtilisateur) {

        String sql = """
                SELECT status, COUNT(*) AS total
                FROM watchlist
                WHERE user_id = ?
                GROUP BY status
                """;

        StringBuilder result = new StringBuilder();

        try (Connection conn = CinemaDatabase.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, idUtilisateur);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    result.append(rs.getString("status"))
                            .append(" : ")
                            .append(rs.getInt("total"))
                            .append("\n");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            return "Erreur : " + e.getMessage();
        }

        return result.length() == 0
                ? "Aucune donnée"
                : result.toString();
    }
}
