using GalaSoft.MvvmLight.Messaging;
using Microsoft.AspNet.SignalR.Client;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using System;
using System.Linq;
using System.Threading;

namespace RollsMary.Core {
    public class SiteSignalRHubService : SignalRHubService {
        public override void RegisterListener() {
            // Add wHQ == 'Y' back for OA
            //if (SysInfo.mIIS == null || SysInfo.mIIS.Count() == 0 || SysInfo.mIIS.Any(q => q.wCompNo == LoginInfo.wCompNo && (q.wHQ == 'Y' || q.wSlave == 'Y')))
            if (SysInfo.mIIS == null || SysInfo.mIIS.Count() == 0 || SysInfo.mIIS.Any(q => q.wCompNo == LoginInfo.wCompNo && q.wSlave == 'Y'))
                return;

            base.RegisterListener();
        }

        public override void UnRegisterListener() {
            // Add wHQ == 'Y' back for OA
            //if (SysInfo.mIIS == null || SysInfo.mIIS.Count() == 0 || SysInfo.mIIS.Any(q => q.wCompNo == LoginInfo.wCompNo && (q.wHQ == 'Y' || q.wSlave == 'Y')))
            if (SysInfo.mIIS == null || SysInfo.mIIS.Count() == 0 || SysInfo.mIIS.Any(q => q.wCompNo == LoginInfo.wCompNo && q.wSlave == 'Y'))
                return;

            base.UnRegisterListener();
        }

        protected override void StartListener(string pCompNo) {
            int _compNo;
            if (__connection != null && __connection.State == ConnectionState.Connected)
                return;
            if (!int.TryParse(pCompNo, out _compNo))
                return;

            try {
                __active = true;

                string _channelName = LoginInfo.TelExt;
                string _channelStr = "";
                if (!string.IsNullOrEmpty(_channelName)) {
                    _channelStr = "&device=CISCO_" + _channelName;
                }

                if (__connection != null) {
                    ClearConnection();
                }

                __connection = new HubConnection(SysInfo.mIIS.Where(w => w.wCompNo == _compNo).Select(s => s.wSignalRURL).FirstOrDefault() ?? "", "group=" + pCompNo + _channelStr);
                //__connection = new HubConnection("http://192.168.0.214:8901", "group=" + pCompNo + _channelStr);

                __proxy = __connection.CreateHubProxy("SiteSignalRHub");
                __proxy.On<string, char>("pushUpdateSiteSignalR", OnUpdatedSiteSignalR);


                LogConn("###Connect Site SignalR " + (SysInfo.mIIS.Where(w => w.wCompNo == _compNo).Select(s => s.wSignalRURL).FirstOrDefault() ?? "") + ", group=" + pCompNo + _channelStr);
                //LogConn("###Connect Site SignalR " + "192.168.0.214" + ", group=" + pCompNo + _channelStr);
                __connection.Start();

                if (__connection.State == ConnectionState.Disconnected) {
                    throw new Exception("Site SignalR Connection Failed");
                }
                __connection.Error += __connection_Error;

                while (__active && (__connection.State == ConnectionState.Connecting || __connection.State == ConnectionState.Connected)) {
                    Thread.Sleep(100);
                }

                __connection.Error -= __connection_Error;

                if (!__active) {
                    //Inactive
                } else {
                    throw new Exception("Site SignalR Connection Failed");
                }

                base.StartListener(pCompNo);
            } catch (Exception _ex) {
                throw _ex;
            }
            base.StartListener(pCompNo);
        }

        private void OnUpdatedSiteSignalR(string pAddress, char pIsOnline) {
            Messenger.Default.Send(new UpdateSiteSignalRMessage {
                Address = pAddress,
                IsOnline = pIsOnline
            });
        }
    }
}
