# serializers.py
from rest_framework import serializers
from .models import PagoModel

class PagoSerializer(serializers.ModelSerializer):
    class Meta:
        model = PagoModel
        fields = '__all__'
