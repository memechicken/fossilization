class Fossil {
  // FIELDS
  float size;
  color fColour;
  PVector pos; 
  
  // CONSTRUCTOR
  Fossil(float s, color c, PVector p) {
    this.size = s; // diameter of fossil 
    this.fColour = c; // colour of fossil 
    this.pos = p; // position of fossil
  }
  
  // METHODS
  // display fossil
  void display() {
    fill(this.fColour);
    circle(this.pos.x, this.pos.y, this.size);
  }
  
  // fossil ages and gets damaged
  void getDamaged() {
    // fossil ages -> if colour is not already white, gradually grows paler
    if (red(fColour) < 255 || green(fColour) < 255 || blue(fColour) < 255)
      this.fColour = color(red(fColour)+1, green(fColour)+1, blue(fColour)+1); 
    
    // chance for fossil to get damaged (grows smaller)
    float fDmgChanceCheck = random(0,1);
    if (fDmgChanceCheck < fDmgChance) {
      this.size -= 0.01;
      
      // add to fossil-to-remove arraylist if fossil is completely damaged
      if (this.size < 0)
        fToRemove.add(this);
    }
  }
  
  // fossil sinks down
  void sinkDown() {
    this.pos.y += random(0.05, 0.15);
    
    // add to fossil-to-remove arraylist if out of bounds 
    if (!fossilInBounds())
      fToRemove.add(this);
  }
  
  // check if fossil is still on screen
  boolean fossilInBounds() {
    if (this.pos.y + this.size/2 > height) // only check y position since x position is fixed
      return false;

    else
      return true;
  }
}
