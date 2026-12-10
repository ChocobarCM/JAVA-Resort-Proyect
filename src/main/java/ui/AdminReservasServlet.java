package ui;

import java.io.IOException;
import java.util.LinkedList;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import entities.Reserva;
import entities.Usuario;
import logic.ReservaException;
import logic.Reservas;

/**
 * Panel de reservas del ADMINISTRADOR: todas las reservas confirmadas que todavía no terminaron
 * (próximas y en curso), de todos los huéspedes. Es de solo lectura.
 *
 * El AuthFilter ya lo restringe a ADMIN (ver SOLO_ADMIN); acá se vuelve a comprobar el rol.
 * No confundir con MisReservasServlet, que es del cliente y muestra únicamente sus propias reservas.
 */
@WebServlet("/AdminReservasServlet")
public class AdminReservasServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	private static final String VISTA = "/WEB-INF/Vista/admin_reservas.jsp";

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		HttpSession session = request.getSession(false);
		Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuario") : null;

		if (usuario == null) {
			response.sendRedirect(request.getContextPath() + "/LoginServlet");
			return;
		}
		if (!AuthFilter.ROL_ADMIN.equals(usuario.getRol())) {
			response.sendError(HttpServletResponse.SC_FORBIDDEN, "No tiene permisos para acceder a esta sección.");
			return;
		}

		try {
			LinkedList<Reserva> reservas = new Reservas().listarProximas();
			request.setAttribute("reservas", reservas);
		} catch (ReservaException e) {
			request.setAttribute("error", e.getMessage());
		}

		request.getRequestDispatcher(VISTA).forward(request, response);
	}
}
