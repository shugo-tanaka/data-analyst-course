'''
Determine if a 9 x 9 Sudoku board is valid. Only the filled cells need to be validated according to the following rules:

Each row must contain the digits 1-9 without repetition.
Each column must contain the digits 1-9 without repetition.
Each of the nine 3 x 3 sub-boxes of the grid must contain the digits 1-9 without repetition.
Note:

A Sudoku board (partially filled) could be valid but is not necessarily solvable.
Only the filled cells need to be validated according to the mentioned rules.
'''

class Solution:
    def isValidSudoku(self, board: list[list[str]]) -> bool:
        col_check = [[] for col in range(9)]
        box_check = [[[],[],[]] for row in range(3)]

        for i in range(9):
            for j in range(9):
                curr = board[i][j]
                if curr != '.':
                    if curr in board[i][j+1:]:
                        return False
                    if curr in col_check[j]:
                        return False
                    if curr in box_check[i//3][j//3]:
                        return False
                    
                    col_check[j].append(curr)
                    box_check[i//3][j//3].append(curr)
        
        return True