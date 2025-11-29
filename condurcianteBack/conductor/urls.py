from django.urls import path
from . import views

urlpatterns = [
    path("asignar-vehiculo/<int:id_conductor>/<int:id_vehiculo>/", views.asignar_vehiculo, name="asignar-vehiculo"),
    path("actualizar-dias/<int:id_conductor>/", views.actualizar_dias_disponibles, name="actualizar-dias"),

]
