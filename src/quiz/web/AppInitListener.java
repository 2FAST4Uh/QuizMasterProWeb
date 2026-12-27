package quiz.web;

import quiz.Migrate;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

/** Runs database migration automatically when Tomcat deploys the app. */
@WebListener
public class AppInitListener implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        Migrate.run();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
    }
}
