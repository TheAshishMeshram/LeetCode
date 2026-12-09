import heapq
from typing import List

class Solution:
    def getSkyline(self, buildings: List[List[int]]) -> List[List[int]]:
        events = []
        for l, r, h in buildings:
            events.append((l, -h, r))  # Start event
            events.append((r, 0, 0))   # End event
        events.sort()
        
        res = [[0, 0]]
        heap = [(0, float('inf'))]  # (-height, right_edge)
        
        for x, neg_h, r in events:
            while heap[0][1] <= x:
                heapq.heappop(heap)
            if neg_h != 0:
                heapq.heappush(heap, (neg_h, r))
            if res[-1][1] != -heap[0][0]:
                res.append([x, -heap[0][0]])
                
        return res[1:]
