class TarPit {
  // FIELDS
  PVector pos; 
  float depth, diam, tarGrowRate, erodeResist;

  // CONSTRUCTOR
  TarPit() {
    this.pos = new PVector(random(150, width-150), height*gsRatio); // center at the surface of the tar pit
    this.depth = random(50, 100); // depth of the pit from its surface
    this.diam = random(50, 80); // diameter of pit
    this.tarGrowRate = random(0.5, 1); // percent increase of pit dimensions when it grows
    this.erodeResist = random(10, 20); // how much the pit resists erosion
  }

  // METHODS
  // display tar pit
  void display() {
    fill(48, 33, 15);
    rect(this.pos.x-this.diam/2, this.pos.y, this.diam, this.depth);
  }

  // grow tar pit dimensions 
  void grow() {
    float growMult = 1 + this.tarGrowRate/100; // growth multiplier factor on pit dimensions
    
    // random chance to grow
    float pitGrowCheck = random(0, 1);
    
    // update fields based on multiplier
    if (pitGrowCheck < pitGrowChance) {
      this.pos.y -= this.depth*(growMult-1)/2;
      this.diam *= growMult;
      this.depth *= growMult;
      
      // adjustments of fields to prevent overlap of pits when growing
      for (TarPit p: pits) {
        if (p != this) {
          int overlapCheck = this.pitOverlap(p);
          
          // adjust overlap to the right of current pit
          if (overlapCheck == 1) {
            this.diam -= (this.diam - this.diam/growMult)/2;
            this.pos.x -= (this.diam - this.diam/growMult)/4;
          }
          
          // adjust overlap to the left of current pit
          else if (overlapCheck == -1) {
            this.diam -= (this.diam - this.diam/growMult)/2;
            this.pos.x += (this.diam - this.diam/growMult)/4;
          }
        }
      }
    }
  }

  // checks if the given pit overlaps with another pit, conditions represented by -1, 0, 1
  int pitOverlap(TarPit checkP) {
    // x-coordinates of the endpoints of each pits
    float a1 = this.pos.x - this.diam/2;
    float b1 = this.pos.x + this.diam/2;
    float a2 = checkP.pos.x - checkP.diam/2;
    float b2 = checkP.pos.x + checkP.diam/2;

    // the overlap is on the right side of the given pit OR the given pit is contained by the other pit
    if ((a1 < a2 && a2 < b1) || (a2 < b1 && b1 < b2))
      return 1;

    // the overlap is on the left side of the given pit OR the given pit contains the other pit
    else if ((a1 < b2 && b2 < b1) || (a2 < a1 && a1 < b2))
      return -1;

    // pits do not overlap
    else
      return 0;
  }
}
