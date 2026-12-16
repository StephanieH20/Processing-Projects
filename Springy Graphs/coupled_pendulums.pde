import java.util.*;

ArrayList<vertex> vertices = new ArrayList<>();
HashSet<edge> edges = new HashSet<>();
int id_count = 0;

int mode = 0; //0 for edit, 1 for making edge, 2 for move
boolean anySelected = false;
boolean canCreate = true;
boolean mouseDown = false;
vertex selectedVertex;
vertex toSelectedVertex;
int selectedId = -1;

float springConstant = 0.2;
float dampingCoefficient = 0.3;
float airResistance = 0.05;

void setup() {
  size(800, 600);
}

void draw() {
  background(200);
  if (mode == 2) {
    if (mouseDown && anySelected) {
      selectedVertex.x = mouseX;
      selectedVertex.y = mouseY;
    }
    else if (!mouseDown) {
      anySelected = false;
      if (selectedVertex != null) {
        selectedVertex.selected = false;
        selectedVertex = null;
      }
    }
    else {
      anySelected = false;
      for (vertex v : vertices) {
        boolean sel = v.checkSelected();
        if (sel && !anySelected) {
          anySelected = true;
          selectedVertex = v;
          selectedId = v.id;
        }  
      }
    }
    update();
  }
  if (mode == 0) {
    anySelected = false;
    canCreate = true;
    for (vertex v : vertices) {
      boolean sel = v.checkSelected();
      boolean canC = v.canCreate();
      if (sel && !anySelected) {
        anySelected = true;
        selectedVertex = v;
        selectedId = v.id;
      }  
      if (!canC) {
        canCreate = false;
      }
    }
    if (mouseDown && anySelected) {
      mode = 1;
    }
    if (!anySelected) {
      selectedVertex = null;
    }
  }
  if (mode == 1) {
    strokeWeight(3);
    stroke(0);
    line(selectedVertex.x, selectedVertex.y, mouseX, mouseY);
    for (vertex v : vertices) {
      if (v.id == selectedId) {
        continue;
      }
      boolean sel = v.checkSelected();
      if (!mouseDown && sel) {
        edges.add(new edge(selectedVertex, v));
      }
    }
    if (!mouseDown) {
      mode = 0;
    }
  }
  display();
}

void update() {
  for (edge e : edges) {
    e.update();
  }
  for (vertex v : vertices) {
    v.update();
  }
}

void display() {
  for (edge e : edges) {
    e.display();
  }
  for (vertex v : vertices) {
    v.display();
  }
}

void mousePressed() {
  mouseDown = true;
  if (mode == 0) {
    if (canCreate) {
      vertices.add(new vertex(mouseX, mouseY, id_count));
      id_count += 1;
    }
  }
}

void mouseReleased() {
  mouseDown = false;
}

void keyPressed() {
  if (key == ' ' & mode == 0) {
    mode = 2;
    selectedVertex = null;
    toSelectedVertex = null;
    selectedId = -1;
    
  }
  else if (key == ' ' & mode == 2) {
    mode = 0;
  }
}

float distance(float x1, float y1, float x2, float y2) {
  return sqrt(((x1-x2)*(x1-x2) + (y1-y2)*(y1-y2)));
}

boolean isNear(float x1, float y1, float x2, float y2, float threshold) {
    return distance(x1, y1, x2, y2) <= threshold;
}

class vertex {
  float x;
  float y;
  float vx;
  float vy;
  float ax;
  float ay;
  color c;
  boolean canMove;
  int id;

  boolean selected;
  float radius;
  
  vertex(float x_pos, float y_pos, int id_) {
    x = x_pos;
    y = y_pos;
    radius = 25;
    c = color(random(255), random(255), random(255));
    selected = false;
    id = id_;
    canMove = true;
    
    vx = 0;
    vy = 0;
    ax = 0;
    ay = 0;
  }
  
  void update() {
    if (selected) {
      canMove = false;
      vx = 0;
      vy = 0;
      ax = 0;
      ay = 0;
    }
    else if (x - radius >= 0 && x + radius <= width && y - radius >= 0 && y + radius <= height) {
      vx += ax;
      vy += ay;
      canMove = true;
    }
    else {
      canMove = false;
      if (x - radius < 0) {
        x = radius;
        vx = 0.5 * abs(vx);
      }
      if (x + radius > width) {
        x = width - radius;
        vx = -0.5 * abs(vx);
      }
      if (y - radius < 0) {
        y = radius;
        vy = 0.5 * abs(vy);
      }
      if (y + radius > height) {
        y = height - radius;
        vy = -0.5 * abs(vy);
      }
    }
    vx += -airResistance * Math.signum(vx);
    vy += -airResistance * Math.signum(vy);
    x += vx;
    y += vy;
    ax = 0;
    ay = 0;
  }
  
  void display() {
    if (selected) {
      strokeWeight(3);
      stroke(0, 200, 0);
    }
    else {
      noStroke();
    }
    fill(c);
    ellipse(x, y, radius * 2, radius * 2);
  }
  
  boolean checkSelected() {
    boolean isnear = isNear(x, y, mouseX, mouseY, radius);
    if (isnear) {
      selected = true;
    }
    else if (selected) {
      selected = false;
    }
    return isnear;
  }
  
  boolean canCreate() {
    boolean canCreat = !isNear(x, y, mouseX, mouseY, radius * 2 * 1.2);
    return canCreat;
  }
}

class edge {
  vertex a;
  vertex b;
  float len;
  float displacement;
  
  edge(vertex v1, vertex v2) {
    a = v1;
    b = v2;
    len = distance(v1.x, v1.y, v2.x, v2.y);
    displacement = 0;
  }
  
  @Override
  public boolean equals(Object o) {
    if (getClass() != o.getClass()) {
      return false;
    }
    return ((a.id == ((edge)o).a.id && b.id == ((edge)o).b.id) || (a.id == ((edge)o).b.id && b.id == ((edge)o).a.id));
  }
  
  @Override
  public int hashCode() {
    int max = a.id;
    int min = b.id;
    if (b.id > a.id) {
      max = b.id;
      min = a.id;
    }
    return Objects.hash(min, max);
  }
  
  void update() {
    float d = distance(a.x, a.y, b.x, b.y) - len;
    float stretch_velocity = d - displacement;
    displacement = d;
    float tension = (displacement * springConstant) + (stretch_velocity * dampingCoefficient);
    
    float a_dir = atan2(b.y - a.y, b.x - a.x);
    float b_dir = atan2(a.y - b.y, a.x - b.x);
    
    if (!a.canMove && b.canMove) {
      b.ax += tension * cos(b_dir);
      b.ay += tension * sin(b_dir);
    }
    
    else if (a.canMove && !b.canMove) {
      a.ax += tension * cos(a_dir);
      a.ay += tension * sin(a_dir);
    }
    
    else if (a.canMove && b.canMove) {
      a.ax += tension/2 * cos(a_dir);
      a.ay += tension/2 * sin(a_dir);
      b.ax += tension/2 * cos(b_dir);
      b.ay += tension/2 * sin(b_dir);
    }
  }
  
  void display() {
    strokeWeight(3);
    stroke(0);
    line(a.x, a.y, b.x, b.y);
  }
}
