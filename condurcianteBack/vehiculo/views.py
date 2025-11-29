from django.shortcuts import render
from rest_framework import viewsets
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from .models import VehiculoModel
from .serializers import VehiculoSerializer
from conductor.models import ConductorModel


################################################
################################################

class VehiculoViewSet(viewsets.ModelViewSet):

    #Todos los registros de la tabla
    queryset = VehiculoModel.objects.all()

    #El Serializer se usará para convertir los
    #objetos de la BD a JSON y al contrario.
    serializer_class = VehiculoSerializer
    def perform_create(self, serializer):
        request = self.request

        # 1️⃣ OBTENER id del conductor desde Flutter
        id_conductor = request.data.get("id_conductor")

        # 2️⃣ Crear el vehículo
        vehiculo = serializer.save()

        # 3️⃣ Si se recibió id_conductor → asignarlo
        if id_conductor:
            try:
                conductor = ConductorModel.objects.get(id=id_conductor)
                conductor.id_vehiculo = vehiculo
                conductor.save()
            except ConductorModel.DoesNotExist:
                pass


@api_view(['DELETE'])
@permission_classes([IsAuthenticated])
def eliminar_vehiculo(request, id_vehiculo):

    try:
        vehiculo = VehiculoModel.objects.get(id_vehiculo=id_vehiculo)
    except VehiculoModel.DoesNotExist:
        return Response({"error": "Vehículo no encontrado"}, status=404)

    vehiculo.delete()
    return Response({"mensaje": "Vehículo eliminado exitosamente"}, status=200)