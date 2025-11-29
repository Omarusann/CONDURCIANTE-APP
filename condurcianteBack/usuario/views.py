from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.permissions import AllowAny
from rest_framework.authtoken.models import Token

from .models import UsuarioModel
from .serializers import (
    RegistroSerializer,
    LoginSerializer,
    UsuarioSerializer,
    ActivarRolSerializer
)

from comerciante.models import ComercianteModel
from conductor.models import ConductorModel


# ---------------------------
#     REGISTRO
# ---------------------------
@api_view(['POST'])
@permission_classes([AllowAny])
def registrar_usuario(request):
    serializer = RegistroSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.save()
        token, _ = Token.objects.get_or_create(user=user)
        return Response({
            "status": "ok",
            "token": token.key,
            "usuario": UsuarioSerializer(user).data
        })
    return Response(serializer.errors, status=400)


# ---------------------------
#        LOGIN
# ---------------------------
@api_view(['POST'])
def login_usuario(request):
    serializer = LoginSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.validated_data["user"]
        token, _ = Token.objects.get_or_create(user=user)
        return Response({
            "status": "ok",
            "token": token.key,
            "usuario": UsuarioSerializer(user).data
        })
    return Response(serializer.errors, status=400)


# ---------------------------
#     PERFIL DEL USUARIO
# ---------------------------
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def perfil_usuario(request):
    return Response(UsuarioSerializer(request.user).data)


# ---------------------------
#     ACTIVAR ROL
# ---------------------------
@api_view(['POST'])
@permission_classes([IsAuthenticated])
def activar_rol(request):
    serializer = ActivarRolSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    rol = serializer.validated_data["rol"]
    usuario = request.user

    if rol == "comerciante":
        perfil, created = ComercianteModel.objects.get_or_create(usuario=usuario)

        return Response({
            "status": "ok",
            "rol": "comerciante",
            "id_comerciante": perfil.id     # <-- ESTA ES LA CLAVE
        })

    if rol == "conductor":
        perfil, created = ConductorModel.objects.get_or_create(usuario=usuario)

        return Response({
            "status": "ok",
            "rol": "conductor",
            "id_conductor": perfil.id
        })

    return Response({"error": "Rol no válido"}, status=400)


@api_view(['DELETE'])
@permission_classes([IsAuthenticated])
def eliminar_cuenta(request):
    user = request.user
    user.delete()
    return Response({"mensaje": "Cuenta eliminada exitosamente"}, status=200)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def cambiar_contrasena(request):
    actual = request.data.get("contrasena_actual")
    nueva = request.data.get("contrasena_nueva")

    if not request.user.check_password(actual):
        return Response({"error": "Contraseña actual incorrecta"}, status=400)

    request.user.set_password(nueva)
    request.user.save()

    return Response({"mensaje": "Contraseña actualizada correctamente"}, status=200)