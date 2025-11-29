from rest_framework import serializers
from .models import VehiculoModel

class VehiculoSerializer(serializers.ModelSerializer):
    id_conductor = serializers.IntegerField(write_only=True, required=False)

    class Meta:
        model = VehiculoModel
        fields = ['id_vehiculo', 'placas', 'tipoVehiculo', 'modelo', 'color', 'id_conductor']
