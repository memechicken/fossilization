class Wind {
  // FIELDS
  color wColour;
  PVector startPos, pos, vel;
  
  // CONSTRUCTOR
  Wind() {
    this.wColour = color(random(210,230), random(235,250), random(235,250)); // colour of wind
    this.startPos = new PVector(random(0, width), height*gsRatio - random(0, 200)); // starting position of wind
    this.pos = this.startPos.copy(); // current position of wind, begins at startPos
    this.vel = new PVector(choice(dirOptions, null)*random(6,8), random(-0.3, 0.3)); // velocity of wind
  }
  
  // METHODS
  // draw wind gusts
  void display() { 
    stroke(this.wColour);
    strokeWeight(5);
    line(this.startPos.x, this.startPos.y, this.pos.x, this.pos.y);
  }
  
  // wind blowing across screen
  void move() {
    // update position
    this.pos.add(this.vel);
    
    // added to wind-to-remove arraylist once it hits the ground or starts blowing offscreen
    if (this.pos.y > height*gsRatio || this.pos.x > width || this.pos.x < 0)
      wToRemove.add(this);
    
    // erodes a tar pit if current pos of wind overlaps with pit
    for (TarPit p: pits) {
      if (this.pos.x > p.pos.x-p.diam/2 && this.pos.x < p.pos.x+p.diam/2 && this.pos.y > p.pos.y)
        this.erode(p);
    }
  }

  // erode tar pit 
  void erode(TarPit p) {
    // erosion strength, measures how much of the tar pit is cut off
    float erodeStr = 1/p.erodeResist; 
    
    // update tar pit fields
    p.pos.y += erodeStr;
    p.depth -= erodeStr;
  }
}
