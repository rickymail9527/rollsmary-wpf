using GalaSoft.MvvmLight.Messaging;
using Microsoft.AspNet.SignalR.Client;
using NLog;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace RollsMary.Core {

    public abstract class SignalRHubService : ISignalRHubService, IDisposable {
        protected IHubProxy __proxy;
        protected HubConnection __connection;
        protected bool __disposed = false;
        protected bool __registered;
        protected bool __active;
        protected bool __observerOn = false;
        protected volatile bool __reconnecting = false;
        protected static Logger __logger = LogManager.GetCurrentClassLogger();

        public SignalRHubService() {
        }

        public void Dispose() {
            Dispose(true);
        }

        public virtual void RegisterListener() {
            Task.Factory.StartNew(async () => {
                if (!__reconnecting) {
                    __reconnecting = true;
                    while (true) {
                        try {
                            StartListener(LoginInfo.wCompNo.ToString());
                            break;
                        } catch (Exception _ex) {
                        } finally {
                            StartConnectionObserver();

                            if (__active)
                                await Task.Delay(5000);
                        }
                    }
                }
                __reconnecting = false;
            });
        }

        public virtual void UnRegisterListener() {
            __registered = false;
            __active = false;

            ClearConnection();
        }

        protected void ClearConnection() {
            if (__connection != null) {
                __connection.Stop();
                __connection.StateChanged -= __connection_StateChanged;
                __connection.Error -= __connection_Error;
                __connection.Dispose();
                __connection = null;
            }
        }

        protected void StartConnectionObserver() {
            if (!__observerOn) {
                Task.Factory.StartNew(async () => {
                    __observerOn = true;

                    while (__active) {
                        try {
                            if (__connection.State != ConnectionState.Connected && __connection.State != ConnectionState.Connecting && __connection.State != ConnectionState.Reconnecting) {
                                Messenger.Default.Send(new QNDataMessage {
                                    wCompNo = LoginInfo.wCompMainNo,
                                    wUsrId = LoginInfo.wUserId ?? "",
                                    wMachineName = Environment.MachineName ?? "",
                                    wPushData = QNDataMessage.QNDataType.CONNECTION_FAILED.ToString(),
                                    wUpdDt = DateTime.UtcNow.AddHours(8)
                                });

                                if (!__reconnecting)
                                    RegisterListener();
                            }
                        } catch (Exception _ex) {
                        } finally {
                            await Task.Delay(60 * 1000);
                        }
                    }

                    __observerOn = false;
                });
            }
        }

        protected virtual void StartListener(string pCompNo) {
        }

        protected static void LogConn(string pMsg) {
            try {
                NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
                NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
                _Log.Trace(string.Format("{0}, DateTime{1}", pMsg, DateTime.Now));
            } catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
            }
        }

        protected void __connection_Error(Exception obj) {
            if (__active && !__reconnecting && __connection.State != ConnectionState.Connected) {
                RegisterListener();
            }
        }

        protected void __connection_StateChanged(StateChange obj) {
            CheckConnection(obj.NewState);

            Messenger.Default.Send(new SignalRMessage() { Type = SignalRMessage.SignalRMessageType.CONNECTION_STATE_CHANGED, IsConnected = (obj.NewState == ConnectionState.Connected) });
        }

        protected void CheckConnection(ConnectionState pState) {
            if (__active && !__reconnecting && pState != ConnectionState.Connected && pState != ConnectionState.Connecting) {
                RegisterListener();
            }
        }

        protected static void OnPushMessage(MessageBase pMessage) {
            //Messenger.Default.Send(pMessage);

            ShowPushMessage(pMessage);
        }

        protected static void ShowPushMessage(MessageBase pMessage) {
        }

        protected virtual void Dispose(bool disposing) {
            if (!__disposed) {
                if (disposing) {
                    ClearConnection();

                    if (__registered) UnRegisterListener();
                }
                __disposed = true;
            }
        }
    }
}