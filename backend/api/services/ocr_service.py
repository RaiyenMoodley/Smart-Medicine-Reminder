"""
OCR Service for extracting text from medicine images.
"""
import pytesseract
from PIL import Image
import re
from typing import Dict, Optional, Tuple


class OCRService:
    """Service for OCR text extraction and medicine parsing."""
    
    # Common medicine forms
    FORM_KEYWORDS = {
        'tablet': ['tablet', 'tab', 'tabs'],
        'capsule': ['capsule', 'cap', 'caps'],
        'syrup': ['syrup', 'suspension', 'liquid'],
        'injection': ['injection', 'injectable', 'inject'],
        'cream': ['cream', 'ointment'],
        'drops': ['drops', 'eye drops', 'ear drops'],
        'spray': ['spray', 'nasal spray'],
    }
    
    # Common strength patterns
    STRENGTH_PATTERNS = [
        r'(\d+(?:\.\d+)?)\s*(mg|g|ml|mcg|µg|iu|units)',
        r'(\d+(?:\.\d+)?)\s*%',
    ]
    
    @staticmethod
    def extract_text(image_path: str) -> str:
        """
        Extract text from image using Tesseract OCR.
        
        Args:
            image_path: Path to the image file
            
        Returns:
            Extracted text string
        """
        try:
            image = Image.open(image_path)
            # Preprocess image for better OCR results
            # Convert to RGB if necessary
            if image.mode != 'RGB':
                image = image.convert('RGB')
            
            # Extract text
            text = pytesseract.image_to_string(image, lang='eng')
            return text.strip()
        except Exception as e:
            raise Exception(f"OCR extraction failed: {str(e)}")
    
    @staticmethod
    def parse_medicine_info(ocr_text: str) -> Tuple[Dict[str, Optional[str]], int]:
        """
        Parse medicine information from OCR text.
        
        Args:
            ocr_text: Raw OCR extracted text
            
        Returns:
            Tuple of (parsed_info dict, confidence_score)
        """
        parsed_info = {
            'name': None,
            'strength': None,
            'form': None,
            'manufacturer': None,
        }
        
        if not ocr_text:
            return parsed_info, 0
        
        text_lower = ocr_text.lower()
        lines = [line.strip() for line in ocr_text.split('\n') if line.strip()]
        
        # Extract strength
        strength = OCRService._extract_strength(ocr_text)
        if strength:
            parsed_info['strength'] = strength
        
        # Extract form
        form = OCRService._extract_form(text_lower)
        if form:
            parsed_info['form'] = form
        
        # Extract medicine name (usually first significant line)
        name = OCRService._extract_name(lines, text_lower)
        if name:
            parsed_info['name'] = name
        
        # Extract manufacturer (often contains "pharma", "ltd", "inc", etc.)
        manufacturer = OCRService._extract_manufacturer(lines)
        if manufacturer:
            parsed_info['manufacturer'] = manufacturer
        
        # Calculate confidence score
        confidence = OCRService._calculate_confidence(parsed_info, ocr_text)
        
        return parsed_info, confidence
    
    @staticmethod
    def _extract_strength(text: str) -> Optional[str]:
        """Extract strength from text."""
        for pattern in OCRService.STRENGTH_PATTERNS:
            matches = re.findall(pattern, text, re.IGNORECASE)
            if matches:
                # Return the first significant match
                match = matches[0]
                if isinstance(match, tuple):
                    return f"{match[0]}{match[1]}"
                return match
        return None
    
    @staticmethod
    def _extract_form(text_lower: str) -> Optional[str]:
        """Extract medicine form from text."""
        for form, keywords in OCRService.FORM_KEYWORDS.items():
            for keyword in keywords:
                if keyword in text_lower:
                    return form
        return None
    
    @staticmethod
    def _extract_name(lines: list, text_lower: str) -> Optional[str]:
        """Extract medicine name from text."""
        # Common patterns: medicine name is usually in the first few lines
        # and doesn't contain common non-name words
        skip_words = ['tablet', 'capsule', 'syrup', 'mg', 'g', 'ml', 'pharma', 
                     'ltd', 'inc', 'manufactured', 'by', 'for', 'the']
        
        for line in lines[:5]:  # Check first 5 lines
            line_lower = line.lower()
            # Skip lines that are mostly numbers or very short
            if len(line) < 3 or line.isdigit():
                continue
            
            # Skip lines with too many skip words
            skip_count = sum(1 for word in skip_words if word in line_lower)
            if skip_count > 2:
                continue
            
            # If line contains strength, it might be the name line
            if any(re.search(pattern, line, re.IGNORECASE) for pattern in OCRService.STRENGTH_PATTERNS):
                # Extract name part (before strength)
                for pattern in OCRService.STRENGTH_PATTERNS:
                    match = re.search(pattern, line, re.IGNORECASE)
                    if match:
                        name_part = line[:match.start()].strip()
                        if name_part and len(name_part) > 2:
                            return name_part
            
            # If line looks like a name (reasonable length, not all caps)
            if 3 <= len(line) <= 50 and not line.isupper():
                return line
        
        return None
    
    @staticmethod
    def _extract_manufacturer(lines: list) -> Optional[str]:
        """Extract manufacturer name from text."""
        manufacturer_keywords = ['pharma', 'pharmaceuticals', 'ltd', 'inc', 
                                'manufactured', 'by', 'company']
        
        for line in lines:
            line_lower = line.lower()
            if any(keyword in line_lower for keyword in manufacturer_keywords):
                # Clean up the line
                cleaned = re.sub(r'\b(manufactured|by|for|the)\b', '', line_lower, flags=re.IGNORECASE)
                cleaned = cleaned.strip()
                if cleaned and len(cleaned) > 2:
                    return cleaned.title()
        
        return None
    
    @staticmethod
    def _calculate_confidence(parsed_info: Dict, ocr_text: str) -> int:
        """
        Calculate confidence score (0-100) based on extracted information.
        
        Scoring:
        - Name found: +40
        - Strength found: +30
        - Form found: +20
        - Manufacturer found: +10
        - OCR text length (more text = higher confidence): up to +10
        """
        confidence = 0
        
        if parsed_info['name']:
            confidence += 40
        if parsed_info['strength']:
            confidence += 30
        if parsed_info['form']:
            confidence += 20
        if parsed_info['manufacturer']:
            confidence += 10
        
        # Bonus for longer OCR text (more information extracted)
        text_length_bonus = min(len(ocr_text) / 100, 10)
        confidence += int(text_length_bonus)
        
        return min(confidence, 100)

