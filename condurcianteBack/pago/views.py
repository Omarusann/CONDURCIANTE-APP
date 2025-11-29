from django.shortcuts import render
from rest_framework import viewsets
from .models import PagoModel
from .serializers import PagoSerializer
from rest_framework.permissions import AllowAny


################################################
##  ViajeViewSet
##(get,post,put,delete de los viajes)
##Se están manejando todas las operaciones CRUD.
################################################

class PagoViewSet(viewsets.ModelViewSet):
    queryset = PagoModel.objects.all()
    serializer_class = PagoSerializer
    permission_classes = [AllowAny]  # Permite acceso a todos