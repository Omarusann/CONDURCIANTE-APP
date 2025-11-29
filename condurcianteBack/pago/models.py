from django.db import models

# Create your models here.
class PagoModel(models.Model):
    id_pago = models.AutoField(primary_key=True)
    total = models.DecimalField('Total', max_digits=7, decimal_places=2)
    estadoPago = models.CharField('Estado', max_length=50, default='Pendiente')
    
