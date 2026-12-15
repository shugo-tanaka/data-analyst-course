'''
Given two strings ransomNote and magazine, return true if ransomNote can be constructed by using the letters from magazine and false otherwise.

Each letter in magazine can only be used once in ransomNote.
'''


class Solution:
    def canConstruct(self, ransomNote: str, magazine: str) -> bool:
        dict = {}
        for char in magazine:
            if char in dict:
                dict[char] += 1
            else:
                dict[char] = 1
        
        for char in ransomNote:
            if char not in dict or dict[char] == 0:
                return False
            else:
                dict[char] -= 1
        
        return True