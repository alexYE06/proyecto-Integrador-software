import conexion.ConexionBD;
import dao.Consulta03DAO;
import modelo.Consulta03.Filtro;
import servicio.Consulta03Service;
import net.sf.jasperreports.engine.*;
import java.nio.file.*;
import java.util.*;

/** Regresión con semanas 13/14, datos_consulta3 y completar_100, en instancia aislada. */
public class Consulta03Regression {
    static void check(boolean ok, String message) {
        if (!ok) throw new AssertionError(message);
    }
    static void texts(List<JRPrintElement> elements, List<String> result) {
        for (var element : elements) {
            if (element instanceof JRPrintText text) result.add(text.getFullText());
            if (element instanceof JRPrintFrame frame) texts(frame.getElements(), result);
        }
    }
    public static void main(String[] args) throws Exception {
        try (var connection = ConexionBD.obtenerConexion()) {
            check(connection.getCatalog().startsWith("consulta3_prueba_"), "Solo base aislada consulta3_prueba_*");
        }
        var filtro = new Filtro("2026-09-02", "2026-11-30");
        var resultado = Consulta03DAO.ejecutar(filtro);
        long[] sumas = new long[6];
        for (Object[] fila : resultado.filas()) {
            check(fila.length == 9, "La tabla debe incluir los cinco estados");
            long suma = 0;
            for (int i=4; i<9; i++) suma += ((Number) fila[i]).longValue();
            check(suma == ((Number) fila[3]).longValue(), "Desglose distinto del total en " + fila[1]);
            for (int i=0; i<6; i++) sumas[i] += ((Number) fila[i+3]).longValue();
        }
        check(Arrays.equals(sumas, new long[]{80,45,6,6,6,17}), "Indicadores del periodo: " + Arrays.toString(sumas));
        Object[] bus6 = resultado.filas().stream().filter(f->"BUS-006".equals(f[1])).findFirst().orElseThrow();
        check(((Number)bus6[3]).longValue()==2 && ((Number)bus6[4]).longValue()==1 && ((Number)bus6[7]).longValue()==1,
              "BUS-006 debe mostrar 2 = 1 atendida + 1 recibida");
        var print = Consulta03Service.generar(filtro);
        List<String> texto = new ArrayList<>();
        for (var page : print.getPages()) texts(page.getElements(), texto);
        check(texto.contains("RECIBIDAS") && texto.contains("EN EVALUACIÓN"), "Faltan estados en Jasper");
        for (var fila : resultado.filas()) check(texto.contains(fila[1].toString()), "Falta bus en PDF: " + fila[1]);
        check(print.getPages().size()>1, "La tabla debe paginar sin omitir buses");
        Path output=Path.of(args[0]); Files.createDirectories(output);
        JasperExportManager.exportReportToPdfFile(print,output.resolve("Consulta03-corregida.pdf").toString());
        var vacio=Consulta03Service.generar(new Filtro("2030-01-01","2030-01-01"));
        List<String> textoVacio=new ArrayList<>();
        for(var page:vacio.getPages()) texts(page.getElements(),textoVacio);
        check(textoVacio.contains("No hay alertas en el periodo seleccionado."),"Reporte vacío");
        System.out.println("OK: BUS-006, cinco estados, totales, todos los buses paginados, PDF y periodo vacío.");
    }
}
