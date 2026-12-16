void epsil0() {}

/// This should be used when matching over a type
/// and that case doesn't need to be handled.
void epsil<T>(
  T a,
) {}

void epsil1<T>(
  T a,
) {}

void epsil2<T, U>(
  T a,
  U b,
) {}

void epsil3<T, U, V>(
  T a,
  U b,
  V c,
) {}

void epsil4<T, U, V, W>(
  T a,
  U b,
  V c,
  W d,
) {}


void epsil_THROW<T>(
    T a,
    ) => throw Exception("Invalid State.");