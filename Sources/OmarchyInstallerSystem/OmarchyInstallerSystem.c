#include "OmarchyInstallerSystem.h"

#include <sys/file.h>

int sigmaos_installer_flock(int descriptor, int operation) {
  return flock(descriptor, operation);
}
