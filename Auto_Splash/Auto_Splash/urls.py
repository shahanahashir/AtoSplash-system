"""Auto_Splash URL Configuration

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/2.2/topics/http/urls/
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
from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.urls import path

from myapp import views

urlpatterns = [
    path('admin/', admin.site.urls),
    path('',views.logins),
    path('logouts',views.logouts),
    path('user',views.user),
    path('admin_review',views.admin_review),
    path('admin_service',views.admin_service),
    path('admin_dashboard',views.admin_dashboard),
    path('admin_change_password', views.admin_change_password),
    path('booking',views.booking),
    path('add_service',views.add_service),
    path('edit_sevice/<id>',views.edit_sevice),
    path('delete_service/<id>',views.delete_service),
    path('upcoming_booking',views.upcoming_booking),
    path('approve/<id>',views.approve),
    path('reject/<id>',views.reject),
    path('register',views.register),
    path('book_service/<id>',views.book_service),
    path('payment/<id>',views.payment),
    path('payment_post',views.payment_post),
    path('default',views.default),
    path('online_payment_success',views.online_payment_success),
    path('booking_status',views.booking_status),
    path('user_change_password',views.user_change_password),
    path('send_reviewandrating/<id>',views.send_reviewandrating),
    path('customer_dashboard',views.customer_dashboard),
    path('user_profile',views.user_profile),
    path('user_service',views.user_service),
    path('user_review/<id>',views.user_review),
    path('forgotpassword',views.forgotpassword),
    path('forgotpasswordbuttonclick',views.forgotpasswordbuttonclick),
    path('otp',views.otp),
    path('otpbuttonclick',views.otpbuttonclick),
    path('forgotpswdpswed',views.forgotpswdpswed),
    path('forgotpswdpswedbuttonclick',views.forgotpswdpswedbuttonclick),
    path('register_flutter',views.register_flutter),
    path('logins_flutter',views.logins_flutter),
    path('user_profile_flutter',views.user_profile_flutter),
    path('change_password_flutter',views.change_password_flutter),
    path('profile_data',views.profile_data),
    path('view_service_flutter',views.view_service_flutter),
    path('view_review_flutter/<id>',views.view_review_flutter),
    path('book_service_flutter',views.book_service_flutter),
    path('book_status_flutter/<id>',views.book_status_flutter),
    path('send_review_flutter/<id>',views.send_review_flutter),
    path('forgotemail', views.forgotemail),
    path('forgotpass', views.forgotpass),

    path('chatt/<u>', views.chatt),
    path('chatsnd/<u>', views.chatsnd),
    path('chatrply', views.chatrply),

    path('chatt_user', views.chatt_user),
    path('chatsnd_user/<u>', views.chatsnd_user),
    path('chatrply_user', views.chatrply_user),

    path('user_sendchat', views.user_sendchat),
    path('user_viewchat', views.user_viewchat),


    path('payment_flutter', views.payment_flutter),
    path('make_payment_flutter', views.make_payment_flutter),
]
urlpatterns+=static(settings.MEDIA_URL,document_root=settings.MEDIA_ROOT)