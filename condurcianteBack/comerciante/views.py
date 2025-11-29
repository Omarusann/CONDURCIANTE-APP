from django.shortcuts import render

# Create your views here.
from rest_framework import viewsets
from .models import ComercianteModel
from .serializers import ComercianteSerializer

class ComercianteViewSet(viewsets.ModelViewSet):
    queryset = ComercianteModel.objects.all()
    serializer_class = ComercianteSerializer