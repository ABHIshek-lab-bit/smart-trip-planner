from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Trip, ItineraryItem, Poll, PollOption, ChatMessage, Expense, ExpenseSplit
from users.serializers import UserSerializer

User = get_user_model()

class TripListSerializer(serializers.ModelSerializer):
    created_by = UserSerializer(read_only=True)
    collaborators = UserSerializer(many=True, read_only=True)

    class Meta:
        model = Trip
        fields = ['id', 'title', 'start_date', 'end_date', 'created_by', 'collaborators', 'image_url']

class TripDetailSerializer(serializers.ModelSerializer):
    created_by = UserSerializer(read_only=True)
    collaborators = UserSerializer(many=True, read_only=True)
    collaborator_ids = serializers.PrimaryKeyRelatedField(
        many=True, write_only=True, queryset=User.objects.all(), source='collaborators', required=False
    )

    class Meta:
        model = Trip
        fields = ['id', 'title', 'description', 'start_date', 'end_date', 
                  'created_by', 'collaborators', 'collaborator_ids', 'created_at', 'image_url']

class ItineraryItemSerializer(serializers.ModelSerializer):
    added_by = UserSerializer(read_only=True)

    class Meta:
        model = ItineraryItem
        fields = '__all__'
        read_only_fields = ['added_by', 'trip']

class PollOptionSerializer(serializers.ModelSerializer):
    vote_count = serializers.IntegerField(source='votes.count', read_only=True)
    voted_by_user = serializers.SerializerMethodField()

    class Meta:
        model = PollOption
        fields = ['id', 'text', 'vote_count', 'voted_by_user']

    def get_voted_by_user(self, obj):
        user = self.context['request'].user
        return user in obj.votes.all()

class PollSerializer(serializers.ModelSerializer):
    options = PollOptionSerializer(many=True, read_only=True)
    created_by = UserSerializer(read_only=True)
    
    class Meta:
        model = Poll
        fields = ['id', 'question', 'options', 'created_by', 'is_active', 'trip', 'created_at']
        read_only_fields = ['created_by', 'trip', 'created_at']

    def create(self, validated_data):
        options_data = self.initial_data.get('options', [])
        poll = Poll.objects.create(**validated_data)
        for option_text in options_data:
            PollOption.objects.create(poll=poll, text=option_text)
        return poll

class ChatMessageSerializer(serializers.ModelSerializer):
    user = UserSerializer(read_only=True)

    class Meta:
        model = ChatMessage
        fields = ['id', 'user', 'message', 'timestamp']
        read_only_fields = ['user', 'trip']

class ExpenseSplitSerializer(serializers.ModelSerializer):
    user_email = serializers.EmailField(source='user.email', read_only=True)
    
    class Meta:
        model = ExpenseSplit
        fields = ['id', 'user', 'user_email', 'amount_owed']

class ExpenseSerializer(serializers.ModelSerializer):
    payer = UserSerializer(read_only=True)
    splits = ExpenseSplitSerializer(many=True)

    class Meta:
        model = Expense
        fields = ['id', 'title', 'amount', 'payer', 'date', 'splits', 'split_count', 'trip', 'created_at']
        read_only_fields = ['payer', 'trip', 'created_at']

    def create(self, validated_data):
        splits_data = validated_data.pop('splits')
        expense = Expense.objects.create(**validated_data)
        for split_data in splits_data:
            ExpenseSplit.objects.create(expense=expense, **split_data)
        return expense
