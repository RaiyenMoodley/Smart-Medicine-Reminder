"""
Medicine Parser Service for validating and normalizing medicine data.
"""
import re
from typing import Dict, Optional


class MedicineParser:
    """Service for parsing and validating medicine information."""
    
    @staticmethod
    def normalize_name(name: str) -> str:
        """Normalize medicine name (capitalize, remove extra spaces)."""
        if not name:
            return ""
        # Remove extra spaces and capitalize
        normalized = ' '.join(name.split())
        return normalized.title()
    
    @staticmethod
    def normalize_strength(strength: str) -> Optional[str]:
        """Normalize strength format."""
        if not strength:
            return None
        
        # Remove extra spaces
        strength = ' '.join(strength.split())
        
        # Ensure proper format: number + unit
        match = re.search(r'(\d+(?:\.\d+)?)\s*(mg|g|ml|mcg|µg|iu|units|%)', strength, re.IGNORECASE)
        if match:
            number, unit = match.groups()
            return f"{number}{unit.lower()}"
        
        return strength
    
    @staticmethod
    def validate_form(form: str) -> bool:
        """Validate medicine form."""
        valid_forms = ['tablet', 'capsule', 'syrup', 'injection', 'cream', 'drops', 'spray', 'other']
        return form.lower() in valid_forms
    
    @staticmethod
    def validate_dosage(dosage: str) -> bool:
        """Validate dosage format."""
        if not dosage or len(dosage) > 100:
            return False
        
        # Basic validation: should contain some alphanumeric characters
        if not re.search(r'[a-zA-Z0-9]', dosage):
            return False
        
        return True
    
    @staticmethod
    def validate_reminder_times(times: list) -> bool:
        """Validate reminder time format."""
        if not times or not isinstance(times, list):
            return False
        
        if len(times) > 10:  # Safety limit
            return False
        
        time_pattern = re.compile(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$')
        
        for time_str in times:
            if not isinstance(time_str, str) or not time_pattern.match(time_str):
                return False
        
        return True
    
    @staticmethod
    def parse_medicine_data(data: Dict) -> Dict:
        """Parse and normalize medicine data."""
        parsed = {}
        
        if 'name' in data and data['name']:
            parsed['name'] = MedicineParser.normalize_name(data['name'])
        
        if 'strength' in data and data['strength']:
            parsed['strength'] = MedicineParser.normalize_strength(data['strength'])
        
        if 'form' in data and data['form']:
            form = data['form'].lower()
            if MedicineParser.validate_form(form):
                parsed['form'] = form
            else:
                parsed['form'] = 'other'
        
        if 'manufacturer' in data and data['manufacturer']:
            parsed['manufacturer'] = MedicineParser.normalize_name(data['manufacturer'])
        
        return parsed

