from django.db import models
from oferta.models import OfertaModel
from pago.models import PagoModel
from conductor.models import ConductorModel



################################################
##  AcuerdoModel
## Modelo para observar como guardaremos datos y sus relaciones
################################################

class AcuerdoModel(models.Model):
    id_acuerdo = models.AutoField(primary_key=True)
    estadoAcuerdo = models.CharField('Estado del acuerdo', max_length=50)
    viajesRealizados = models.IntegerField('Viajes realizados')
    id_oferta = models.ForeignKey(OfertaModel, verbose_name='Oferta', on_delete=models.CASCADE)
    id_pago = models.ForeignKey(PagoModel, verbose_name='Pago', on_delete=models.CASCADE)
    id_conductor = models.ForeignKey(ConductorModel, verbose_name='Conductor', on_delete=models.CASCADE)
    
    
