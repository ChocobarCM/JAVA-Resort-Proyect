<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.LinkedList, java.util.Locale, java.time.LocalDate, java.time.format.DateTimeFormatter" %>
<%@ page import="entities.Habitacion" %>
<%@ page import="entities.Persona" %>
<%@ page import="entities.Tipo_Habitacion" %>
<%@ page import="entities.Reserva" %>
<%@ page import="logic.Reservas" %>
<%!
    private static final DateTimeFormatter FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    // Escapa HTML para no inyectar texto cargado por el usuario directamente en la página
    private static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String money(double v) {
        return "$" + String.format(Locale.forLanguageTag("es-AR"), "%,.2f", v);
    }

    private static String badge(String estadoVisible) {
        if ("Próxima".equals(estadoVisible)) return "bg-primary";
        if ("En curso".equals(estadoVisible)) return "bg-success";
        return "bg-secondary";
    }
%>
<!DOCTYPE html>
<html lang="es" data-bs-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Reservas - Resort Grand Line</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/css/onepiece.css" rel="stylesheet">
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark navbar-op">
    <div class="container">
        <a class="navbar-brand fw-bold text-op-gold" href="<%= request.getContextPath() %>/index.jsp">RESORT GRAND LINE</a>
    </div>
</nav>

<%
    String error = (String) request.getAttribute("error");
    LinkedList<Reserva> reservas = (LinkedList<Reserva>) request.getAttribute("reservas");
    LocalDate hoy = LocalDate.now();

    int proximas = 0;
    int enCurso = 0;
    if (reservas != null) {
        for (Reserva r : reservas) {
            if ("En curso".equals(Reservas.estadoVisible(r, hoy))) enCurso++; else proximas++;
        }
    }
%>

<div class="container py-5">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2 class="fw-bold mb-0">Reservas</h2>
            <p class="text-op-muted mb-0">Reservas confirmadas de los huéspedes: próximas y en curso</p>
        </div>
        <a href="<%= request.getContextPath() %>/index.jsp" class="btn btn-outline-op">Volver al Menú</a>
    </div>

    <% if (error != null) { %>
        <div class="alert alert-danger" role="alert"><%= esc(error) %></div>
    <% } %>

    <% if (reservas != null) { %>
    <div class="card card-op-static">
        <div class="card-header py-3 d-flex justify-content-between align-items-center">
            <h5 class="card-title mb-0">Listado de Reservas</h5>
            <div>
                <span class="badge bg-primary me-1"><%= proximas %> <%= proximas == 1 ? "próxima" : "próximas" %></span>
                <span class="badge bg-success me-2"><%= enCurso %> en curso</span>
                <a href="AdminReservasServlet" class="btn btn-sm btn-outline-op">Refrescar</a>
            </div>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-op table-striped table-hover mb-0 align-middle">
                    <thead>
                        <tr>
                            <th>N°</th>
                            <th>Huésped</th>
                            <th>Habitación</th>
                            <th>Entrada</th>
                            <th>Salida</th>
                            <th>Noches</th>
                            <th>Total</th>
                            <th>Estado</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (reservas.isEmpty()) { %>
                            <tr>
                                <td colspan="8" class="text-center text-op-muted py-4">No hay reservas próximas.</td>
                            </tr>
                        <% } else {
                               for (Reserva r : reservas) {
                                   Persona huesped = r.getPersona();
                                   Habitacion hab = r.getHabitacion();
                                   Tipo_Habitacion th = hab.getTipo_Habitacion();
                                   String estado = Reservas.estadoVisible(r, hoy);
                        %>
                            <tr>
                                <td class="fw-bold text-op-gold"><%= r.getIdReserva() %></td>
                                <td>
                                    <%= esc(huesped.getNombre()) %> <%= esc(huesped.getApellido()) %>
                                    <div class="small text-op-muted">DNI <%= huesped.getDni() %> &middot; <%= esc(huesped.getEmail()) %></div>
                                </td>
                                <td>
                                    <%= esc(hab.getNum()) %> &middot; Piso <%= hab.getPiso() %>
                                    <div class="small text-op-muted"><%= esc(th.getNomb()) %> (<%= th.getCapacidad() %> pax)</div>
                                </td>
                                <td><%= r.getFechaEntrada().format(FECHA) %></td>
                                <td><%= r.getFechaSalida().format(FECHA) %></td>
                                <td><%= Reservas.noches(r.getFechaEntrada(), r.getFechaSalida()) %></td>
                                <td class="fw-semibold"><%= money(r.getPrecioTotal()) %></td>
                                <td><span class="badge <%= badge(estado) %>"><%= estado %></span></td>
                            </tr>
                        <%     }
                           } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <% } %>
</div>
</body>
</html>
