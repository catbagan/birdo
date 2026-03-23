class Bird {
  static const int maxEnergy = 100;
  static const int energyPerTask = 20;

  int energy;
  bool isOnAdventure;

  Bird({
    this.energy = 0,
    this.isOnAdventure = false,
  });

  bool get canGoOnAdventure => energy >= maxEnergy;

  double get energyPercentage => energy / maxEnergy;

  void addEnergy() {
    energy = (energy + energyPerTask).clamp(0, maxEnergy);
  }

  void resetEnergy() {
    energy = 0;
  }
}
