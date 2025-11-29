from rest_framework.decorators import api_view, permission_classes, action
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from .models import ConductorModel
from vehiculo.models import VehiculoModel

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def asignar_vehiculo(request, id_conductor, id_vehiculo):
    try:
        conductor = ConductorModel.objects.get(id=id_conductor)
    except ConductorModel.DoesNotExist:
        return Response({"error": "Conductor no encontrado"}, status=404)

    try:
        vehiculo = VehiculoModel.objects.get(id_vehiculo=id_vehiculo)
    except VehiculoModel.DoesNotExist:
        return Response({"error": "Vehículo no encontrado"}, status=404)

    conductor.id_vehiculo = vehiculo  # ✔ coincide con tu ForeignKey
    conductor.save()

    return Response({"mensaje": "Vehículo asignado correctamente"}, status=200)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def actualizar_dias_disponibles(request, id_conductor):
    try:
        conductor = ConductorModel.objects.get(id=id_conductor)
    except ConductorModel.DoesNotExist:
        return Response({"error": "Conductor no encontrado"}, status=404)

    dias = request.data.get("dias_disponibles", None)

    if dias is None:
        return Response({"error": "dias_disponibles requerido"}, status=400)

    conductor.dias_disponibles = dias
    conductor.save()

    return Response({"mensaje": "Días disponibles actualizados"}, status=200)

@action(detail=True, methods=['post'])
def disponibilidad(self, request, pk=None):
        conductor = self.get_object()
        # aquí procesas request.data para guardar la disponibilidad
        conductor.dias_disponibles = request.data.get('dias', [])
        conductor.save()
        return Response({'status': 'disponibilidad registrada'})