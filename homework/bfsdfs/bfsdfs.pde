import java.util.*;

// 그래프 (무방향, 인접 리스트)
//
//        0
//       / \
//      1   2
//     / \   \
//    3   4   5
//        |
//        6
int numNodes = 7;
ArrayList<ArrayList<Integer>> adj = new ArrayList<ArrayList<Integer>>();

void setup() {
  for (int i = 0; i < numNodes; i++) {
    adj.add(new ArrayList<Integer>());
  }
  addEdge(0, 1);
  addEdge(0, 2);
  addEdge(1, 3);
  addEdge(1, 4);
  addEdge(2, 5);
  addEdge(4, 6);

  int start = 0;
  println("Start Node: " + start);
  println("BFS Order: " + bfsOrder(start));
  println("DFS Order (Stack): " + dfsStackOrder(start));
  println("DFS Order (Recursive): " + dfsRecursiveOrder(start));
}

// 양쪽 방향으로 간선 추가
void addEdge(int a, int b) {
  adj.get(a).add(b);
  adj.get(b).add(a);
}

// 1. BFS - 큐 사용
ArrayList<Integer> bfsOrder(int start) {
  ArrayList<Integer> order = new ArrayList<Integer>();
  boolean[] visited = new boolean[numNodes];
  ArrayDeque<Integer> queue = new ArrayDeque<Integer>();

  visited[start] = true;      // 큐에 넣을 때 방문 표시
  queue.add(start);

  while (!queue.isEmpty()) {
    int cur = queue.poll();
    order.add(cur);

    ArrayList<Integer> neighbors = adj.get(cur);
    for (int i = 0; i < neighbors.size(); i++) {
      int next = neighbors.get(i);
      if (!visited[next]) {
        visited[next] = true;
        queue.add(next);
      }
    }
  }
  return order;
}

// 2. DFS - 스택 사용
ArrayList<Integer> dfsStackOrder(int start) {
  ArrayList<Integer> order = new ArrayList<Integer>();
  boolean[] visited = new boolean[numNodes];
  ArrayDeque<Integer> stack = new ArrayDeque<Integer>();

  stack.push(start);

  while (!stack.isEmpty()) {
    int cur = stack.pop();
    if (visited[cur]) continue;   // 꺼낼 때 방문 표시
    visited[cur] = true;
    order.add(cur);

    // 거꾸로 넣어야 작은 번호가 먼저 꺼내짐 (재귀 DFS와 같은 순서)
    ArrayList<Integer> neighbors = adj.get(cur);
    for (int i = neighbors.size() - 1; i >= 0; i--) {
      int next = neighbors.get(i);
      if (!visited[next]) {
        stack.push(next);
      }
    }
  }
  return order;
}

// 3. DFS - 재귀 래퍼
ArrayList<Integer> dfsRecursiveOrder(int start) {
  ArrayList<Integer> order = new ArrayList<Integer>();
  boolean[] visited = new boolean[numNodes];
  dfsRecursive(start, visited, order);
  return order;
}

// 4. DFS - 실제 재귀 함수
void dfsRecursive(int cur, boolean[] visited, ArrayList<Integer> order) {
  visited[cur] = true;
  order.add(cur);

  ArrayList<Integer> neighbors = adj.get(cur);
  for (int i = 0; i < neighbors.size(); i++) {
    int next = neighbors.get(i);
    if (!visited[next]) {
      dfsRecursive(next, visited, order);
    }
  }
}
