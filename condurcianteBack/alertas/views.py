
from rest_framework import viewsets
from .models import AlertaModel
from .serializers import AlertaSerializer

class AlertaViewSet(viewsets.ModelViewSet):
    queryset = AlertaModel.objects.all()
    serializer_class = AlertaSerializer

    def get_queryset(self):
        comerciante_id = self.request.query_params.get('comercianteId')
        if comerciante_id:
            return self.queryset.filter(comerciante__id=comerciante_id).order_by('-creado_en')
        return self.queryset.none()