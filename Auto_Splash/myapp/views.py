from datetime import datetime
from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.contrib.auth.hashers import make_password, check_password
from django.contrib.auth.models import User
from django.core.files.storage import FileSystemStorage
from django.shortcuts import render, redirect


# Create your views here.
from django.views.decorators.cache import never_cache

from myapp.models import *


def logins(request):
    if request.method == 'POST':
        username = request.POST['username']
        password = request.POST['password']
        data = authenticate(request,username=username,password=password)
        if data:
            login(request,data)
            if data.is_superuser:
                messages.success(request,"Welcome Admin")
                return redirect('/admin_dashboard')
            elif data.groups.filter(name="customer").exists():
                request.session['sid'] = Customer.objects.get(USER=request.user.id).id
                messages.success(request,"Welcome Customer")
                return redirect('/customer_dashboard')
        else:
            messages.error(request,"Invalid username or password")
    return render(request,"logins.html")

def logouts(request):
    logout(request)
    return redirect('/')

@login_required
@never_cache
def user(request):
    data = Customer.objects.all()
    return render(request,"Admin/user.html",{'data':data})

@login_required
@never_cache
def admin_review(request):
    data = Review.objects.all()
    return render(request,"Admin/admin_review.html",{'data':data})

@login_required
@never_cache
def admin_service(request):
    data = Service.objects.all()
    return render(request,"Admin/admin_service.html",{'data':data})

@login_required
@never_cache
def booking(request):
    data = Booking.objects.filter(booking_status="Pending")
    return render(request,"Admin/booking.html",{'data':data})

@login_required
@never_cache
def approve(request,id):
    data = Booking.objects.get(id=id)
    data.booking_status = "Approved"
    data.save()
    email = data.CUSTOMER.email

    subject = f"Your Request acceptance of - {os.path.basename(settings.BASE_DIR)}"

    html_content = f"""
            <html>
            <body style="font-family:Arial,sans-serif;">
                <h2 style="color:#2c7be5;">{os.path.basename(settings.BASE_DIR)} has Approved</h2>

                <p>Hello,</p>

                <p>    {data.CUSTOMER.name},here is the request acceptance of the {data.SERVICE.service_name} service of AutoSplash. Your request is <b>Approved</b>.<br> Thankyou for your booking.:</p>

                <div style="
                    padding:10px;
                    border:1px solid #ddd;
                    display:inline-block;
                    font-size:20px;
                    font-weight:bold;
                    color:#2c7be5;
                    background:#f5f5f5;
                ">
                </div>

                <hr>
                <small>This is an automated email from {os.path.basename(settings.BASE_DIR)}.</small>

            </body>
            </html>
            """

    email_message = EmailMultiAlternatives(
        subject=subject,
        body="Booking Status: ",
        from_email=None,
        to=[email]
    )

    email_message.attach_alternative(html_content, "text/html")
    email_message.send()
    messages.success(request, "Approved Successfully")
    return redirect('/booking')

@login_required
@never_cache
def reject(request,id):
    data = Booking.objects.get(id=id)
    data.booking_status = "Rejected"
    data.save()

    email = data.CUSTOMER.email

    subject = f"Your Request is Rejected of - {os.path.basename(settings.BASE_DIR)}"

    html_content = f"""
                <html>
                <body style="font-family:Arial,sans-serif;">
                    <h2 style="color:#2c7be5;">{os.path.basename(settings.BASE_DIR)} has Approved</h2>

                    <p>Hello,</p>

                    <p>    Sorry {data.CUSTOMER.name},your request is rejected of the {data.SERVICE.service_name} service from AutoSplash. Your request is <b>Rejected</b>.<br> Thankyou for your booking.:</p>

                    <div style="
                        padding:10px;
                        border:1px solid #ddd;
                        display:inline-block;
                        font-size:20px;
                        font-weight:bold;
                        color:#2c7be5;
                        background:#f5f5f5;
                    ">
                    </div>

                    <hr>
                    <small>This is an automated email from {os.path.basename(settings.BASE_DIR)}.</small>

                </body>
                </html>
                """

    email_message = EmailMultiAlternatives(
        subject=subject,
        body="Booking Status: ",
        from_email=None,
        to=[email]
    )

    email_message.attach_alternative(html_content, "text/html")
    email_message.send()

    messages.error(request, "Rejected Successfully")
    return redirect('/booking')

@login_required
@never_cache
def add_service(request):
    if request.method == 'POST':
        service_name = request.POST['service_name']
        service_details = request.POST['service_details']
        price = request.POST['price']
        time_duration = request.POST['time_duration']
        status = request.POST['status']
        if Service.objects.filter(service_name = service_name,service_details = service_details,price = price,time_duration=time_duration,status = status).exists():
            messages.error(request,"This service is already existed")
            return redirect('/add_service')
        else:
            obj = Service()
            obj.service_name = service_name
            obj.service_details = service_details
            obj.price = price
            obj.time_duration = time_duration
            obj.status = status
            obj.save()
            messages.success(request,"Added Service Successfully")
        return redirect('/admin_service')
    return render(request,"Admin/add_sevice.html")

@login_required
@never_cache
def upcoming_booking(request):
    data = Booking.objects.filter(booking_date__gt=datetime.now().date(),booking_status="Approved")
    for i in data:
        if Review.objects.filter(BOOKING=i.id).exists():
            obj = Review.objects.get(BOOKING=i.id)
            i.dupreview = obj.review
    return render(request,"Admin/upcoming_booking.html",{'data':data})

@login_required
@never_cache
def admin_change_password(request):
    if request.method == 'POST':
        current_password = request.POST['current_password']
        new_password = request.POST['new_password']
        confirm_password = request.POST['confirm_password']
        if check_password(current_password,request.user.password):
            if new_password == confirm_password:
                user = request.user
                user.set_password(new_password)
                user.save()
                messages.success(request,"Password Changed Successfully")
                return redirect('/')
        else:
            messages.error(request,"Incorrect password")
    return render(request,"Admin/change_password.html")

@login_required
@never_cache
def admin_dashboard(request):
    return render(request,"Admin/dashboard1.html")

@login_required
@never_cache
def edit_sevice(request,id):
    data = Service.objects.get(id=id)
    if request.method == 'POST':
        service_name = request.POST['service_name']
        service_details = request.POST['service_details']
        price = request.POST['price']
        time_duration = request.POST['time_duration']
        status = request.POST['status']
        data.service_name = service_name
        data.service_details = service_details
        data.price = price
        data.time_duration = time_duration
        data.status = status
        data.save()
        messages.success(request,"Edited Successfully")
        return redirect('/admin_service')
    return render(request,"Admin/edit_service.html",{'data':data})

@login_required
@never_cache
def delete_service(request,id):
    Service.objects.get(id=id).delete()
    messages.error(request,"Deleted Successfully")
    return redirect('/admin_service')



#
def register(request):
    if request.method == 'POST':
        name = request.POST['name']
        email = request.POST['email']
        phone = request.POST['phone']
        house_name = request.POST['house_name']
        place = request.POST['place']
        post = request.POST['post']
        pin = request.POST['pincode']
        file = request.FILES['image']
        fs = FileSystemStorage()
        file = fs.url(fs.save(file.name,file))
        latitude = request.POST['latitude']
        longitude = request.POST['longitude']
        password = request.POST['password']
        confirm_password = request.POST['confirm_password']

        if User.objects.filter(username=email).exists():
            messages.error(request, "Email alredy existed")
            return redirect('/register')
        else:
            if password == confirm_password:
                obj = User()
                obj.username = email
                obj.password = make_password(password)
                obj.save()
                obj2 = Group.objects.filter(name="customer")
                if obj2.exists():
                    print("group existed")
                    obj.groups.add(Group.objects.get(name="customer"))
                else:
                    print("please create group")
                    obj3 = Group()
                    obj3.name = "customer"
                    obj3.save()
                    obj.groups.add(Group.objects.get(name="customer"))
                data = Customer()
                data.name = name
                data.email = email
                data.phone = phone
                data.house_name = house_name
                data.place = place
                data.post = post
                data.pin = pin
                data.image = file
                data.latitude = latitude
                data.longitude = longitude
                data.USER= obj
                data.save()
                messages.success(request,"Registered Successfully")
                return redirect('/')
            else:
                messages.error(request,"please enter same passwords")
    return render(request,"Customer/register.html")

@login_required
@never_cache
def user_service(request):
    data = Service.objects.all()
    return render(request,"Customer/user_service.html",{'data':data})

@login_required
@never_cache
def user_review(request,id):
    data = Review.objects.filter(BOOKING__SERVICE=id)
    return render(request,"Customer/user_review.html",{'data':data})

@login_required
@never_cache
def book_service(request,id):
    # current date setting in the calender  and other previous dates are to be disabled for selecting fom user data
    from datetime import datetime,timedelta
    start_date = datetime.now().date()
    new_date = start_date + timedelta()
    if request.method == 'POST':
        data = Service.objects.get(id=id)
        booking_date = request.POST['booking_date']
        booking_time = request.POST['booking_time']
        vehicle_name = request.POST['vehicle_name']
        vehicle_number = request.POST['vehicle_number']
        delivery_option = request.POST['choose_delivery']
        latitude = request.POST['latitude']
        longitude = request.POST['longitude']
        if Booking.objects.filter(booking_status__in = ["Pending","Approved"],CUSTOMER_id = request.session['sid'],SERVICE_id = id,booking_date = booking_date,booking_time = booking_time,vehicle_name = vehicle_name,vehicle_number = vehicle_number).exists():
            messages.error(request,"This booking is already done")
            return redirect('/user_service')
        else:
            obj = Booking()
            obj.CUSTOMER_id = request.session['sid']
            obj.SERVICE_id = id
            obj.booking_date = booking_date
            obj.booking_time = booking_time
            obj.vehicle_name = vehicle_name
            obj.vehicle_number = vehicle_number
            obj.delivery_option = delivery_option
            obj.latitude = latitude
            obj.longitude = longitude
            obj.total_amount = int(data.price)+50
            obj.booking_status = "Pending"
            obj.payment_method = "not paid"
            obj.save()
            messages.success(request, "You Booked Service Successfully")
            return redirect('/booking_status')
    return render(request,"Customer/book_service.html",{'new_date':str(new_date)})

@login_required
@never_cache
def booking_status(request):
    data = Booking.objects.filter(CUSTOMER=request.session['sid'])
    for i in data:
        # if Payment.objects.filter(BOOKING_id=i.id,CUSTOMER=request.session['sid']).exists():
        #     status = Payment.objects.get(BOOKING_id=i.id,CUSTOMER=request.session['sid']).status
        #     print(status)
        if Review.objects.filter(BOOKING=i.id).exists():
            i.rstatus = "1"
        else:
            if Booking.objects.filter(id=i.id,booking_date__lte=datetime.now()):
                i.rstatus = "0"
                print("hiiiii")
    return render(request,"Customer/user_booking_status.html",{'data':data})

@login_required
@never_cache
def user_change_password(request):
    if request.method == 'POST':
        current_password = request.POST['current_password']
        new_password =request.POST['new_password']
        confirm_password = request.POST['confirm_password']
        if check_password(current_password,request.user.password):
            if new_password == confirm_password:
                user = request.user
                user.set_password(new_password)
                user.save()
                messages.success(request,"Password Changed Successfully")
                return redirect('/')
        else:
            messages.error(request,"Incorrect password")
    return render(request,"Customer/change_password.html")

@login_required
@never_cache
def send_reviewandrating(request,id):
    # obj1 = Customer.objects.get(id=request.session['sid'])
    if request.method == 'POST':
        rating = request.POST['rating']
        review = request.POST['review']
        if Review.objects.filter(BOOKING__id=id).exists():
            messages.error(request,"The review is already give!")
            return redirect('/booking_status')
        else:
            obj = Review()
            obj.BOOKING_id = id
            obj.rating = rating
            obj.review = review
            obj.save()
            messages.success(request, "Thank you for your Review and Rating")
            return redirect('/booking_status')
    return render(request,"Customer/sent_review_rating.html")

@login_required
@never_cache
def customer_dashboard(request):
    return render(request,"Customer/dashboard.html")

@login_required
@never_cache
def user_profile(request):
    obj = Customer.objects.get(id=request.session['sid'])
    if request.method == 'POST':
        name = request.POST['name']
        email = request.POST['email']
        phone = request.POST['phone']
        house_name = request.POST['house_name']
        place = request.POST['place']
        post = request.POST['post']
        pin = request.POST['pincode']

        if 'image' in request.FILES:
            file = request.FILES['image']
            fs = FileSystemStorage()
            file = fs.url(fs.save(file.name, file))
            obj.image = file
            obj.name = name
            obj.email = email
            obj.phone = phone
            obj.house_name = house_name
            obj.place = place
            obj.post = post
            obj.pin = pin
            obj.save()
            messages.success(request, "Updated Successfully")
            return redirect('/customer_dashboard')
        else:
            if Customer.objects.filter(id=request.session['sid'], name=name, email=email, phone=phone,
                                       house_name=house_name, place=place, post=post, pin=pin).exists():
                messages.warning(request, "There is no changes!")
                return redirect('/customer_dashboard')
            else:
                obj.name = name
                obj.email = email
                obj.phone = phone
                obj.house_name = house_name
                obj.place = place
                obj.post = post
                obj.pin = pin
                obj.save()
                messages.success(request, "Updated Successfully")
                return redirect('/customer_dashboard')
    return render(request,"Customer/myprofile.html",{'data':obj})


from django.core.mail import EmailMultiAlternatives
from django.template.loader import render_to_string
from django.http import HttpResponse, JsonResponse
from django.contrib.auth.hashers import make_password
from django.contrib.auth.models import User
import random
from django.conf import settings
import os

def forgotpassword(request):
    return render(request, "forgotpassword.html")


def forgotpasswordbuttonclick(request):
    email = request.POST['textfield']

    if User.objects.filter(username=email).exists():

        pwd = str(random.randint(1100, 9999))

        request.session['otp'] = pwd
        request.session['email'] = email

        subject = f"Your OTP - {os.path.basename(settings.BASE_DIR)}"

        html_content = f"""
        <html>
        <body style="font-family:Arial,sans-serif;">
            <h2 style="color:#2c7be5;">{os.path.basename(settings.BASE_DIR)}</h2>

            <p>Hello,</p>

            <p>Your OTP is:</p>

            <div style="
                padding:10px;
                border:1px solid #ddd;
                display:inline-block;
                font-size:20px;
                font-weight:bold;
                color:#2c7be5;
                background:#f5f5f5;
            ">
                {pwd}
            </div>

            <p>Please do not share this OTP with anyone.</p>

            <hr>
            <small>This is an automated email from {os.path.basename(settings.BASE_DIR)}.</small>

        </body>
        </html>
        """

        email_message = EmailMultiAlternatives(
            subject=subject,
            body="Your OTP: " + pwd,
            from_email=None,
            to=[email]
        )

        email_message.attach_alternative(html_content, "text/html")
        email_message.send()

        return HttpResponse(
            "<script>window.location='/otp'</script>"
        )

    else:
        return HttpResponse(
            "<script>alert('Email not found');window.location='/forgotpassword'</script>"
        )


def otp(request):
    return render(request,"otp.html")


def otpbuttonclick(request):
    otp = request.POST["textfield"]

    if otp == str(request.session['otp']):
        return HttpResponse("<script>window.location='/forgotpswdpswed'</script>")
    else:
        return HttpResponse("<script>alert('Incorrect OTP');window.location='/otp'</script>")


def forgotpswdpswed(request):
    return render(request,"forgotpswdpswed.html")


def forgotpswdpswedbuttonclick(request):
    np = request.POST["password"]

    User.objects.filter(
        username=request.session['email']
    ).update(password=make_password(np))

    return HttpResponse(
        "<script>alert('Password changed successfully');window.location='/'</script>"
    )


def register_flutter(request):
    name = request.POST['name']
    email = request.POST['email']
    phone = request.POST['phone']
    house_name = request.POST['house_name']
    place = request.POST['place']
    post = request.POST['post']
    pin = request.POST['pin']
    password = request.POST['password']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']
    file = request.FILES['file']
    fs = FileSystemStorage()
    file = fs.url(fs.save(file.name,file))
    if User.objects.filter(username=email).exists():
        return JsonResponse({"status":"Email alredy existed"})
    else:
        obj = User()
        obj.username = email
        obj.password = make_password(password)
        obj.save()
        obj2 = Group.objects.filter(name="customer")
        if obj2.exists():
            print("group alredy existed")
            obj.groups.add(Group.objects.get(name="customer"))
        else:
            obj3 = Group()
            obj3.name = "customer"
            obj3.save()
            obj.groups.add(Group.objects.get(name="customer"))
        data = Customer()
        data.name = name
        data.email = email
        data.phone = phone
        data.house_name = house_name
        data.place = place
        data.post = post
        data.pin = pin
        data.latitude = latitude
        data.longitude = longitude
        data.image = file
        data.USER_id = obj.id
        data.save()
        return JsonResponse({"status":"Registered Successfully"})

def logins_flutter(request):
    username = request.POST['username']
    password = request.POST['password']
    data = authenticate(request,username=username,password=password)
    if data:
        login(request,data)
        if data.groups.filter(name="customer").exists():
            user_id = Customer.objects.get(USER=request.user.id).id
            print("existed")
            return JsonResponse({"status":"Welcome Customer","user_id":user_id})
        else:
            print("not existed")
            return JsonResponse({"status":"Invalid password or username"})
    else:
        print("not existed")
        return JsonResponse({"status": "Invalid password or username"})


def user_profile_flutter(request):
    data = Customer.objects.get(id=request.POST['user_id'])
    name = request.POST['name']
    email = request.POST['email']
    phone = request.POST['phone']
    house_name = request.POST['house_name']
    place = request.POST['place']
    post = request.POST['post']
    pin = request.POST['pin']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']

    if 'file' in request.FILES:
        print("Hii")
        file = request.FILES['file']
        fs = FileSystemStorage()
        file = fs.url(fs.save(file.name, file))
        data.image = file
        data.name = name
        data.email = email
        data.phone = phone
        data.house_name = house_name
        data.place = place
        data.post = post
        data.pin = pin
        data.latitude = latitude
        data.longitude = longitude
        data.save()
        return JsonResponse({"status": "Updated successfully"})

    if Customer.objects.filter(id=request.POST['user_id'],name=name,email=email,phone=phone,house_name=house_name,place=place,post=post,pin=pin,latitude=latitude,longitude=longitude).exists():
        return JsonResponse({"status":"No Change!"})
    else:
        # data = Customer.objects.get(id=request.POST['user_id'])
        data.name = name
        data.email = email
        data.phone = phone
        data.house_name = house_name
        data.place = place
        data.post = post
        data.pin = pin
        data.latitude = latitude
        data.longitude = longitude
        data.save()

        # if 'image' in request.FILES:
        #     file = request.FILES['file']
        #     fs = FileSystemStorage()
        #     file = fs.url(fs.save(file.name,file))
        #     data.image = file

        return JsonResponse({"status": "Updated successfully"})

def profile_data(request):
    user_id = request.POST['user_id']
    data = Customer.objects.get(id=user_id)
    return JsonResponse({"name":data.name,"email":data.email,"phone":data.phone,"house_name":data.house_name,"place":data.place,"post":data.post,"pin":data.pin,"image":data.image,"latitude":data.latitude,"longitude":data.longitude})

# def change_password_flutter(request):
#     data = Customer.objects.get(id=request.POST['user_id'])
#     newpassword = request.POST['newpassword']
#     User.objects.filter(id=data.USER.id).update(password=make_password(newpassword))
#     return JsonResponse({"Updated Succesfully"})

def change_password_flutter(request):
    data = Customer.objects.get(id=request.POST['user_id'])
    newpassword = request.POST['newpassword']
    User.objects.filter(id=data.USER.id).update(password=make_password(newpassword))
    return JsonResponse({"status":"Updated Successfully"})

def view_service_flutter(request):
    data = Service.objects.all()
    ab = []
    for i in data:
        ab.append({
            "id": i.id,
            "service_name": i.service_name,
            "service_details": i.service_details,
            "price": i.price,
            "time_duration": i.time_duration,
            "status": i.status
        })
    return JsonResponse({"Status":"viewed successfully","data":ab})

def view_review_flutter(request,id):
    ab = []
    data = Review.objects.filter(BOOKING__SERVICE_id=id)
    for i in data:
        ab.append({
            "id": i.id,
            "name": i.BOOKING.CUSTOMER.name,
            "email": i.BOOKING.CUSTOMER.email,
            "phone": i.BOOKING.CUSTOMER.phone,
            "rating": i.rating,
            "review": i.review,
            "review_date": i.review_date,
        })
    return JsonResponse({"status":"viewed service successfully","data":ab})

def book_service_flutter(request):
    obj = Service.objects.get(id=request.POST['service_id'])
    booking_date = request.POST['booking_date']
    booking_time = request.POST['booking_time']
    vehicle_name = request.POST['vehicle_name']
    vehicle_number = request.POST['vehicle_number']
    delivery_option = request.POST['delivery_option']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']
    if Booking.objects.filter(booking_status__in=["Pending","Approved"],CUSTOMER_id=request.POST['user_id'],SERVICE_id=request.POST['service_id'],booking_date=booking_date,booking_time=booking_time,vehicle_name=vehicle_name,vehicle_number=vehicle_number,delivery_option=delivery_option,latitude=latitude,longitude=longitude).exists():
        return JsonResponse({"status":"You have already booked this service"})
    else:
        data = Booking()
        data.CUSTOMER_id = request.POST['user_id']
        data.SERVICE_id = request.POST['service_id']
        data.booking_date = booking_date
        data.booking_time = booking_time
        data.vehicle_name = vehicle_name
        data.vehicle_number = vehicle_number
        data.delivery_option = delivery_option
        data.total_amount = int(obj.price)+50
        data.latitude = latitude
        data.longitude = longitude
        data.booking_status = "Pending"
        data.save()
        return JsonResponse({"status":"Booked service successfully"})

def book_status_flutter(request,id):
    data = Booking.objects.filter(CUSTOMER_id=id)
    ab = []
    for i in data:
        # if i.payment_method == "online" or "offline":
        #     pay = "1"
        # else:
        #     pay = "0"
        if Review.objects.filter(BOOKING=i.id).exists():
            rstatus = "1"
        else:
            rstatus =  "0"
        ab.append({
            "id": i.id,
            "service_name": i.SERVICE.service_name,
            "service_details": i.SERVICE.service_details,
            "price": i.SERVICE.price,
            "booking_date": i.booking_date,
            "booking_time": i.booking_time,
            "vehicle_name": i.vehicle_name,
            "vehicle_number": i.vehicle_number,
            "delivery_option": i.delivery_option,
            "total_amount": i.total_amount,
            "latitude": i.latitude,
            "longitude": i.longitude,
            "booking_status": i.booking_status,
            "rstatus" : rstatus,
            "payment_method" : i.payment_method

        })
    return JsonResponse({"status":"successfully booked","data":ab})

def send_review_flutter(request,id):

    rating = request.POST['ratings']
    review = request.POST['review']

    if Review.objects.filter(BOOKING_id=id).exists():
        return JsonResponse({"status":"You have already reviewed"})
    else:
        obj = Review()
        obj.BOOKING_id = id
        obj.rating = rating
        obj.review = review
        obj.save()
        return JsonResponse({"status":"Thank you for the review and rating"})

def forgotemail(request):
    from django.core.mail import EmailMultiAlternatives
    from django.http import JsonResponse
    from django.contrib.auth.models import User
    from django.conf import settings
    from datetime import datetime
    import random
    import os
    email = request.POST['email']

    data = User.objects.filter(username=email)

    if data.exists():

        otp = str(random.randint(100000, 999999))

        # store in session instead of returning to client
        request.session['otp'] = otp
        request.session['email'] = email

        try:

            project_name = os.path.basename(settings.BASE_DIR)

            subject = "🔑 Forgot Password"

            html = f"""
                            <!DOCTYPE html>
                            <html>
                            <body style="font-family:Arial,sans-serif">

                                <div style="
                                background:#2c7be5;
                                padding:20px;
                                text-align:center;
                                color:white">

                                    <h1>{project_name}</h1>

                                </div>

                                <div style="padding:25px">

                                    <h2>Password Reset Request</h2>

                                    <p>Hello,</p>

                                    <p>Use the OTP below:</p>

                                    <div style="
                                    text-align:center;
                                    font-size:30px;
                                    font-weight:bold;
                                    letter-spacing:8px;
                                    color:#2c7be5;
                                    border:1px dashed #ccc;
                                    padding:15px">

                                        {otp}

                                    </div>

                                    <p>Valid for 10 minutes</p>

                                    <p>
                                    Never share this OTP with anyone.
                                    </p>

                                    <hr>

                                    <small>
                                    © {datetime.now().year}
                                    {project_name}
                                    </small>

                                </div>

                            </body>
                            </html>
                            """

            email_message = EmailMultiAlternatives(
                subject=subject,
                body=f"Your OTP: {otp}",
                to=[email]
            )

            email_message.attach_alternative(
                html,
                "text/html"
            )

            email_message.send()

            return JsonResponse({
                'status': 'ok',"otpp":otp
            })

        except Exception as e:

            print(e)

            return JsonResponse({
                'status': 'mail failed'
            })

    return JsonResponse({
        'status': 'not found'
    })

def forgotpass(request):
    email = request.POST['email']
    npass = request.POST['password']
    cpass = request.POST['confirmpassword']
    print(email, npass, cpass)
    if npass == cpass:
        User.objects.filter(username=email).update(password=make_password(npass))
        return JsonResponse({'status': 'ok'})
    return JsonResponse({'status': 'invalid'})

# --------------------------------------chat to customer by admin(web)----------------------------------------------
def chatt(request, u):
    request.session['head'] = "CHAT"
    request.session['uid'] = u
    return render(request, 'Admin/chat.html', {'u': u})


def chatsnd(request, u):
    m = request.POST.get('m', '').strip()
    # Create and save chat message
    obj = Chat(
        date=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),  # Added time
        type='admin',
        CUSTOMER_id=request.session['uid'],
        message=m
    )
    obj.save()

    return JsonResponse({"status": "ok", "message_id": obj.id})


def chatrply(request):
    last_id = request.POST.get('last_id', 0)
    try:
        last_id = int(last_id)
    except ValueError:
        last_id = 0

    # Get messages with proper ordering and filtering
    messages = Chat.objects.filter(
        CUSTOMER=request.session['uid'],
        id__gt=last_id  # Only get messages newer than last_id
    ).order_by('id')  # Ensure chronological order

    v = []
    for i in messages:
        v.append({
            'id': i.id,  # Include message ID for tracking
            'type': i.type,
            'chat': i.message,
            'selimage': '',  # You can add actual image paths here
            'uimage': i.CUSTOMER.image,  # You can add actual image paths here
            'date': i.date,
        })

    return JsonResponse({
        "status": "ok",
        "data": v,
        "count": len(v),
        "last_id": messages.last().id if messages else last_id
    })
# --------------------------------------------user to admin chat-----------------------------------------

def chatt_user(request):
    request.session['head'] = "CHAT"
    u = '1'
    return render(request, 'Customer/chat.html', {'u': u})


def chatsnd_user(request, u):
    m = request.POST.get('m', '').strip()
    # Create and save chat message
    obj = Chat(
        date=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),  # Added time
        type='customer',
        CUSTOMER_id=request.session['sid'],
        message=m
    )
    obj.save()

    return JsonResponse({"status": "ok", "message_id": obj.id})


def chatrply_user(request):
    last_id = request.POST.get('last_id', 0)
    try:
        last_id = int(last_id)
    except ValueError:
        last_id = 0

    # Get messages with proper ordering and filtering
    messages = Chat.objects.filter(
        CUSTOMER_id=request.session['sid'],
        id__gt=last_id  # Only get messages newer than last_id
    ).order_by('id')  # Ensure chronological order

    v = []
    for i in messages:
        v.append({
            'id': i.id,  # Include message ID for tracking
            'type': i.type,
            'chat': i.message,
            'selimage': i.CUSTOMER.image,  # You can add actual image paths here
            'uimage': '',  # You can add actual image paths here
            'date': i.date,
        })

    return JsonResponse({
        "status": "ok",
        "data": v,
        "count": len(v),
        "last_id": messages.last().id if messages else last_id
    })






# ------------------------------------flutter chat of user to admin--------------------------------------------

def user_sendchat(request):
    FROM_id=request.POST['from_id']



    # print(FROM_id, TOID_id,"Lk")



    msg=request.POST['message']

    from  datetime import datetime
    c=Chat()
    c.CUSTOMER_id=FROM_id
    c.message=msg
    c.type="customer"
    c.date=datetime.now()
    c.save()
    return JsonResponse({'status':"ok"})

def user_viewchat(request):
    from_id=request.POST['from_id']
    # print(to_id)

    l=[]
    data=Chat.objects.filter(CUSTOMER_id=from_id).order_by('id')

    print(data)


    # data= Chat.objects.all()




    for res in data:
        l.append({'id':res.id,'from':res.CUSTOMER.id,'type':res.type,'msg':res.message,'date':res.date})
        print("id--",res.id,"  from--",res.CUSTOMER.id,"  type--",res.type,"  message--",res.message,"  date--",res.date)


    return JsonResponse({'status':"ok",'data':l})

# ------------------------------------------------web payment----------------------------------------------------
def payment(request,id):
    price = Booking.objects.get(id=id).total_amount
    # ee "request.session['price']" vazhi pass cheyyunnath pole thanne "redirect" il + ittitt pass cheythal mathi "redirect('/default/'+price)"
    request.session['price'] = price
    return render(request,"Customer/payment_method.html",{"id":id,"price":price})

def payment_post(request):
    id = request.POST['id']
    request.session['bid'] = id
    payment_method = request.POST['payment_method']
    date = datetime.now().date()
    status = "paid "+payment_method
    print(status)
    data = Payment()
    data.status = status
    data.payment_method = payment_method
    data.date = date
    data.BOOKING_id = id
    data.CUSTOMER_id = request.session['sid']
    data.save()
    if payment_method=="offline":
        Booking.objects.filter(id=id).update(payment_method=status,)
        print(Booking.objects.get(id=id).payment_method)
        return redirect('/booking_status')
    else:
        Booking.objects.filter(id=id).update(payment_method=status,)
        print(Booking.objects.get(id=id).payment_method)
        return redirect('/default')

def default(request):
    import razorpay

    razorpay_api_key = "rzp_test_MJOAVy77oMVaYv"
    razorpay_secret_key = "MvUZ03MPzLq3lkvMneYECQsk"

    razorpay_client = razorpay.Client(auth=(razorpay_api_key, razorpay_secret_key))

    amount = int(request.session['price'])*100
    # amount = float(amount)

    # Create a Razorpay order (you need to implement this based on your logic)
    order_data = {
        'amount': amount,
        'currency': 'INR',
        'receipt': 'order_rcptid_11',
        'payment_capture': '1',  # Auto-capture payment
    }

    # Create an order
    order = razorpay_client.order.create(data=order_data)

    context = {
        'razorpay_api_key': razorpay_api_key,
        'amount': order_data['amount'],
        'currency': order_data['currency'],
        'order_id': order['id'],
    }

    return render(request, 'Customer/payment.html',{'razorpay_api_key': razorpay_api_key,
                                            'amount': order_data['amount'],
                                            'currency': order_data['currency'],
                                            'order_id': order['id']})

def online_payment_success(request):
    id = request.session['bid']
    Booking.objects.filter(id=id).update(payment="Online method", payment_date=datetime.now())
    return redirect('/booking_status')
# -------------------------------------------end---------------------------------------------------------------
# ------------------------------------payment_flutter-----------------------------------------------------------

def make_payment_flutter(request):
    bid = request.POST['bid']
    user_id = request.POST['user_id']
    if Payment.objects.filter(BOOKING_id=bid,CUSTOMER_id=user_id).exists():
        return JsonResponse({'status':'not allowed'})
    else:
        return JsonResponse({'status':'allowed'})

def payment_flutter(request):
    bid = request.POST['bid']
    payment_method = request.POST['mode']
    user_id = request.POST['user_id']
    status = "paid "+payment_method
    data = Payment()
    data.payment_method = payment_method
    data.status = status
    data.date = datetime.now().date()
    data.BOOKING_id = bid
    data.CUSTOMER_id = user_id
    data.save()
    Booking.objects.filter(id=bid).update(payment_method=payment_method,)
    return JsonResponse({'status':"paid successfully"})