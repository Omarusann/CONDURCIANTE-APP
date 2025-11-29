from django.db import models
from comerciante.models import ComercianteModel
from viaje.models import ViajeModel


################################################
##  OfertaModel
## Campos de la BD
## Se importa al comerciante y al viaje
## Porque son llaves foraneas q van en esta tabla
################################################

class OfertaModel(models.Model):
    id_oferta = models.AutoField(primary_key=True)
    dias = models.JSONField()
    cantidadViajes = models.IntegerField('Cantidad de viajes')
    horaInicio = models.TimeField('Hora de inicio')
    horaFin = models.TimeField('Hora de fin')
    precio = models.DecimalField('Precio', max_digits=7, decimal_places=2)
    disponibles = models.CharField('Días disponibles', max_length=100)
    tipoViaje = models.CharField('Tipo de viaje', max_length=50)
    diasPredeterminados = models.CharField('Dias predeterminados', max_length=200, blank=True, null=True)
    confirmacionEliminacion = models.BooleanField(default=False, blank=True, null=True)
    comerciante = models.ForeignKey(ComercianteModel, verbose_name='Comerciante', on_delete=models.CASCADE, related_name='ofertas')
    id_viaje = models.ForeignKey(ViajeModel, verbose_name='Viaje', on_delete=models.CASCADE)
