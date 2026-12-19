enum WeaponType {
  pistol,
  rifle,
  shotgun,
  laserGun,
  rocketLauncher,
}

extension WeaponTypeExtension on WeaponType {
  String get displayName {
    switch (this) {
      case WeaponType.pistol:
        return 'Tabanca';
      case WeaponType.rifle:
        return 'Tüfek';
      case WeaponType.shotgun:
        return 'Pompalı';
      case WeaponType.laserGun:
        return 'Lazer Silahı';
      case WeaponType.rocketLauncher:
        return 'Roketatar';
    }
  }

  int get damage {
    switch (this) {
      case WeaponType.pistol:
        return 18;
      case WeaponType.rifle:
        return 32;
      case WeaponType.shotgun:
        return 48;
      case WeaponType.laserGun:
        return 65;
      case WeaponType.rocketLauncher:
        return 110;
    }
  }

  int get tileDamage {
    switch (this) {
      case WeaponType.pistol:
        return 6;
      case WeaponType.rifle:
        return 12;
      case WeaponType.shotgun:
        return 24;
      case WeaponType.laserGun:
        return 35;
      case WeaponType.rocketLauncher:
        return 60;
    }
  }

  int get maxAmmo {
    switch (this) {
      case WeaponType.pistol:
        return 15;
      case WeaponType.rifle:
        return 25;
      case WeaponType.shotgun:
        return 10;
      case WeaponType.laserGun:
        return 12;
      case WeaponType.rocketLauncher:
        return 6;
    }
  }

  int get goldPrice {
    switch (this) {
      case WeaponType.pistol:
        return 0; // Başlangıç silahı
      case WeaponType.rifle:
        return 800;
      case WeaponType.shotgun:
        return 1600;
      case WeaponType.laserGun:
        return 2800;
      case WeaponType.rocketLauncher:
        return 5000;
    }
  }

  int get gemPrice {
    switch (this) {
      case WeaponType.pistol:
        return 0;
      case WeaponType.rifle:
        return 0;
      case WeaponType.shotgun:
        return 5;
      case WeaponType.laserGun:
        return 15;
      case WeaponType.rocketLauncher:
        return 30;
    }
  }

  String get description {
    switch (this) {
      case WeaponType.pistol:
        return 'Hafif silah. Düşük hasar, 15 mermi.';
      case WeaponType.rifle:
        return 'Tabancadan güçlü, pompalıdan hafif. 25 mermi.';
      case WeaponType.shotgun:
        return 'Yakın mesafede ağır hasar. 10 mermi.';
      case WeaponType.laserGun:
        return 'Sert blokları deler. 12 mermi.';
      case WeaponType.rocketLauncher:
        return 'En yüksek hasar, yalnızca 6 mermi.';
    }
  }
}
