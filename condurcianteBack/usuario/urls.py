
from django.urls import path
from .views import (
    registrar_usuario,
    login_usuario,
    perfil_usuario,
    activar_rol,
    eliminar_cuenta,
    cambiar_contrasena
)

urlpatterns = [
    path("registrar/", registrar_usuario),
    path("login/", login_usuario),
    path("perfil/", perfil_usuario),
    path("activar-rol/", activar_rol),
    path("eliminar-cuenta/", eliminar_cuenta),
    path("cambiar-contrasena/", cambiar_contrasena),
]