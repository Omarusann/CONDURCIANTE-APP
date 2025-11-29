from django.shortcuts import render
from rest_framework import viewsets
from .models import ViajeModel
from .serializers import ViajeSerializer
from rest_framework.permissions import AllowAny


################################################
##  ViajeViewSet
##(get,post,put,delete de los viajes)
##Se están manejando todas las operaciones CRUD.
################################################

class ViajeViewSet(viewsets.ModelViewSet):
    queryset = ViajeModel.objects.all()
    serializer_class = ViajeSerializer
    permission_classes = [AllowAny]  # Permite acceso a todos

