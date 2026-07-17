#ifndef CETHERNETLINK_H
#define CETHERNETLINK_H

typedef enum EthernetPhysicalLinkState {
    EthernetPhysicalLinkStateUnknown = -1,
    EthernetPhysicalLinkStateInactive = 0,
    EthernetPhysicalLinkStateActive = 1
} EthernetPhysicalLinkState;

EthernetPhysicalLinkState ethernet_physical_link_state(const char *interface_name);

#endif
