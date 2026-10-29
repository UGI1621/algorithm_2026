import java.util.ArrayList;

// ================= 단계 기록 =================
class Step {
  ArrayList<String> stack;  // 이 동작 직전의 스택 (index 0 = 바닥)
  String result;            // 이 동작 직전의 결과
  String action;            // operand, push, pop, discard, done, error
  String token;
  int s, e;                 // 입력 문자열에서 현재 토큰 위치
  String msg;

  Step(ArrayList<String> stack, String result, String action,
       String token, int s, int e, String msg) {
    this.stack = stack; this.result = result; this.action = action;
    this.token = token; this.s = s; this.e = e; this.msg = msg;
  }
}

ArrayList<Step> steps = new ArrayList<Step>();
ArrayList<String> st = new ArrayList<String>();  // 변환용 스택
String res = "";

void record(String action, String token, int s, int e, String msg) {
  steps.add(new Step(new ArrayList<String>(st), res, action, token, s, e, msg));
}

String top()    { return st.get(st.size() - 1); }
String popTop() { return st.remove(st.size() - 1); }

int prec(String op) {
  if (op.equals("+") || op.equals("-")) return 1;
  if (op.equals("*") || op.equals("/")) return 2;
  return 0;  // "("
}

void build(String in) {
  steps.clear(); st.clear(); res = "";
  int n = in.length();
  int i = 0;

  while (i < n) {
    char c = in.charAt(i);
    if (c == ' ') { i++; continue; }

    if (Character.isDigit(c)) {
      int s = i;
      while (i < n && Character.isDigit(in.charAt(i))) i++;
      String num = in.substring(s, i);
      record("operand", num, s, i, "피연산자 " + num + " → 결과로");
      res += num + " ";
      continue;
    }

    String tok = str(c);
    if (c == '(') {
      record("push", tok, i, i + 1, "'(' push");
      st.add(tok);
    }
    else if (c == ')') {
      while (!st.isEmpty() && !top().equals("(")) {
        String t = top();
        record("pop", t, i, i + 1, "')' 만남: " + t + " pop → 결과로");
        popTop(); res += t + " ";
      }
      if (st.isEmpty()) { record("error", tok, i, i + 1, "에러: 짝이 없는 ')'"); return; }
      record("discard", "(", i, i + 1, "'(' 꺼내서 버림");
      popTop();
    }
    else if (prec(tok) > 0) {
      while (!st.isEmpty() && prec(top()) >= prec(tok)) {
        String t = top();
        record("pop", t, i, i + 1, t + " 우선순위 >= " + tok + " 이므로 " + t + " pop");
        popTop(); res += t + " ";
      }
      record("push", tok, i, i + 1, tok + " push");
      st.add(tok);
    }
    else {
      record("error", tok, i, i + 1, "에러: 알 수 없는 문자 '" + c + "'");
      return;
    }
    i++;
  }

  while (!st.isEmpty()) {
    String t = top();
    if (t.equals("(")) { record("error", t, n, n, "에러: 짝이 없는 '('"); return; }
    record("pop", t, n, n, "입력 끝: 남은 " + t + " pop");
    popTop(); res += t + " ";
  }
  record("done", "", n, n, "완료!");
}

// ================= 애니메이션 =================
String input = "";
int cur = -1;           // 현재 단계 (-1 = 입력 중)
float t = 0;            // 단계 진행도: 0~1 이동, 1~1.5 잠깐 대기
boolean playing = false;
float speed = 0.03;     // 클수록 빨라짐

final float INPUT_X = 100, INPUT_Y = 50;
final int BOX_W = 70, BOX_H = 40;
final int STACK_X = 120, STACK_BOTTOM = 440;
final int RES_X = 300, RES_Y = 260;

void setup() {
  size(800, 500);
  textFont(createFont("Monospaced", 20));
}

void draw() {
  background(250);

  t += speed;
  if (t > 1.5) {
    if (playing && cur >= 0 && cur < steps.size() - 1) { cur++; t = 0; }
    else t = 1.5;
  }

  Step s = (cur >= 0) ? steps.get(cur) : null;
  float e = easeOut(constrain(t, 0, 1));

  drawInput(s);
  drawStack(s, e);
  drawResult(s, e);

  fill(120); textSize(14);
  text("Enter: 실행   Space: 일시정지/재생   ←/→: 한 단계씩   Backspace: 지우기", 20, 490);
  textSize(20);
}

float easeOut(float x) { return 1 - pow(1 - x, 3); }

float boxY(int k) { return STACK_BOTTOM - (k + 1) * BOX_H; }

void drawBox(String label, float x, float y, float alpha) {
  stroke(0, alpha);
  if (label.equals("(")) fill(220, alpha);
  else if (prec(label) > 0) fill(150, 200, 255, alpha);
  else fill(180, 235, 180, alpha);
  rect(x, y, BOX_W, BOX_H, 6);
  fill(0, alpha);
  textAlign(CENTER, CENTER);
  text(label, x + BOX_W / 2, y + BOX_H / 2);
  textAlign(LEFT, BASELINE);
}

void drawInput(Step s) {
  fill(0);
  text("입력:", 20, INPUT_Y);

  // 현재 읽고 있는 토큰 하이라이트
  if (s != null && s.e > s.s) {
    float hx = INPUT_X + textWidth(input.substring(0, s.s));
    float hw = textWidth(input.substring(s.s, s.e));
    noStroke(); fill(255, 220, 100);
    rect(hx - 2, INPUT_Y - 22, hw + 4, 30, 4);
  }
  fill(0);
  text(input + (cur < 0 ? "_" : ""), INPUT_X, INPUT_Y);

  if (s != null) {
    fill(s.action.equals("error") ? color(200, 0, 0) : color(40, 80, 200));
    text(s.msg, 20, INPUT_Y + 45);
  }
}

void drawStack(Step s, float e) {
  // 스택 통
  stroke(0); strokeWeight(2);
  line(STACK_X - 5, 150, STACK_X - 5, STACK_BOTTOM + 5);
  line(STACK_X + BOX_W + 5, 150, STACK_X + BOX_W + 5, STACK_BOTTOM + 5);
  line(STACK_X - 5, STACK_BOTTOM + 5, STACK_X + BOX_W + 5, STACK_BOTTOM + 5);
  strokeWeight(1);
  fill(0);
  text("stack", STACK_X + 7, STACK_BOTTOM + 30);

  if (s == null) return;
  int n = s.stack.size();
  boolean leaving = s.action.equals("pop") || s.action.equals("discard");

  for (int k = 0; k < n; k++) {
    if (leaving && k == n - 1) continue;  // 빠져나가는 칸은 따로 그림
    drawBox(s.stack.get(k), STACK_X, boxY(k), 255);
  }

  if (s.action.equals("push")) {
    // 위에서 떨어지며 들어옴
    drawBox(s.token, STACK_X, lerp(110, boxY(n), e), 255);
  }
  if (s.action.equals("discard")) {
    // '('는 위로 올라가며 사라짐
    drawBox(s.stack.get(n - 1), STACK_X, boxY(n - 1) - 120 * e, 255 * (1 - e));
  }
}

void drawResult(Step s, float e) {
  fill(0);
  text("결과:", RES_X, RES_Y - 50);
  if (s == null) return;

  boolean flying = s.action.equals("operand") || s.action.equals("pop");
  String shown = s.result;
  if (flying && t >= 1) shown += s.token + " ";

  fill(s.action.equals("done") ? color(0, 150, 0) : color(0));
  text(shown, RES_X, RES_Y);

  // 피연산자는 입력에서, 연산자는 스택에서 결과 자리로 날아감
  if (flying && t < 1) {
    float fx, fy;
    if (s.action.equals("operand")) {
      fx = INPUT_X + textWidth(input.substring(0, s.s));
      fy = INPUT_Y - 28;
    } else {
      fx = STACK_X;
      fy = boxY(s.stack.size() - 1);
    }
    float tx = RES_X + textWidth(s.result);
    float ty = RES_Y - 28;
    drawBox(s.token, lerp(fx, tx, e), lerp(fy, ty, e), 255);
  }
}

void keyPressed() {
  if (key == CODED) {
    if (cur < 0) return;
    if (keyCode == RIGHT && cur < steps.size() - 1) { cur++; t = 0; playing = false; }
    if (keyCode == LEFT  && cur > 0)                { cur--; t = 0; playing = false; }
    return;
  }
  if (key == ENTER || key == RETURN) {
    if (input.length() == 0) return;
    build(input);
    cur = 0; t = 0; playing = true;
  }
  else if (key == ' ' && cur >= 0) {
    playing = !playing;            // 재생 중엔 Space = 일시정지
  }
  else if (key == BACKSPACE) {
    cur = -1;                      // 수정하면 다시 입력 모드로
    if (input.length() > 0) input = input.substring(0, input.length() - 1);
  }
  else {
    cur = -1;
    input += key;
  }
}
