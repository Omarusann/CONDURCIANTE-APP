from acuerdo.models import AcuerdoModel
from rest_framework import serializers
from rest_framework.decorators import api_view
from rest_framework.response import Response

from pago.models import PagoModel

class AcuerdoSerializer(serializers.ModelSerializer):
    class Meta:
        model = AcuerdoModel
        fields = '__all__'
        extra_kwargs = {
            'id_pago': {'read_only': True},
            'estadoAcuerdo': {'read_only': True},
            'viajesRealizados': {'read_only': True}
        }

    def create(self, validated_data):
        oferta = validated_data['id_oferta']

        # crear pago automático
        pago = PagoModel.objects.create(
            total=oferta.precio,
            estadoPago='Pendiente'
        )

        validated_data['id_pago'] = pago

        # asignar viajes desde la oferta
        validated_data['viajesRealizados'] = oferta.cantidadViajes

        # estado inicial del acuerdo
        validated_data['estadoAcuerdo'] = "Activo"

        acuerdo = AcuerdoModel.objects.create(**validated_data)
        return acuerdo

