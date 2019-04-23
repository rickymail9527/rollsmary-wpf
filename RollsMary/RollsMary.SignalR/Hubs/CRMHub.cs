using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Hubs;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Hubs {
    [HubName("crmhub")]
    public class CRMHub : Hub {
        private static DateTime __lastStampDate = DateTime.MinValue;
        public static List<string> Users { get; } = new List<string>();
        public static List<string> ConnectedDeviceID { get; } = new List<string>();

        public override Task OnConnected() {
            JoinGroups();
            return base.OnConnected();
        }

        public override Task OnReconnected() {
            JoinGroups();
            return base.OnReconnected();
        }

        public override Task OnDisconnected(bool stopCall) {
            var _clientID = GetClientID();
            var _deviceID = GetClientDeviceID();
            var _groupLst = GetClientGroups();

            if (Users.IndexOf(_clientID) > -1)
                Users.Remove(_clientID);

            var _device = _deviceID.Replace("IPAD_", "");
            if (ConnectedDeviceID.IndexOf(_device) > -1)
                ConnectedDeviceID.Remove(_device);

            if (_groupLst.Count > 0) {
                foreach (var _m in _groupLst) {
                    Groups.Remove(_clientID, _m);
                }
            }

            return base.OnDisconnected(stopCall);
        }

        private void JoinGroups() {
            var _clientID = GetClientID();
            var _deviceID = GetClientDeviceID();
            var _groupLst = GetClientGroups();

            if (Users.IndexOf(_clientID) == -1)
                Users.Add(_clientID);

            var _device = _deviceID.Replace("IPAD_", "");
            if (ConnectedDeviceID.IndexOf(_device) == -1)
                ConnectedDeviceID.Add(_device);

            if (_groupLst.Count > 0) {
                foreach (var _m in _groupLst) {
                    Groups.Add(_clientID, _m);
                }
            }
        }

        private string GetClientID() {
            var _clientId = this.Context.QueryString["clientId"];

            return string.IsNullOrWhiteSpace(_clientId) ? Context.ConnectionId : _clientId;
        }

        private string GetClientDeviceID() {
            return Context.QueryString["device"]?.Trim() ?? string.Empty;
        }

        private string GetMachineName() {
            return this.Context.QueryString["machineName"].Trim() ?? string.Empty;
        }

        private List<string> GetClientGroups() {
            var _groups = new List<string>();
            var _group = string.Empty;
            var _groupKeys = new[] { "group", "device" };

            foreach (var _key in _groupKeys) {
                _group = this.Context.QueryString[_key];
                if (!string.IsNullOrWhiteSpace(_group))
                    _groups.AddRange(_group.Split(','));
            }

            return _groups;
        }
    }
}
