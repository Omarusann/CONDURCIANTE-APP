from django.urls import path
from .views import eliminar_vehiculo

urlpatterns = [
    path('eliminar/<int:id_vehiculo>/', eliminar_vehiculo, name='eliminar_vehiculo'),
]