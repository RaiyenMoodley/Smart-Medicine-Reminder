"""
Medicine URL routes.
"""
from django.urls import path
from ..views.medicine_views import (
    MedicineListView,
    MedicineDetailView,
    identify_medicine,
    confirm_medicine
)

urlpatterns = [
    path('', MedicineListView.as_view(), name='medicine-list'),
    path('<int:pk>/', MedicineDetailView.as_view(), name='medicine-detail'),
    path('identify/', identify_medicine, name='identify-medicine'),
    path('confirm/', confirm_medicine, name='confirm-medicine'),
]

