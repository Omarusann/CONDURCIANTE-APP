from django.db import models

# Create your models here.
class ViajeModel(models.Model):
    id_viaje = models.AutoField(primary_key=True)
    tipoTransporte = models.CharField('Tipo de transporte', max_length=100)
    puntoInicio = models.CharField('Punto de inicio', max_length=200)
    puntoDestino = models.CharField('Punto de destino', max_length=200)
    tipoMercancia = models.CharField('Tipo de mercancia', max_length=100)
    nota = models.CharField("Nota", max_length=250)

