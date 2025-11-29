from rest_framework import serializers
from .models import OfertaModel
from comerciante.models import ComercianteModel



################################################
##  OfertaSerializer
##Un serializer que se genera automáticamente a partir del modelo
################################################
from rest_framework import serializers
from .models import OfertaModel
from comerciante.models import ComercianteModel
from viaje.models import ViajeModel
from comerciante.serializers import ComercianteSerializer

from viaje.serializers import ViajeSerializer


from rest_framework import serializers
from .models import OfertaModel
from comerciante.models import ComercianteModel
from viaje.models import ViajeModel

# --- 1. Serializer simple para el Viaje ---
class OfertaSerializer(serializers.ModelSerializer):
    # --- ENTRADA (Write): Lo que Flutter envía para crear ---
    id_comerciante = serializers.IntegerField(write_only=True)
    id_viaje = serializers.IntegerField(write_only=True) # Recibimos el número (ej: 5)

    # --- SALIDA (Read): Lo que Flutter recibe al leer ---
    # source='id_viaje' le dice a Django: "Usa la relación ForeignKey llamada 'id_viaje' del modelo"
    viaje = ViajeSerializer(source='id_viaje', read_only=True)

    class Meta:
        model = OfertaModel
        fields = '__all__'
        extra_kwargs = {
            'comerciante': {'required': False},
            # Marcamos id_viaje como no requerido y solo lectura en los metadatos
            # para que Django no intente validarlo automáticamente antes de nuestro 'create'
            'id_viaje': {'required': False, 'read_only': True}
        }

    def create(self, validated_data):
        # 1. Sacamos los IDs que envió Flutter
        id_comerciante_input = validated_data.pop('id_comerciante', None)
        id_viaje_input = validated_data.pop('id_viaje', None)

        # 2. Buscamos y asignamos el Comerciante
        if id_comerciante_input:
            # Aquí asumimos que ComercianteModel usa 'id' estándar, si usa otro, cámbialo por pk=...
            validated_data['comerciante'] = ComercianteModel.objects.get(pk=id_comerciante_input)

        # 3. Buscamos y asignamos el Viaje
        if id_viaje_input:
            # CORRECCIÓN IMPORTANTE:
            # Usamos 'pk' (primary key) o 'id_viaje' para buscar, porque tu modelo no tiene campo 'id'
            viaje_obj = ViajeModel.objects.get(id_viaje=id_viaje_input)

            # Asignamos el objeto completo al campo ForeignKey del modelo Oferta
            validated_data['id_viaje'] = viaje_obj

        return super().create(validated_data)