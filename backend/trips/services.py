"""
Service to generate AI images for trip locations using Unsplash API
"""

import logging

logger = logging.getLogger(__name__)

class ImageGenerationService:
    """Generate location-based images for trips"""
    
    # Unsplash API (free tier) - you can replace with actual AI image generation API
    UNSPLASH_API = "https://source.unsplash.com/800x600/"
    
    @staticmethod
    def generate_image_for_location(location_name):
        """
        Generate an AI image URL for a given location using Pollinations.ai
        This provides true generative AI images matching the specific location description.
        """
        try:
            import urllib.parse
            import random
            
            # Clean up location name
            clean_location = location_name.strip()
            if not clean_location:
                clean_location = "Start your adventure"
            
            # Create a rich descriptive prompt for better AI results
            # Randomizing slightly to give unique results each time
            styles = [
                "cinematic lighting, 8k resolution, photorealistic, vibrant colors, travel photography",
                "golden hour, majestic, wide angle, highly detailed, professional photography",
                "dramatic atmosphere, stunning view, architectural marvel, national geographic style_hd"
            ]
            selected_style = random.choice(styles)
            
            prompt = f"{clean_location} famous landmark, {selected_style}"
            
            # URL encode the prompt
            encoded_prompt = urllib.parse.quote(prompt)
            
            # Use Pollinations.ai (Direct Gen Endpoint)
            # This avoids 302 redirects which can cause issues in some clients
            # Format: https://gen.pollinations.ai/image/{prompt}?width={w}&height={h}&nologo=true
            seed = random.randint(1, 10000)
            image_url = f"https://gen.pollinations.ai/image/{encoded_prompt}?width=1280&height=720&nologo=true&seed={seed}&model=flux"
            
            print(f"DEBUG: Generated AI URL: {image_url}")
            logger.info(f"Generated AI image for '{location_name}': {image_url}")
            return image_url
            
        except Exception as e:
            print(f"DEBUG: Error in image generation: {e}")
            logger.error(f"Error generating image for '{location_name}': {e}")
            # Fallback to a reliable generic travel image
            return "https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800&q=80"
    
    @staticmethod
    def extract_location_from_title(title):
        """
        Extract location name from trip title
        Examples:
        - "Summer in Paris" -> "Paris"
        - "Manali Trip" -> "Manali"
        - "Weekend at Goa" -> "Goa"
        """
        # Simple extraction - take the last word or most significant word
        # In production, you might use NLP/NER to extract location entities
        
        common_words = ['trip', 'vacation', 'holiday', 'tour', 'visit', 'in', 'at', 'to', 'the', 'a', 'an', 'summer', 'winter', 'weekend']
        words = title.lower().split()
        
        # Filter out common words
        significant_words = [w for w in words if w not in common_words]
        
        if significant_words:
            # Join all significant words to capture multi-word locations like "New York", "Taj Mahal"
            return " ".join([w.capitalize() for w in significant_words])
        
        # Fallback to full title
        return title
