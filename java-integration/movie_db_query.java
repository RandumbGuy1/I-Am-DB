import java.sql.*;
import java.util.Scanner;


class App {
    public static void main(String[] args) throws SQLException {
        Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/iam_db",
                "Mohammed", "TestAdmin123123");
        Scanner input = new Scanner(System.in);
        System.out.println("Connected successfully!");
        System.out.print("Enter Movie name: ");
        String name = input.nextLine();
        String query = "SELECT * FROM Movie WHERE title = ?";
        PreparedStatement ps = con.prepareStatement(query);
        ps.setString(1, name);

        ResultSet rs = ps.executeQuery();
        while (rs.next())
            System.out.println(rs.getInt(1) + " " + rs.getString(2) + " released in " + rs.getInt(3)
                    + ", " + rs.getString(5) + " minutes long, " + rs.getString(6) + ", Overview: " + rs.getString(7));
        con.close();
        input.close();
    }
