import QtQuick
import Quickshell.Io
import qs.services.network

/**
 * VPN Service extension for Network.qml
 */
Singleton {
    id: vpnRoot
    
    property bool vpnEnabled: false
    property string activeVpn: ""
    property list<string> availableVpns: []
    property string vpnStatus: "disconnected"
    
    // VPN Control functions
    function getVpnConnections() {
        updateVpnList.running = true;
    }
    
    function connectToVpn(vpnName: string) {
        connectVpnProc.exec(["nmcli", "connection", "up", vpnName]);
    }
    
    function disconnectFromVpn() {
        if (activeVpn) {
            disconnectVpnProc.exec(["nmcli", "connection", "down", activeVpn]);
        }
    }
    
    function toggleVpn() {
        if (vpnEnabled && activeVpn) {
            disconnectFromVpn();
        } else if (availableVpns.length > 0) {
            connectToVpn(availableVpns[0]);
        }
    }
    
    // Update VPN status
    function updateVpnStatus() {
        statusUpdateProc.running = true;
    }
    
    Process {
        id: updateVpnList
        command: ["nmcli", "-g", "NAME,TYPE", "connection", "show"]
        stdout: SplitParser {
            onRead: data => {
                const lines = data.trim().split('\n');
                const vpns = [];
                lines.forEach(line => {
                    const [name, type] = line.split(':');
                    if (type && (type.includes('vpn') || type.includes('wireguard'))) {
                        vpns.push(name);
                    }
                });
                vpnRoot.availableVpns = vpns;
            }
        }
    }
    
    Process {
        id: statusUpdateProc
        command: ["nmcli", "-g", "NAME,TYPE", "connection", "show", "--active"]
        stdout: SplitParser {
            onRead: data => {
                const lines = data.trim().split('\n');
                let activeVpnConnection = "";
                lines.forEach(line => {
                    const [name, type] = line.split(':');
                    if (type && (type.includes('vpn') || type.includes('wireguard'))) {
                        activeVpnConnection = name;
                    }
                });
                
                vpnRoot.activeVpn = activeVpnConnection;
                vpnRoot.vpnEnabled = activeVpnConnection !== "";
                vpnRoot.vpnStatus = activeVpnConnection ? "connected" : "disconnected";
            }
        }
    }
    
    Process {
        id: connectVpnProc
        onExited: {
            updateVpnStatus();
        }
    }
    
    Process {
        id: disconnectVpnProc
        onExited: {
            updateVpnStatus();
        }
    }
    
    // Monitor VPN changes
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: {
            updateVpnStatus();
            getVpnConnections();
        }
    }
    
    Component.onCompleted: {
        updateVpnStatus();
        getVpnConnections();
    }
}