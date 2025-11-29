from rest_framework import serializers
from django.contrib.auth import authenticate
from .models import UsuarioModel
from comerciante.models import ComercianteModel
from conductor.models import ConductorModel
from comerciante.serializers import ComercianteSerializer

class UsuarioSerializer(serializers.ModelSerializer):
    conductor_id = serializers.SerializerMethodField()
    comerciante_id = serializers.SerializerMethodField()
    vehiculo_id = serializers.SerializerMethodField()

    class Meta:
        model = UsuarioModel
        fields = [
            'id',
            'username',
            'nombre',
            'ap_paterno',
            'ap_materno',
            'conductor_id',
            'comerciante_id',
            'vehiculo_id',
        ]

    def get_conductor_id(self, obj):
        try:
            return obj.conductor.id
        except:
            return None

    def get_comerciante_id(self, obj):
        try:
            return obj.comerciante.id
        except:
            return None

    def get_vehiculo_id(self, obj):
        conductor = getattr(obj, "conductor", None)
        if not conductor:
            return None

        return conductor.id_vehiculo_id


class RegistroSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True)

    class Meta:
        model = UsuarioModel
        fields = ['username', 'password', 'nombre', 'ap_paterno', 'ap_materno']

    def create(self, validated_data):
        user = UsuarioModel.objects.create_user(
            username=validated_data['username'],
            password=validated_data['password'],
            nombre=validated_data['nombre'],
            ap_paterno=validated_data['ap_paterno'],
            ap_materno=validated_data['ap_materno'],
        )
        return user


class LoginSerializer(serializers.Serializer):
    username = serializers.CharField()
    password = serializers.CharField()

    def validate(self, data):
        user = authenticate(
            username=data.get('username'),
            password=data.get('password')
        )
        if not user:
            raise serializers.ValidationError("Credenciales incorrectas")
        data["user"] = user
        return data


class ActivarRolSerializer(serializers.Serializer):
    rol = serializers.CharField()

    def validate_rol(self, value):
        if value not in ["comerciante", "conductor"]:
            raise serializers.ValidationError("Rol no válido")
        return value