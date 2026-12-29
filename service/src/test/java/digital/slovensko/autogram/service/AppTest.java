package digital.slovensko.autogram.service;

import org.junit.jupiter.api.Test;

import javax.xml.transform.TransformerFactory;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class AppTest {
    @Test
    void testRegistersTransformerFactoryOnStart() {
        var property = TransformerFactory.class.getName();
        var previous = System.getProperty(property);
        try {
            App.start(new String[]{"--help"});
            assertEquals("SecureTransformerFactory", TransformerFactory.newInstance().getClass().getSimpleName());
        } finally {
            if (previous == null)
                System.clearProperty(property);
            else
                System.setProperty(property, previous);
        }
    }
}
