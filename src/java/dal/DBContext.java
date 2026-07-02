package dal;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DBContext {

    protected Connection connection;

    public DBContext() {
        try {
            Properties properties = new Properties();

            // Thử các đường dẫn theo thứ tự ưu tiên
            InputStream inputStream = getClass().getClassLoader()
                    .getResourceAsStream("ConnectDB.properties");

            if (inputStream == null) {
                inputStream = getClass().getClassLoader()
                        .getResourceAsStream("../ConnectDB.properties");
            }

            if (inputStream == null) {
                throw new IOException("Không tìm thấy ConnectDB.properties trong classpath");
            }

            try {
                properties.load(inputStream);
                inputStream.close();
            } catch (IOException ex) {
                Logger.getLogger(DBContext.class.getName()).log(Level.SEVERE, null, ex);
            }

            String user = properties.getProperty("userID");
            String pass = properties.getProperty("password");
            String url  = properties.getProperty("url");

            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            connection = DriverManager.getConnection(url, user, pass);

        } catch (ClassNotFoundException | SQLException | IOException ex) {
            Logger.getLogger(DBContext.class.getName()).log(Level.SEVERE, null, ex);
        }
    }
}
