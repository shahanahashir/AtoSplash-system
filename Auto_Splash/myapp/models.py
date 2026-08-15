from django.contrib.auth.models import *
from django.db import models

# Create your models here.
class Customer(models.Model):
    USER = models.ForeignKey(User, on_delete=models.CASCADE)
    name = models.CharField(max_length=200)
    email = models.CharField(max_length=200)
    phone = models.CharField(max_length=10)
    house_name = models.CharField(max_length=200)
    place = models.CharField(max_length=50)
    post = models.CharField(max_length=50)
    pin = models.CharField(max_length=50)
    image = models.CharField(max_length=900)
    latitude = models.CharField(max_length=200)
    longitude = models.CharField(max_length=200)

class Service(models.Model):
    service_name = models.CharField(max_length=200)
    service_details = models.CharField(max_length=200)
    price = models.CharField(max_length=200)
    time_duration = models.CharField(max_length=200)
    status = models.CharField(max_length=200)

class Booking(models.Model):
    CUSTOMER = models.ForeignKey(Customer,on_delete=models.CASCADE)
    SERVICE = models.ForeignKey(Service,on_delete=models.CASCADE)
    booking_date = models.CharField(max_length=50)
    booking_time = models.CharField(max_length=50)
    vehicle_name = models.CharField(max_length=50)
    vehicle_number = models.CharField(max_length=50)
    delivery_option = models.CharField(max_length=50)
    total_amount = models.CharField(max_length=50)
    booking_status = models.CharField(max_length=50)
    latitude = models.CharField(max_length=200)
    longitude = models.CharField(max_length=200)
    payment_method = models.CharField(max_length=200)

class Review(models.Model):
    BOOKING = models.ForeignKey(Booking,on_delete=models.CASCADE)
    rating = models.CharField(max_length=50)
    review = models.CharField(max_length=200)
    review_date = models.DateTimeField(auto_now=True)

class Chat(models.Model):
    CUSTOMER = models.ForeignKey(Customer,on_delete=models.CASCADE)
    type = models.CharField(max_length=200)
    message = models.CharField(max_length=200)
    date = models.CharField(max_length=200)

class Payment(models.Model):
    payment_method = models.CharField(max_length=200)
    date = models.CharField(max_length=200)
    status = models.CharField(max_length=200)
    BOOKING = models.ForeignKey(Booking,on_delete=models.CASCADE)
    CUSTOMER = models.ForeignKey(Customer,on_delete=models.CASCADE)