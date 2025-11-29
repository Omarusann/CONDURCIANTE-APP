from django.db import models
from rol.models import RolModel
from usuario.models import UsuarioModel


################################################
##  ComercianteModel
## Representacion de la tabla de BD
## Como vamos a organizar y a guardar los datos
## de CONDURCIANTE
################################################
## eL COMERCIANTE DEBE TENER EL METODO CAPTURAR DATOS VIAJE.
class ComercianteModel(models.Model):
    usuario = models.OneToOneField(UsuarioModel, on_delete=models.CASCADE)
