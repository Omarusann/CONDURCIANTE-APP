from rest_framework import serializers
from .models import AlertaModel


from .models import AlertaModel

class AlertaSerializer(serializers.ModelSerializer):
    # Esto se usa solo para LEER (GET) para que el frontend reciba el ID bonito
    comercianteId = serializers.IntegerField(source='comerciante.id_comerciante', read_only=True)

    class Meta:
        model = AlertaModel
        # 👇 IMPORTANTE: Agregamos 'comerciante' para poder ESCRIBIR (POST)
        fields = ['id', 'mensaje', 'creado_en', 'leido', 'comercianteId', 'comerciante']