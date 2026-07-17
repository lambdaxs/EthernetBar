#include "CEthernetLink.h"

#include <net/if.h>
#include <net/if_media.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/sockio.h>
#include <unistd.h>

EthernetPhysicalLinkState ethernet_physical_link_state(const char *interface_name) {
    if (interface_name == NULL || interface_name[0] == '\0') {
        return EthernetPhysicalLinkStateUnknown;
    }

    int descriptor = socket(AF_INET, SOCK_DGRAM, 0);
    if (descriptor < 0) {
        return EthernetPhysicalLinkStateUnknown;
    }

    struct ifmediareq request;
    memset(&request, 0, sizeof(request));
    strlcpy(request.ifm_name, interface_name, sizeof(request.ifm_name));

    int result = ioctl(descriptor, SIOCGIFMEDIA, &request);
    close(descriptor);
    if (result < 0 || (request.ifm_status & IFM_AVALID) == 0) {
        return EthernetPhysicalLinkStateUnknown;
    }

    return (request.ifm_status & IFM_ACTIVE) != 0
        ? EthernetPhysicalLinkStateActive
        : EthernetPhysicalLinkStateInactive;
}
