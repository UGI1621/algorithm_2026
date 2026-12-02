import java.util.*;

// ===== 최소 신장 트리 (MST) - 크루스칼 알고리즘 =====
// 그래프: 노드 0 ~ 5 (6개), 무방향 가중치 간선

void setup() {
  int n = 6;
  ArrayList<Edge> edges = new ArrayList<Edge>();
  edges.add(new Edge(0, 1, 4));
  edges.add(new Edge(0, 2, 4));
  edges.add(new Edge(1, 2, 2));
  edges.add(new Edge(1, 3, 5));
  edges.add(new Edge(2, 3, 5));
  edges.add(new Edge(3, 5, 7));
  edges.add(new Edge(4, 5, 1));
  edges.add(new Edge(2, 4, 8));   // 무거운 간선들 (MST 완성 후라 안 보게 됨)
  edges.add(new Edge(3, 4, 9));

  ArrayList<Edge> mst = kruskal(n, edges);

  println("MST Edges:");
  int total = 0;
  for (Edge e : mst) {
    println("  " + e);
    total += e.w;
  }
  println("Total MST Weight: " + total);
}

// ---------- 간선 ----------
class Edge implements Comparable<Edge> {
  int u, v, w;

  Edge(int u, int v, int w) {
    this.u = u;
    this.v = v;
    this.w = w;
  }

  // 가중치 오름차순, 같으면 u, v 순 (출력 순서 고정용)
  int compareTo(Edge o) {
    if (w != o.w) return w - o.w;
    if (u != o.u) return u - o.u;
    return v - o.v;
  }

  String toString() {
    return "(" + u + " - " + v + ", w=" + w + ")";
  }
}

// ---------- 유니온 파인드 ----------
class UnionFind {
  int[] parent;

  UnionFind(int n) {
    parent = new int[n];
    for (int i = 0; i < n; i++) parent[i] = i;   // 처음엔 모두 자기 자신이 대표
  }

  // x가 속한 그룹의 대표 찾기 (경로 압축)
  int find(int x) {
    if (parent[x] != x) parent[x] = find(parent[x]);
    return parent[x];
  }

  // 두 그룹 합치기. 이미 같은 그룹이면 false (= 사이클 생김)
  boolean union(int a, int b) {
    int ra = find(a);
    int rb = find(b);
    if (ra == rb) return false;
    parent[rb] = ra;
    return true;
  }
}

// ---------- 크루스칼 ----------
ArrayList<Edge> kruskal(int n, ArrayList<Edge> edges) {
  ArrayList<Edge> sortedEdges = new ArrayList<Edge>(edges);
  Collections.sort(sortedEdges);               // 1. 가벼운 간선부터 정렬

  UnionFind uf = new UnionFind(n);
  ArrayList<Edge> mst = new ArrayList<Edge>();

  for (Edge e : sortedEdges) {
    if (uf.union(e.u, e.v)) {                  // 2. 사이클 안 생기면 선택
      mst.add(e);
      println("Select " + e);
      if (mst.size() == n - 1) break;          // 3. 간선 n-1개면 완성
    } else {
      println("Skip (cycle) " + e);
    }
  }

  return mst;
}
