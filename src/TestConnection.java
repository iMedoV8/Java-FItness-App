import config.DatabaseConnection;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

public class TestConnection {
    public static void main(String[] args) {
        System.out.println("Testing connection to FitnessApp database...\n");

        try {
            // Get connection from the DatabaseConnection singleton
            Connection conn = DatabaseConnection.getInstance().getConnection();

            if (conn != null && !conn.isClosed()) {
                System.out.println("✓ Successfully connected to FitnessApp database!");
                System.out.println("  Database: " + conn.getCatalog());
                System.out.println("  URL: " + conn.getMetaData().getURL());

                // List all tables in the database
                System.out.println("\n✓ Tables in FitnessApp database:");
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery(
                        "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME");

                int tableCount = 0;
                while (rs.next()) {
                    tableCount++;
                    System.out.println("  " + tableCount + ". " + rs.getString("TABLE_NAME"));
                }

                System.out.println("\n✓ Total tables found: " + tableCount);

                rs.close();
                stmt.close();

                System.out.println("\n✓ Connection test completed successfully!");

            } else {
                System.out.println("✗ Failed to connect to the database.");
            }

        } catch (Exception e) {
            System.out.println("✗ Connection failed!");
            System.out.println("  Error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
