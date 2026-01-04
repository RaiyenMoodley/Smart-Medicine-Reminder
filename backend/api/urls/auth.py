"""
Authentication URL routes.
"""
from django.urls import path
from ..views.auth_views import RegisterView, LoginView, accept_disclaimer

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', LoginView.as_view(), name='login'),
    path('accept-disclaimer/', accept_disclaimer, name='accept-disclaimer'),
]

