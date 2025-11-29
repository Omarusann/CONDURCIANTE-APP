from django.shortcuts import render

# Create your views here.
from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import AcuerdoModel
from .serializers import AcuerdoSerializer

class AcuerdoViewSet(viewsets.ModelViewSet):
    queryset = AcuerdoModel.objects.all()
    serializer_class = AcuerdoSerializer

    def get_queryset(self):
        conductor_id = self.request.query_params.get('conductorId')
        comerciante_id = self.request.query_params.get('comercianteId')
        qs = AcuerdoModel.objects.all()
        if conductor_id:
            qs = qs.filter(id_conductor=conductor_id)
        if comerciante_id:
            qs = qs.filter(id_oferta__comerciante=comerciante_id)
        return qs
    # ------- CONFIRMAR PAGO -------
    @action(detail=True, methods=['post'])
    def confirmar_pago(self, request, pk=None):
        acuerdo = self.get_object()
        pago = acuerdo.id_pago

        pago.estadoPago = "Pagado"
        pago.save()

        return Response({'mensaje': 'Pago confirmado'})

    # ------- CANCELAR ACUERDO -------
    @action(detail=True, methods=['post'], url_path='cancelar')
    def cancelar_acuerdo(self, request, pk=None):
        acuerdo = self.get_object()
        acuerdo.estadoAcuerdo = "Cancelado"
        acuerdo.save()
        return Response({'mensaje': 'Acuerdo cancelado'})