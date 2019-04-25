using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Hubs;
using RollsMary.SignalR_PitPad.Helper;

using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR_PitPad.Hubs {

    [HubName("rollsmaryhub")]
    public class RollsMaryHub : Hub {
        private static DateTime _lastStampDate_ = DateTime.MinValue;

        /// <summary>
        /// The count of users connected.
        /// </summary>
        public static List<string> Users = new List<string>();
        public static List<string> ConnectedDeviceID = new List<string>();

        /// <summary>
        /// Sends the update user count to the listening view.
        /// </summary>
        /// <param name="pCount">
        /// The count.
        /// </param>
        public void Send(int pCount) {
            // Call the addNewMessageToPage method to update clients.
            var context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
            //context.Clients.All.updateUsersOnlineCount(pCount);
            //Log
            //LogUtil.LogHubSend(LogFile.Connect, pCount);
        }

        public void PushUpdateCount(string pCompID, string pType, int pCount, DateTime pShiftDate, char? pShift) {
            var context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
            context.Clients.Group(pCompID).pushUpdateCount(pType, pCount);
            //Log
            //LogUtil.LogHubPushUpdateCount(LogFile.Connect, pCompID, pType, pCount, pShiftDate, pShift);
        }

        public void JoinGroups() {
            string clientId = GetClientId();
            string deviceID = GetClientDeviceID();
            List<string> _listGroup = GetClientGroups();
            if (Users.IndexOf(clientId) == -1) {
                Users.Add(clientId);
            }
            if (deviceID.StartsWith("IPAD_")) {
                string device = deviceID.Replace("IPAD_", "");
                if (!ConnectedDeviceID.Contains(device)) {
                    ConnectedDeviceID.Add(device);
                }
            }
            
            if (_listGroup.Count > 0) {
                foreach (string _m in _listGroup) {
                    Groups.Add(clientId, _m);
                }
            }
            // Send the current count of users
            //Send(Users.Count);
        }

        /// <summary>
        /// The OnConnected event.
        /// </summary>
        /// <returns>
        /// The <see cref="Task"/>.
        /// </returns>
        public override Task OnConnected() {
            JoinGroups();
            return base.OnConnected();
        }

        /// <summary>
        /// The OnReconnected event.
        /// </summary>
        /// <returns>
        /// The <see cref="Task"/>.
        /// </returns>
        public override Task OnReconnected() {
            JoinGroups();
            return base.OnReconnected();
        }

        /// <summary>
        /// The OnDisconnected event.
        /// </summary>
        /// <returns>
        /// The <see cref="Task"/>.
        /// </returns>
        public override Task OnDisconnected(bool stopCall) {
            string _clientId = GetClientId();
            string deviceID = GetClientDeviceID();
            List<string> _listGroup = GetClientGroups();

            if (Users.IndexOf(_clientId) > -1) {
                Users.Remove(_clientId);
            }

            if (deviceID.StartsWith("IPAD_")) {
                string device = deviceID.Replace("IPAD_", "");
                ConnectedDeviceID.Remove(device);
            }

            if (_listGroup.Count > 0) {
                foreach (string _m in _listGroup) {
                    Groups.Remove(_clientId, _m);
                }
            }

            // Send the current count of users
            //Send(Users.Count);
            return base.OnDisconnected(stopCall);
        }

        /// <summary>
        /// Get's the currently connected Id of the client.
        /// This is unique for each client and is used to identify
        /// a connection.
        /// </summary>
        /// <returns>The client Id.</returns>
        private string GetClientId() {
            string clientId = "";
            if (Context.QueryString["clientId"] != null) {
                // clientId passed from application
                clientId = this.Context.QueryString["clientId"];
            }

            if (string.IsNullOrEmpty(clientId.Trim())) {
                clientId = Context.ConnectionId;
            }
            return clientId;
        }

        private string GetClientDeviceID() {
            string clientUserRid = "";
            if (Context.QueryString["device"] != null) {
                clientUserRid = Context.QueryString["device"];
            }
            return clientUserRid;
        }

        private string GetMachineName() {
            string _machineName = "";
            if (this.Context.QueryString["machineName"] != null) {
                _machineName = this.Context.QueryString["machineName"];
            }
            return _machineName;
        }

        /// <summary>
        /// Get's the currently connected Id of the client.
        /// This is unique for each client and is used to identify
        /// a connection.
        /// </summary>
        /// <returns>The client Id.</returns>
        private List<string> GetClientGroups() {
            List<string> _groups = new List<string>();
            string _group = "";
            List<string> _groupKeys = new List<string>() { "group", "device" };

            foreach (string _gk in _groupKeys) {
                if (Context.QueryString[_gk] != null) {
                    // clientId passed from application
                    _group = this.Context.QueryString[_gk];
                }
                if (!string.IsNullOrEmpty(_group.Trim())) {
                    var _split = _group.Split(',');
                    for (int i = 0; i < _split.Count(); i++)
                        _groups.Add(_split[i]);
                }
            }

            return _groups;
        }
    }
}