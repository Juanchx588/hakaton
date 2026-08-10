/**
 * Andino360 - Lógica de Interacción Completa MVP
 */

document.addEventListener("DOMContentLoaded", () => {
  // 1. Manejo del Login
  const loginForm = document.getElementById("loginForm");
  if (loginForm) {
    loginForm.addEventListener("submit", (e) => {
      e.preventDefault();
      const userInput =
        document.getElementById("userInput")?.value || "admin@andino360.com";
      localStorage.setItem("andino_user", userInput);
      window.location.href = "dashboard.html";
    });
  }

  // 2. Personalizar Usuario en Navbar/Dashboard
  const activeUser = localStorage.getItem("andino_user");
  const userDisplay = document.getElementById("userDisplayName");
  if (userDisplay && activeUser) {
    userDisplay.textContent = activeUser;
  }

  // 3. Formulario Check-In: Generación Dinámica de QR
  const btnGenerarQR = document.getElementById("btnGenerarQR");
  if (btnGenerarQR) {
    btnGenerarQR.addEventListener("click", () => {
      const huesped = document.getElementById("selectHuesped")?.value;
      const habitacion = document.getElementById("selectHabitacion")?.value;
      const plan = document.getElementById("selectPlan")?.value;

      // Actualizar vista previa de la tarjeta
      document.getElementById("cardNombre").textContent =
        huesped.split(" - ")[0];
      document.getElementById("cardDetalle").textContent =
        `${habitacion} | ${plan}`;

      // Generar nuevo QR con la API dinámica
      const qrImg = document.getElementById("qrImage");
      const dataQR = encodeURIComponent(`${huesped}_${habitacion}_${plan}`);
      qrImg.src = `https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=${dataQR}`;

      // Notificación visual en el botón
      btnGenerarQR.classList.remove("btn-success");
      btnGenerarQR.classList.add("btn-dark");
      btnGenerarQR.innerHTML =
        '<i class="bi bi-check2-circle me-2"></i> ¡QR Actualizado!';
      setTimeout(() => {
        btnGenerarQR.classList.remove("btn-dark");
        btnGenerarQR.classList.add("btn-success");
        btnGenerarQR.innerHTML =
          '<i class="bi bi-qr-code me-2"></i> Generar Código QR de Acceso';
      }, 2000);
    });
  }
});

// Registrar Huésped
function guardarHuesped(event) {
  event.preventDefault();
  const btn = event.target.querySelector('button[type="submit"]');
  btn.innerHTML =
    '<span class="spinner-border spinner-border-sm me-2"></span> Guardando en Sistema...';
  btn.disabled = true;

  setTimeout(() => {
    alert('✅ Huésped "Juan Pérez" registrado con éxito.');
    window.location.href = "checkin.html";
  }, 800);
}

// Simular Escaneo QR en Restaurante
function simularEscaneoQR() {
  const scanBtn = document.getElementById("btnScan");
  const qrResult = document.getElementById("qrResult");

  scanBtn.innerHTML =
    '<span class="spinner-border spinner-border-sm me-2"></span> Leyendo sensor QR...';
  scanBtn.disabled = true;

  setTimeout(() => {
    scanBtn.innerHTML =
      '<i class="bi bi-qr-code-scan me-2"></i> Escanear Código QR';
    scanBtn.disabled = false;

    if (qrResult) {
      qrResult.classList.remove("d-none");
      qrResult.classList.add("animate__animated", "animate__fadeIn");
      qrResult.scrollIntoView({ behavior: "smooth" });
    }
  }, 900);
}

// Registrar Consumo en Restaurante
function registrarPedido() {
  const platoSelect = document.getElementById("selectPlato");
  const platoNombre = platoSelect
    ? platoSelect.options[platoSelect.selectedIndex].text
    : "Consumo";

  const btn = document.getElementById("btnRegistrarPedido");
  btn.innerHTML =
    '<span class="spinner-border spinner-border-sm me-2"></span> Descontando Stock...';
  btn.disabled = true;

  setTimeout(() => {
    alert(
      `✅ Se registró el consumo: "${platoNombre}".\n\n- Se ha descontado del inventario de cocina.\n- Validado correctamente en el Plan del Huésped.`,
    );
    window.location.href = "inventario.html";
  }, 1000);
}

// Agregar Nuevo Producto en Inventario (Modal / Prompt Dinámico)
function agregarProductoInventario() {
  const nombre = prompt("Ingrese el nombre del nuevo producto:");
  if (!nombre) return;

  const stock = prompt("Cantidad inicial en stock:", "10");
  if (!stock) return;

  const tabla = document.getElementById("tablaInventarioBody");
  if (tabla) {
    const nuevaFila = document.createElement("tr");
    nuevaFila.innerHTML = `
            <td class="fw-semibold">${nombre}</td>
            <td>General</td>
            <td class="fw-bold">${stock}</td>
            <td>Unidades</td>
            <td><span class="fs-5">🟢</span> <span class="badge bg-success bg-opacity-10 text-success ms-1">Disponible</span></td>
            <td>
                <button class="btn btn-sm btn-outline-danger" onclick="eliminarFila(this)"><i class="bi bi-trash"></i></button>
            </td>
        `;
    tabla.prepend(nuevaFila);
  }
}

// Eliminar ítem de la tabla
function eliminarFila(btn) {
  if (confirm("¿Deseas eliminar este registro del inventario?")) {
    const fila = btn.closest("tr");
    fila.remove();
  }
}

// Exportar Reporte de Inventario
function exportarReporte() {
  alert("📥 Generando reporte PDF de inventario y flujo de consumo...");
}
