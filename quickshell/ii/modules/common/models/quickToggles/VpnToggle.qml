import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

QuickToggleModel {
    name: Translation.tr("VPN")
    statusText: VpnService.vpnStatus === "connected" ? VpnService.activeVpn : "Disconnected"
    tooltipText: VpnService.vpnStatus === "connected" ? 
        Translation.tr("VPN: %1 | Click to disconnect").arg(VpnService.activeVpn) :
        Translation.tr("VPN: Disconnected | Click to connect")
    icon: VpnService.vpnEnabled ? "vpn_lock" : "vpn_lock_outline"
    
    toggled: VpnService.vpnEnabled
    mainAction: () => VpnService.toggleVpn()
    hasMenu: VpnService.availableVpns.length > 1
}