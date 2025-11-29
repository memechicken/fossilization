//---------------------------
// INTRO
//---------------------------
// Fossilization: a 2D representation of the fossilization of animals in tar pits
// Animals run around and can interact with each other in many different ways
// But it's a very dangerous place with the risk of being trapped in a sticky tar pit!
// And the land is quite desolate with lots of wind and no water...
// The number on each animal represents its current hunger, but thrist is the true downfall of most animals
// Once an animal is no longer living in a tar pit, it begins fossilization
// It quickly turns white, shrinking over time with damage, but gradually sinks down to be buried for millenia
// Maybe one day the future beings of Earth can dig up these fossils!

//---------------------------
// PARAMETERS
//---------------------------
int startAnimals = 3; // starting number of animals
int numPits = 3; // number of pits -> !! don't exceed 9, may not be able to fit all pits on screen

float aChance = 0.01; // chance of new animal to appear every frame (from 0 to 1)
float fDmgChance = 0.5; // chance of fossil to be damaged every frame
float pitGrowChance = 0.01; // chance for a pit to grow every frame
float wChance = 0.15; // chance of new wind gust to appear every frame
float gsRatio = 0.5; // ground vs sky ratio from 0 to 1, the lower the value the more ground will be shown
int fps = 120; //frame rate

//---------------------------
// OTHER GLOBAL VARIABLES
//---------------------------
// object arrays / arraylists
ArrayList<Animal> animals = new ArrayList<Animal>(); 
ArrayList<Animal> aToRemove = new ArrayList<Animal>(); // arraylist of animals to be removed 

ArrayList<Fossil> fossils = new ArrayList<Fossil>(); 
ArrayList<Fossil> fToRemove = new ArrayList<Fossil>(); // arraylist of fossils to be removed

TarPit[] pits = new TarPit[numPits];

ArrayList<Wind> windGusts = new ArrayList<Wind>();
ArrayList<Wind> wToRemove = new ArrayList<Wind>(); // arraylist of wind to be removed

// option arrays for making random choices
float[] xposOptions; // starting x positions on border of screen
float[] dirOptions; // choosing random positive or negative direction

//---------------------------
// MAIN PROGRAM
//---------------------------
void setup() {
  // settings for screen
  size(1000, 600);
  frameRate(fps);
  textAlign(CENTER, CENTER);
  
  // initialize option arrays
  xposOptions = new float[] {0, width};
  dirOptions = new float[] {-1, 1};
  
  // create starting animals
  for (int i = 0; i < startAnimals; i++)
    animals.add(new Animal());
  
  // create pits
  for (int i = 0; i < pits.length; i++) {
    pits[i] = new TarPit();
    
    // keep placing each pit so that it doesn't overlap with any other pit
    int numOverlap = 1;
    
    while (numOverlap > 0) {
      numOverlap = 0;
      pits[i] = new TarPit();

      // for each pit the current pit overlaps with, add 1 to overlap counter
      for (int j = 0; j < i; j++) {
        if (pits[i].pitOverlap(pits[j]) != 0) // 0 represents no overlap
          numOverlap += 1;
      }
    }
  } 
}

void draw() {
  //BACKGROUND
  background(135, 200, 230);
  
  stroke(0);
  strokeWeight(1);
  fill(83, 56, 36);
  rect(0, height*gsRatio, width, height);

  // RANDOM NEW OBJECTS
  // new animals randomly appear
  float aChanceCheck = random(0, 1);
  if (aChanceCheck < aChance) {
    animals.add(new Animal());
  }
  
  // wind gusts randomly appear
  float wChanceCheck = random(0, 1);
  if (wChanceCheck < wChance) {
    windGusts.add(new Wind());
  }  

  // DISPLAY OBJECTS
  // display pits
  strokeWeight(3);
  stroke(0);

  for (TarPit p: pits) {
    p.display();
    p.grow();
  }
  
  // display wind
  for (Wind w: windGusts) {
    w.display();
    w.move();
  }

  // display fossils
  stroke(0);
  strokeWeight(1);  
  for (Fossil f: fossils) {
    f.display();
    f.getDamaged();
    f.sinkDown();
  }
  
  // display animals
  for (Animal a : animals) {
    a.display();
    a.move();
  }
  
  // REMOVE OBJECTS
  // remove animals that are offscreen or no longer alive
  for (Animal a: aToRemove)
    animals.remove(a); 
  
  // remove fossils that are offscreen or completely damaged
  for (Fossil f: fToRemove)
    fossils.remove(f);
  
  // remove wind that blows offscreen or hits the ground
  for (Wind w: wToRemove)
    windGusts.remove(w);
  
  // clear lists of objects to be removed
  aToRemove.clear(); 
  fToRemove.clear();
  wToRemove.clear(); 
}

//---------------------------
// HELPER FUNCTIONS
//---------------------------

// choice function for randomly choosing from a list of options
float choice(float[] options, float[] probs) { // probs array represents the probability to obtain each respective option
  int l = options.length; // abbreviation for options.length
  int chosenOption = 0; // index of the option chosen

  // if no probs array given, assume equal probabilities
  if (probs == null) {
    probs = new float[l];

    for (int i = 0; i < l; i++)
      probs[i] = 1;
  }

  // create bounds with the prob weights to represent each option
  float probBounds[] = new float[l];    
  probBounds[0] = probs[0]; // initial bound is from 0 to probs[0]
  
  for (int i = 1; i < l; i++) 
    probBounds[i] = probBounds[i-1] + probs[i]; // each bound begins from the end of the previous bound, and lasts for the amount the option is weighted by
   
  // selects a random number within all the bounds
  float selectedNum = random(0, probBounds[l-1]);
  
  // the bound the number lies in determines the option
  for (int i = 0; i < l; i++) {
    if (selectedNum < probBounds[i]) {
      chosenOption = i;
      break;
    }
  }

  return options[chosenOption];
}
