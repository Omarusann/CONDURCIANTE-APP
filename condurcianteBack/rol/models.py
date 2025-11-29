from django.db import models

################################################
##  RolModel
## los tipos de rol que manejamos que es
## comerciante y conductor.

################################################

class RolModel(models.Model):
    id_rol = models.AutoField(primary_key=True)
    tipoRol = models.CharField('Tipo de rol', max_length=50)
    cambioRol = models.CharField('Cambio de rol', max_length=100)