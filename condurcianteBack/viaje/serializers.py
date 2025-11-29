from rest_framework import serializers
from .models import ViajeModel

################################################
##  ViajeSerializers
## Todos los campos del  modelo
## Un serializer que se genera automáticamente a partir del modelo
################################################

class ViajeSerializer(serializers.ModelSerializer):
    class Meta:
        model = ViajeModel
        fields = '__all__'
