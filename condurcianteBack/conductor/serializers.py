from rest_framework import serializers
from .models import ConductorModel
from vehiculo.models import VehiculoModel

class ConductorSerializer(serializers.ModelSerializer):
    # Este es el ID DEL VEHÍCULO QUE VA A ENVIAR EL BACKEND A FLUTTER
    vehiculo_id = serializers.IntegerField(
        source='id_vehiculo.id_vehiculo',
        read_only=True
    )

    # Este es el que usas para ACTUALIZAR EL VEHÍCULO (write-only)
    id_vehiculo = serializers.IntegerField(
        write_only=True,
        required=False
    )

    class Meta:
        model = ConductorModel
        fields = [
            'id',
            'usuario',
            'vehiculo_id',   # <-- ESTO ES LO IMPORTANTE
            'id_vehiculo',   # <-- write-only para updates
            'dias_disponibles'
        ]

    def update(self, instancia, validated_data):
        vehiculo_id = validated_data.pop('id_vehiculo', None)

        if vehiculo_id:
            try:
                vehiculo = VehiculoModel.objects.get(id_vehiculo=vehiculo_id)
                instancia.id_vehiculo = vehiculo
            except VehiculoModel.DoesNotExist:
                raise serializers.ValidationError(
                    {"vehiculo": "El vehículo no existe"}
                )

        return super().update(instancia, validated_data)