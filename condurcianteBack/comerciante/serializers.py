from rest_framework import serializers
from .models import ComercianteModel

class ComercianteSerializer(serializers.ModelSerializer):
    class Meta:
        model = ComercianteModel
        fields = ['id_comerciante', 'nombre', 'ap_paterno', 'ap_materno','contrasenia','id_rol']