from django.shortcuts import render
from rest_framework import viewsets, status
from rest_framework.response import Response

from .models import OfertaModel
from .serializers import OfertaSerializer
from rest_framework.decorators import action

from alertas.models import AlertaModel

from pago.models import PagoModel

from  acuerdo.models import AcuerdoModel

from conductor.models import ConductorModel


################################################
##  OfertaViewSet
##Se creo la OfertaViewSet (get,post,put,delete
## de las ofertas)
##Se están manejando todas las operaciones CRUD.
################################################

class OfertaViewSet(viewsets.ModelViewSet):

    #Todos los registros de la tabla
    queryset = OfertaModel.objects.all()

    #El Serializer se usará para convertir los
    #objetos de la BD a JSON y al contrario.
    serializer_class = OfertaSerializer

    class OfertaViewSet(viewsets.ModelViewSet):
        queryset = OfertaModel.objects.all()
    serializer_class = OfertaSerializer

    @action(detail=True, methods=['put'])
    def aceptar(self, request, pk=None):
        oferta = self.get_object()

        AlertaModel.objects.create(
            comerciante=oferta.comerciante,
            mensaje=f"El conductor ha aceptado tu oferta #{oferta.id_oferta} ahora tienes un acuerdo activo, consulta la seccion de acuerdos para visualizarlos."
        )
        # Crear acuerdo automáticamente solo agregue esto nuevo aqui

        conductor = ConductorModel.objects.get(usuario=request.user)
            # Crear el pago
        pago = PagoModel.objects.create(
            total=oferta.precio,
            estadoPago="Pendiente"
        )

        # Crear el acuerdo usando el pago recién creado
        AcuerdoModel.objects.create(
            estadoAcuerdo="Aceptado",
            viajesRealizados=0,
            id_oferta=oferta,
            id_pago=pago,
            id_conductor=conductor
        )
        serializer = self.get_serializer(oferta)
        return Response(serializer.data, status=status.HTTP_200_OK)

    @action(detail=True, methods=['put'])
    def negociar(self, request, pk=None):
        oferta = self.get_object()
        nuevo_precio = request.data.get("precio")

        if nuevo_precio is None:
            return Response(
                {"error": "Debe enviar el campo 'precio'"},
                status=status.HTTP_400_BAD_REQUEST
            )

        oferta.precio = nuevo_precio
        oferta.save()

        AlertaModel.objects.create(
            comerciante=oferta.comerciante,
            mensaje=f"El conductor quiere negociar un nuevo precio #{oferta.precio} para tu oferta #{oferta.id_oferta}."
        )
        serializer = self.get_serializer(oferta)
        return Response(serializer.data, status=status.HTTP_200_OK)

