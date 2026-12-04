class Solution:
    def generateMatrix(self, n: int) -> list[list[int]]:
        mat = [[0] * n for _ in range(n)]
        top, bottom, left, right = 0, n - 1, 0, n - 1
        num = 1
        while left <= right and top <= bottom:
            for c in range(left, right + 1):
                mat[top][c] = num
                num += 1
            top += 1
            for r in range(top, bottom + 1):
                mat[r][right] = num
                num += 1
            right -= 1
            for c in range(right, left - 1, -1):
                mat[bottom][c] = num
                num += 1
            bottom -= 1
            for r in range(bottom, top - 1, -1):
                mat[r][left] = num
                num += 1
            left += 1
        return mat