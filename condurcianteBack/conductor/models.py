from django.db import models
from rol.models import RolModel
from vehiculo.models import VehiculoModel
from usuario.models import UsuarioModel


################################################
##  ConductorModel
## Campos de la BD
################################################

class ConductorModel(models.Model):
    usuario = models.OneToOneField(UsuarioModel, on_delete=models.CASCADE)
    dias_disponibles = models.JSONField(null=True, blank=True)
    id_vehiculo = models.ForeignKey(VehiculoModel, on_delete=models.CASCADE, null=True, blank=True)
