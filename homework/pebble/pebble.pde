int[][] w = {
  { 6,  7, 12, -5, 5,  3, 11, 3},
  {-8, 10, 14,  9, 7, 13,  8, 5},
  {11, 12,  7,  4, 8, -2,  9, 4}
};

boolean[][] ok = {
 {false, true, true, false},
 {true, false, true, true},
 {true, true, false, false},
 {false, true, false, false}
};

int[][] peb = new int[8][4];

void setup()
{
  for (int p = 0; p < 4; p++)
  {
    peb[0][p] = score(0, p);
  }
  
  for (int i = 1; i < 8; i++)
  {
    for (int p = 0; p < 4; p++)
    {
      int best = -999999;
      for (int q = 0; q < 4; q++)
      {
        if (ok[p][q] && peb[i-1][q] > best)
        {
          best = peb[i-1][q];
        }
      }
      peb[i][p] = score(i, p) + best;
    }
  }
  
  for (int i = 0; i < 8; i++) {
    for (int p = 0; p < 4; p++) {
      print(peb[i][p] + " ");
    }
    println();
  }

  int answer = -999999;
  for (int p = 0; p < 4; p++) {
    if (peb[7][p] > answer) {
      answer = peb[7][p];
    }
  }
  println("answer = " + answer);
}

int score(int i, int p)
{
  if (p == 0) return w[0][i];
  if (p == 1) return w[1][i];
  if (p == 2) return w[2][i];
  return w[0][i] + w[2][i];
}
