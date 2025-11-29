from django.db import models

# Create your models here.
class VehiculoModel(models.Model):
    id_vehiculo = models.AutoField(primary_key=True)
    placas = models.CharField('Placa', max_length=7)
    tipoVehiculo = models.CharField('Tipo de vehiculo', max_length=100)
    modelo = models.CharField('Modelo de Vehiculo', max_length=250)
    color = models.CharField( 'Color de Vehiculo',max_length=250)