from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.db.models import Q
from .models import Trip, ItineraryItem, Poll, PollOption, ChatMessage, Expense
from .serializers import (
    TripListSerializer, TripDetailSerializer, ItineraryItemSerializer,
    PollSerializer, ChatMessageSerializer, ExpenseSerializer, PollOptionSerializer
)
from .permissions import IsTripCollaborator

class TripViewSet(viewsets.ModelViewSet):
    permission_classes = [permissions.IsAuthenticated, IsTripCollaborator]
    
    def get_queryset(self):
        user = self.request.user
        return Trip.objects.filter(Q(created_by=user) | Q(collaborators=user)).distinct()

    def get_serializer_class(self):
        if self.action == 'list':
            return TripListSerializer
        return TripDetailSerializer

    def perform_create(self, serializer):
        try:
            from .services import ImageGenerationService
            
            # Extract location from title and generate image
            title = self.request.data.get('title', '')
            location = ImageGenerationService.extract_location_from_title(title)
            image_url = ImageGenerationService.generate_image_for_location(location)
        except Exception as e:
            # If image generation fails, use default
            image_url = 'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800'
        
        # Save trip with generated image
        serializer.save(created_by=self.request.user, image_url=image_url)


    @action(detail=True, methods=['get'])
    def export_calendar(self, request, pk=None):
        from icalendar import Calendar, Event
        trip = self.get_object()
        cal = Calendar()
        cal.add('prodid', '-//Smart Trip Planner//mxm.dk//')
        cal.add('version', '2.0')

        event = Event()
        event.add('summary', trip.title)
        event.add('dtstart', trip.start_date)
        event.add('dtend', trip.end_date)
        event.add('description', trip.description)
        cal.add_component(event)

        for item in trip.itinerary_items.all():
            ievent = Event()
            ievent.add('summary', item.title)
            ievent.add('dtstart', item.start_time)
            if item.end_time:
                ievent.add('dtend', item.end_time)
            ievent.add('description', item.description)
            ievent.add('location', item.location)
            cal.add_component(ievent)

        response = Response(cal.to_ical(), content_type='text/calendar')
        response['Content-Disposition'] = f'attachment; filename="trip_{trip.id}.ics"'
        return response


class BaseTripRelatedViewSet(viewsets.ModelViewSet):
    permission_classes = [permissions.IsAuthenticated, IsTripCollaborator]

    def perform_create(self, serializer):
        # Assumes 'trip' is passed in request data usually, but need to validate access
        trip_id = self.request.data.get('trip')
        if not trip_id:
             raise serializers.ValidationError({"trip": "Trip ID is required"})
        
        # Verify user has access to trip
        try:
            trip = Trip.objects.get(id=trip_id)
        except Trip.DoesNotExist:
            raise serializers.ValidationError({"trip": "Trip not found"})
            
        if not (trip.created_by == self.request.user or self.request.user in trip.collaborators.all()):
            raise serializers.ValidationError({"trip": "You don't have access to this trip"})
        
        # Save with appropriate user field based on model
        save_kwargs = {}
        model = serializer.Meta.model
        
        # Check which user field exists on the model
        try:
            model._meta.get_field('added_by')
            save_kwargs['added_by'] = self.request.user
        except:
            try:
                model._meta.get_field('created_by')
                save_kwargs['created_by'] = self.request.user
            except:
                try:
                    model._meta.get_field('user')
                    save_kwargs['user'] = self.request.user
                except:
                    try:
                        model._meta.get_field('payer')
                        save_kwargs['payer'] = self.request.user
                    except:
                        pass  # No user field found

        # Also add trip to save_kwargs if model has trip field
        try:
            model._meta.get_field('trip')
            save_kwargs['trip'] = trip
        except:
            pass
        
        serializer.save(**save_kwargs)

    def get_queryset(self):
        user = self.request.user
        # Return items for trips the user is part of
        return self.queryset.filter(
            Q(trip__created_by=user) | Q(trip__collaborators=user)
        ).distinct()


class ItineraryItemViewSet(BaseTripRelatedViewSet):
    queryset = ItineraryItem.objects.all()
    serializer_class = ItineraryItemSerializer
    filterset_fields = ['trip']

class PollViewSet(BaseTripRelatedViewSet):
    queryset = Poll.objects.all()
    serializer_class = PollSerializer
    filterset_fields = ['trip']

    @action(detail=True, methods=['post'])
    def vote(self, request, pk=None):
        poll = self.get_object()
        option_id = request.data.get('option_id')
        try:
            option = PollOption.objects.get(id=option_id, poll=poll)
            if request.user in option.votes.all():
                option.votes.remove(request.user)
            else:
                option.votes.add(request.user)
            return Response(status=status.HTTP_200_OK)
        except PollOption.DoesNotExist:
            return Response({'error': 'Option not found'}, status=status.HTTP_404_NOT_FOUND)

class ChatMessageViewSet(BaseTripRelatedViewSet):
    queryset = ChatMessage.objects.all()
    serializer_class = ChatMessageSerializer
    filterset_fields = ['trip']

class ExpenseViewSet(BaseTripRelatedViewSet):
    queryset = Expense.objects.all()
    serializer_class = ExpenseSerializer
    filterset_fields = ['trip']
