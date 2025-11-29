"""
URL configuration for condurcianteBack project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/4.2/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
import os

from django.contrib import admin
from django.urls import path, include, re_path
from django.views.generic import TemplateView
from rest_framework import routers
from django.views.static import serve
from django.conf import settings
from django.conf.urls.static import static
from comerciante.views import ComercianteViewSet

from viaje.views import ViajeViewSet
from oferta.views import OfertaViewSet
from vehiculo.views import VehiculoViewSet
from usuario.views import registrar_usuario
from alertas.views import AlertaViewSet

from acuerdo.views import AcuerdoViewSet
from pago.views import PagoViewSet


#Con ayuda de los viewset, nos permite generar automaticamente las URLS
router = routers.DefaultRouter()
router.register(r'comerciantes', ComercianteViewSet)
router.register(r'viajes', ViajeViewSet)
router.register(r'ofertas', OfertaViewSet)
router.register(r'vehiculos', VehiculoViewSet)
router.register(r'alertas', AlertaViewSet)
router.register(r'acuerdo', AcuerdoViewSet)
router.register(r'pago', PagoViewSet)




#Son las URLs (raiz) de donde parten de api como incluye router
#Incluira conductores,viajes y ofertas
urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include(router.urls)),
    path('api/usuario/', include('usuario.urls')),
    path('api/conductor/', include('conductor.urls')),
    path('api/vehiculo/', include('vehiculo.urls')),

]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)