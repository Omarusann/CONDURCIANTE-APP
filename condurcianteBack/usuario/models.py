from django.db import models
from django.contrib.auth.models import AbstractUser

class UsuarioModel(AbstractUser):
    nombre = models.CharField(max_length=100)
    ap_paterno = models.CharField(max_length=100)
    ap_materno = models.CharField(max_length=100)
