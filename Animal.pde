class Animal {
  // FIELDS
  float size, speed, sightRad, hearRad, cryRad, hunger, thirst, agitation;
  color aColour;
  PVector pos;
  float vel;
  boolean isChasing, isAlive, isCrying;
  int framesCrying; // how long an animal cries when being stuck in a pit
  TarPit pitStuckIn; // tar pit the animal is stuck in, value is null if animal is not stuck

  // CONSTRUCTOR
  Animal() {
    this.size = random(30, 50); // diameter of animal
    this.speed = 100/(size*random(0.5, 2)); // usual speed (can vary if chasing / running)
    this.sightRad = random(size*2, size*4); // how far an animal can see
    this.hearRad = random(size*4, size*6); // how far an animal can hear
    this.cryRad = random(size*4, size*6); // how loud an animal can cry out
    this.hunger = 0; // hunger of animal, increases animal chase speed
    this.thirst = 0; // thrist of animal, decreases animal run speed
    this.agitation = random(0.01, 0.05); // determines how frequently an animal moves back and forth
    this.aColour = color(random(120, 170), random(50, 70), random(20, 40)); // colour of animal

    this.pos = new PVector(choice(xposOptions, null), height*gsRatio-this.size/2); // starting position, randomized on left or right border of screen
    this.vel = this.speed; // 1 dimensional velocity

    this.isChasing = false; // animal is chasing another animal
    this.isAlive = true; // animal is alive
    this.isCrying = false; // animal is crying for help when being trapped in a pit
  }

  // METHODS
  // display animal
  void display() {
    // draw animal
    fill(aColour);
    stroke(0);
    circle(this.pos.x, this.pos.y, this.size);

    // label animal information
    fill(0);
    textSize(30);
    text(str(int(this.hunger)), this.pos.x, this.pos.y);

    // draw sight radius
    noFill();
    circle(this.pos.x, this.pos.y, 2*this.sightRad);
  }

  // move animals
  void move() {
    // animal stuck in a pit
    if (this.pitStuckIn != null) {
      struggle();

      // if not already crying. chance to start crying
      if (!this.isCrying) {
        float cryCheck = random(0, 1);

        // start crying next frame
        if (cryCheck < 0.05) {
          this.framesCrying = 0; // frames spent crying so far
          this.isCrying = true;
        }
      }

      // if already crying
      else {
        cryForHelp();
      }
    }

    // animal NOT stuck in a pit
    else {
      // check interactions with other animals
      for (Animal a : animals) {
        this.isChasing = false;

        // only interact with alive animals
        if (a.isAlive) {
          float animalDist = this.pos.dist(a.pos);

          // seeing another animal
          if (animalDist <= this.sightRad && a != this) {
            // run if you see a larger animal
            if (a.size > this.size)
              this.run(a);

            // chase if you're hungry and you see a smaller animal
            else if (this.hunger > 1) {
              this.isChasing = true;
              this.chase(a);

              // eat smaller animal if animals overlap
              if (animalDist < (this.size + a.size)/2)
                this.eat(a);
            }
          }

          // if you're not chasing and you hear another animal crying for help
          if (!this.isChasing && a.isCrying && animalDist <= a.cryRad + this.hearRad) {
            // help if other animal is close in size
            if (a.size >= this.size && a.size <= this.size + 10)
              helpTrapped(a);

            // chase if other animal is smaller
            else if (a.size < this.size)
              this.chase(a);
          }
        }
      }

      // if not chasing
      if (!this.isChasing) {
        // chance to change directions, more frequently if higher agitation
        float moveCheck = random(0, 1);

        if (moveCheck < this.agitation) {
          float dir = choice(dirOptions, null); // choose random direction
          this.vel = dir*this.speed; // assign velocity
        }
      }
    }

    // determine if animal is stuck in a pit
    this.pitStuckIn = null;
    for (TarPit p : pits) {
      if (this.pos.x < p.pos.x+p.diam/2 && this.pos.x > p.pos.x-p.diam/2) { // checks if animal is standing over pit
        this.pitStuckIn = p;
        break;
      }
    }

    // maintain animal position at ground level if animal is not over a pit (since pit raises animal pos)
    if (this.pitStuckIn == null)
      this.pos.y = height*gsRatio - this.size/2;

    // update animal fields
    this.pos.x += this.vel;
    this.hunger += 0.02;
    this.thirst += 0.04;

    // animal is no longer alive if hunger or thirst exceeds 15
    if (this.hunger > 15 || this.thirst > 15)
      this.isAlive = false;

    // if animal not already in remove list
    if (!aToRemove.contains(this)) {
      // fossilize animal that dies in pit
      if (!this.isAlive && pitStuckIn != null)
        fossils.add(this.fossilize());

      // added to animals-to-remove arraylist if animal is not alive or out of bounds
      if (!this.isAlive || !animalInBounds())
        aToRemove.add(this);
    }
  }

  // direction to chase after a smaller animal
  void chase(Animal a) {
    int dir = this.getDirection(a.pos.x); // direction to head in

    float intensity = 1 + this.hunger/10; // how fast the animal chases, increased by hunger

    this.vel = dir*intensity*this.speed; // update velocity
  }

  // direction to run from a larger animal
  void run(Animal a) {
    int dir = -this.getDirection(a.pos.x); // direction to head in

    float intensity = 1.2 - this.thirst/10; // how fast the animal runs, decreased by thirst

    this.vel = dir*intensity*this.speed; // update velocity
  }

  // eat a smaller animal
  void eat(Animal victim) {
    victim.isAlive = false;
    this.hunger -= 0.1*victim.size;
    this.thirst -= 0.1*victim.size;
  }

  // cry out after being trapped
  void cryForHelp() {
    // draw crying radius
    stroke(207, 21, 0);
    noFill();
    circle(this.pos.x, this.pos.y, 2*this.cryRad);

    // help label
    fill(207, 21, 0);
    textSize(30);
    text("HELP", this.pos.x, this.pos.y-this.size);

    // count no. of frames crying
    framesCrying += 1;

    // chance to stop crying after 50 frames
    if (this.framesCrying >= 50) {
      float cryCheck = random(0, 1);

      if (cryCheck < 0.1)
        this.isCrying = false;
    }
  }

  // animal heads towards and helps other animal trapped in a pit
  void helpTrapped(Animal a) {
    int dir = this.getDirection(a.pos.x); // direction to head in

    this.vel = dir*this.speed; // update velocity

    // animal is close enough to help other animal
    if (this.pos.dist(a.pos) < (this.size + a.size)/2 + 10) {
      this.vel = 0; // stop moving

      // our animal is not trapped and free to help
      if (this.pitStuckIn == null && a.pitStuckIn != null) {
        int dir2 = -a.getDirection(a.pitStuckIn.pos.x); // direction to move trapped animal

        a.pos.x += dir2*this.speed; // move trapped animal

        // helping label
        fill(13, 120, 10);
        textSize(20);
        text("HELPING", this.pos.x, this.pos.y-this.size);
      }
    }
  }

  // animal tries to move when trapped in a pit
  void struggle() {
    float escapeCheck = random(0, 1);

    // escape success (animal moves away from pit center)
    if (escapeCheck < pitEscapeChance()) {
      int dir = -this.getDirection(this.pitStuckIn.pos.x); // direction to escape in

      this.vel = dir*this.speed; // update velocity
    }

    // escape failure
    else {
      sinkDown();
    }
  }

  // calculate chance to move in a pit when struggling
  float pitEscapeChance() {
    float tiredness = (this.hunger+this.thirst)/100; // increased by hunger and thrist
    float strength = this.size*this.speed/500; // increased by size and speed

    // return escape chance
    if (strength > tiredness)
      return strength - tiredness;

    else
      return 0; // returns 0 chance for negative chances
  }

  // animal sinks down when trapped in pit
  void sinkDown() {
    // animal moves down
    this.pos.y += 0.1;

    // gravitate towards center of pit when sinking
    float[] dirWeights; // weighting probabilities for direction, high chance of moving towards center of pit

    // determine direction animal gravitates towards
    if (this.pos.x >= this.pitStuckIn.pos.x)
      dirWeights = new float[] {5, 1};

    else
      dirWeights = new float[] {1, 5};

    float dir = choice(dirOptions, dirWeights); // choose randomized direction

    this.vel = dir*this.speed/10; // update velocity
  }

  // checks if animal is out of bounds
  boolean animalInBounds() {
    // only considers "out of bounds" if animal is especially far
    if (this.pos.x < -200 || this.pos.x > width + 200) // only check x position for animal to be far
      return false;

    else
      return true;
  }

  // animal becomes fossil if not alive and in pit
  Fossil fossilize() {
    Fossil f = new Fossil(this.size, this.aColour, this.pos);

    return f;
  }
  
  // find positive or negative direction for animal to approach an x position
  int getDirection(float x) {
    int dir = -1; // direction is set as negative

    // direction is positive if x pos is to the right
    if (this.pos.x <= x)
      dir = 1;

    return dir;
  }
}
