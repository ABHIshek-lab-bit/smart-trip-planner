from rest_framework import permissions

class IsTripCollaborator(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        if hasattr(obj, 'collaborators'):
             # It's a Trip object
             return obj.created_by == request.user or request.user in obj.collaborators.all()
        elif hasattr(obj, 'trip'):
            # It's a related object (Itinerary, Poll, etc.)
            return obj.trip.created_by == request.user or request.user in obj.trip.collaborators.all()
        return False
