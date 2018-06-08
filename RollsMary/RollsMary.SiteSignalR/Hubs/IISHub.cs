using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Hubs;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.SiteSignalR.Hubs {
    [HubName("SiteSignalRHub")]
    public class SiteSignalRHub : Hub {
        private static DateTime _lastStampDate_ = DateTime.MinValue;

        /// <summary>
        /// The count of users connected.
        /// </summary>
        public static List<string> Users = new List<string>();

        /// <summary>
        /// Sends the update user count to the listening view.
        /// </summary>
        /// <param name="pCount">
        /// The count.
        /// </param>
        public void Send(int pCount) {
            // Call the addNewMessageToPage method to update clients.
            var context = GlobalHost.ConnectionManager.GetHubContext<SiteSignalRHub>();
            context.Clients.All.updateUsersOnlineCount(pCount);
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

        public void JoinGroups() {
            string clientId = GetClientId();
            List<string> _listGroup = GetClientGroups();
            if (Users.IndexOf(clientId) == -1) {
                Users.Add(clientId);
            }

            if (_listGroup.Count > 0) {
                foreach (string _m in _listGroup)
                    Groups.Add(clientId, _m);
            }
            // Send the current count of users
            Send(Users.Count);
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
            List<string> _listGroup = GetClientGroups();

            if (Users.IndexOf(_clientId) > -1) {
                Users.Remove(_clientId);
            }

            if (_listGroup.Count > 0) {
                foreach (string _m in _listGroup)
                    Groups.Remove(_clientId, _m);
            }

            // Send the current count of users
            Send(Users.Count);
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
