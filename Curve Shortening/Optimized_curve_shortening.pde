ArrayList<curve> completedCurves = new ArrayList<>();
curve currCurve = null;
int gap = 7;
float flowSpeed = 1;
boolean mouseDown = false;
boolean flowing = true;

void setup() {
  size(800, 600);
}

void draw() {
  background(235, 228, 218);
  for (int i = completedCurves.size() - 1; i >= 0; i--) {
    curve c = completedCurves.get(i);
    if (flowing) {
      c.prunePoints();
      c.flowCurve();
    }
    c.displayCurve();
    if (c.flowDone()) {
      completedCurves.remove(i);
    }
  }
  if (currCurve != null) {
    currCurve.displayCurve();
  }
  if (mouseDown) {
    if (currCurve == null) {
      currCurve = new curve(new PVector((float)mouseX, (float)mouseY));
    }
    else {
      currCurve.drawCurve();
    }
  }
}

void mousePressed() {
  mouseDown = true;
}

void mouseReleased() {
  mouseDown = false;
  if (currCurve != null) {
    boolean completed = currCurve.tryToCompleteCurve();
    if (completed) {
      completedCurves.add(currCurve);
      currCurve = null;
    }
  }
}

void keyPressed() {
  if (key == ' ' & !flowing) {
    flowing = true;
  }
  else if (key == ' ' & flowing) {
    flowing = false;
  }
}

class node {
 node next;
 node previous;
 PVector position;
 PVector velocity;
 
 node(PVector p) {
   next = null;
   previous = null;
   position = p;
   velocity = new PVector(0, 0);
 }
 
 boolean[] delete() {
   boolean[] rets = new boolean[2];
   rets[0] = false;
   rets[1] = false;
   if (next != null && previous != null) {
     next.previous = previous;
     previous.next = next;
     return rets;
   }
   else if (next != null) {
     next.previous = null;
     rets[0] = true;
     rets[1] = false;
   }
   else if (previous != null) {
     previous.next = null;
     rets[0] = false;
     rets[1] = true;
   }
   rets[0] = true;
   rets[1] = true;
   return rets;
 }
}

class curve {
  node head;
  node last;
  boolean completed = false;
  
  curve(PVector initPos) {
    head = new node(initPos);
    last = head;
  }
  
  void displayCurve() {
    if (head == null) {
      return;
    }
    node curr = head;
    while (curr.next != null) {
      line(curr.position.x, curr.position.y, curr.next.position.x, curr.next.position.y);
      //ellipse(curr.position.x, curr.position.y, 1, 1);
      curr = curr.next;
    }
    if (completed) {
      line(head.position.x, head.position.y, last.position.x, last.position.y);
    }
  }
  
  void addPoint(PVector p) {
    node nextNode = new node(p);
    nextNode.previous = last;
    last.next = nextNode;
    last = nextNode;
  }

  void drawCurve() {
    if (head == null) {
      return;
    }
    float xPos = (float)mouseX;
    float yPos = (float)mouseY;
    PVector currPos = new PVector(xPos, yPos);
    populate(currPos);
  }
  
  void flowCurve() {
    if (head == null) {
      return;
    }
    if (head.next == null) {
      return;
    }
    if (head.next.next == null) {
      return;
    }
    node curr = head;
    PVector before = new PVector(0, 0);
    PVector after = new PVector(0, 0);
    PVector avg = new PVector(0, 0);
    PVector direction = new PVector(0, 0);
    while (curr != null) {
      if (curr.next != null) {
        after = curr.next.position;
      }
      else {
        after = head.position;
      }
      if (curr.previous != null) {
        before = curr.previous.position;
      }
      else {
        before = last.position;
      }
      avg = PVector.div(PVector.add(before, after), 2);
      direction = PVector.sub(avg, curr.position);
      curr.velocity = PVector.mult(direction, flowSpeed);
      curr = curr.next;
    }
    curr = head;
    while (curr != null) {
      curr.position = PVector.add(curr.position, curr.velocity);
      curr = curr.next;
    }
  }
  
  void prunePoints() {
    if (head == null) {
      return;
    }
    if (head.next == null) {
      head = null;
      return;
    }
    if (head.next.next == null) {
      head = null;
      return;
    }
    node curr = head;
    PVector before = new PVector(0, 0);
    PVector after = new PVector(0, 0);
    float mag1 = 0;
    float mag2 = 0;
    while (curr != null) {
      if (curr.next != null) {
        after = curr.next.position;
      }
      else {
        after = head.position;
      }
      if (curr.previous != null) {
        before = curr.previous.position;
      }
      else {
        before = last.position;
      }
      mag1 = PVector.sub(curr.position, before).mag();
      mag2 = PVector.sub(curr.position, after).mag();
      if (mag1 + mag2 < 2 * gap) {
        boolean[] isHeadTail = curr.delete();
        boolean isHead = isHeadTail[0];
        boolean isTail = isHeadTail[1];
        if (isHead) {
          if (curr.next != null) {
            head = curr.next;
          }
        }
        if (isTail) {
          if (curr.previous != null) {
            last = curr.previous;
          }
        }
      }
      curr = curr.next;
    }
  }
  
  boolean tryToCompleteCurve() {
    float dist = (PVector.sub(head.position, last.position)).mag();
    if (dist <= 20) {
      currCurve.completed = true;
      return true;
    }
    return false;
  }
  
  void populate(PVector pos) {
    PVector currPos = last.position;
    PVector direction = PVector.sub(pos, currPos);
    float dist = direction.mag();
    direction.normalize();
    int mult = (int)(dist/gap);
    if (mult == 0) {
      return;
    }
    for (int i = 1; i < mult + 1; i++) {
      addPoint(PVector.add(currPos, PVector.mult(direction, i * gap)));
    }
  }
  
  boolean flowDone() {
    return head == null;
  }
}
