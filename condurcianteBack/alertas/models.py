from django.db import models

# Create your models here.
from django.db import models
from comerciante.models import ComercianteModel

class AlertaModel(models.Model):
    comerciante = models.ForeignKey(
        ComercianteModel,
        on_delete=models.CASCADE,
        related_name='alertas'
    )
    mensaje = models.CharField(max_length=255)
    creado_en = models.DateTimeField(auto_now_add=True)
    leido = models.BooleanField(default=False)

    def __str__(self):
        return f"{self.comerciante} - {self.mensaje}"
