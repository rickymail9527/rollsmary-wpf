using GalaSoft.MvvmLight.Messaging;
using Microsoft.AspNet.SignalR.Client;
using NLog;
using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Windows;

namespace RollsMary.Core {

    public class SignalRHubService : ISignalRHubService, IDisposable {
        private IHubProxy __proxy;
        private HubConnection __connection;
        private bool __disposed = false;
        private bool __registered;
        private bool __active;
        private bool __observerOn = false;
        private volatile bool __reconnecting = false;
        private static Logger __logger = LogManager.GetCurrentClassLogger();
        public SignalRHubService() {
        }

        public void Dispose() {
            Dispose(true);
        }

        public void RegisterListener() {
            Task.Factory.StartNew(async () => {
                if (!__reconnecting) {
                    __reconnecting = true;
                    while (true) {
                        try {
                            StartListener(LoginInfo.wCompNo.ToString(), LoginInfo.wCageCodeIn.ToString());
                            break;
                        }
                        catch (Exception) {
                        }
                        finally {
                            StartConnectionObserver();

                            if (__active)
                                await Task.Delay(5000);
                        }
                    }
                }
                __reconnecting = false;
            });
        }

        public void UnRegisterListener() {
            __registered = false;
            __active = false;

            ClearConnection();
        }

        private void ClearConnection() {
            if (__connection != null) {
                __connection.Stop();
                __connection.StateChanged -= __connection_StateChanged;
                __connection.Error -= __connection_Error;
                __connection.Dispose();
                __connection = null;
            }
        }

        private void StartConnectionObserver() {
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
                        }
                        catch (Exception) {
                        }
                        finally {
                            await Task.Delay(60 * 1000);
                        }
                    }

                    __observerOn = false;
                });
            }
        }

        private IHubProxy _crmHubProxy;
        private IHubProxy _sunerpHubProxy;

        private void StartListener(string pCompNo, string pCageCodeIn) {
            if (__connection != null && __connection.State == ConnectionState.Connected)
                return;

            try {
                __active = true;
                //string _extParam = string.Format("&machineName={0}_{1}@{2}", LoginInfo.wMachineName, LoginInfo.wUserId, DateTime.Now.ToString("mm:ss"));
                //__connection = new HubConnection(SysInfo.mSysTable.Where(w => w.wItemCode == "SIGNAL_R_URL").Select(s => s.wValue).FirstOrDefault() ?? "", "group=" + pCompNo + _extParam);

                //NetworkInterface[] nics = NetworkInterface.GetAllNetworkInterfaces();
                //string _channelName = string.Empty;
                //foreach (NetworkInterface adapter in nics) {
                //    if (_channelName == string.Empty) {
                //        _channelName = adapter.GetPhysicalAddress().ToString();
                //    }
                //}

                //if (string.IsNullOrEmpty(_channelName))
                //    _channelName = Environment.MachineName;

                string _channelName = LoginInfo.TelExt;
                string _channelStr = "";
                if (!string.IsNullOrEmpty(_channelName)) {
                    _channelStr = "&device=CISCO_" + _channelName;
                }

                if (__connection != null) {
                    ClearConnection();
                }

                __connection = new HubConnection(SysInfo.mSysTable.Where(w => w.wItemCode == "SIGNAL_R_URL").Select(s => s.wValue).FirstOrDefault() ?? "", "group=" + pCompNo + "," + "cage=" + pCageCodeIn + _channelStr);
                //__connection = new HubConnection("http://192.168.1.170:9900", "group=" + pCompNo + "," + "cage=" + pCageCodeIn + _channelStr);

                __proxy = __connection.CreateHubProxy("RollsMaryHub");
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateCount", OnUpdateCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateTelebetCount", OnUpdateTelebetCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateTelebetTranFundInRequestCount", OnUpdateTelebetTranFundInRequestCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateTelebetPropsChipTranRequestCount", OnUpdateTelebetPropsChipTranRequestCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateTelebetTranListCount", OnUpdateTelebetTranListCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateTelebetV2Count", OnUpdateTelebetV2Count);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdatePitRequestCount", OnUpdatePitRequestCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateCFAgentApplicationCount", OnUpdateCFAgentApplicationCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateIRAgentApplicationCount", OnUpdateIRAgentApplicationCount);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateRemittanceTranExchangeCount", OnUpdateRemittanceTranExchangeCount);
                __proxy.On<string, int, DateTime, string>("pushUpdateRemittanceShiftCount", OnUpdateRemittanceShiftCount);
                __proxy.On<string, char>("pushRollsMaryVersion", OnPushRollsMaryVersion);
                __proxy.On<string, string>("pushIVRActionVerifyRequestData", OnPushIVRActionVerifyRequestData);
                __proxy.On<string, string>("pushDeviceData", OnPushDeviceData);
                __proxy.On<DateTime, char?, string>("pushCompShiftCut", OnShiftChange);
                __proxy.On<DateTime, string>("pushPlaceShiftCut", OnPlaceShiftChange);
                __proxy.On<string, long>("pushUpdateRowID", OnPushUpdateRowID);
                __proxy.On<string, List<long>>("pushUpdateRowIDLst", OnPushUpdateRowIDLst);
                __proxy.On<string, string>("pushUpdateStringKey", OnPushUpdateStringKey);
                __proxy.On<int>("updateUsersOnlineCount", OnSubcribeChannel);
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateCashTransferRefundCount", OnUpdateCashTransferRefundCount);
                __proxy.On<int, DateTimeOffset, bool>("pushCheckTokenExpire", OnCheckTokenExpire);
                SubcribeAgentApplicationChannel();
                _crmHubProxy = __connection.CreateHubProxy("CRMHub");
                _crmHubProxy.On<string, string>("PushCRMDataChanged", OnCRMDataChanged);


                LogConn("###Connect SignalR " + (SysInfo.mSysTable.Where(w => w.wItemCode == "SIGNAL_R_URL").Select(s => s.wValue).FirstOrDefault() ?? "") + ", group=" + pCompNo + _channelStr);
                __connection.Start();

                if (__connection.State == ConnectionState.Disconnected) {
                    throw new Exception("SignalR Connection Failed");
                }
                __connection.StateChanged += __connection_StateChanged;
                __connection.Error += __connection_Error;

                while (__active && (__connection.State == ConnectionState.Connecting || __connection.State == ConnectionState.Connected)) {
                    Thread.Sleep(100);
                }

                if (!__active) {
                    //Inactive
                }
                else {
                    throw new Exception("SignalR Connection Failed");
                }
            }
            catch (Exception _ex) {
                throw _ex;
            }
        }

        private static void LogConn(string pMsg) {
            try {
                NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
                NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
                _Log.Trace(string.Format("{0}, DateTime{1}", pMsg, DateTime.Now));
            }
            catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
            }
        }

        private void __connection_Error(Exception obj) {
            if (__active && !__reconnecting && __connection.State != ConnectionState.Connected) {
                RegisterListener();
            }
        }

        private void __connection_StateChanged(StateChange obj) {
            CheckConnection(obj.NewState);

            Messenger.Default.Send(new SignalRMessage() { Type = SignalRMessage.SignalRMessageType.CONNECTION_STATE_CHANGED, IsConnected = (obj.NewState == ConnectionState.Connected) });
        }

        private void CheckConnection(ConnectionState pState) {
            if (__active && !__reconnecting && pState != ConnectionState.Connected && pState != ConnectionState.Connecting) {
                RegisterListener();
            }
        }

        private static void OnPushMessage(MessageBase pMessage) {
            //Messenger.Default.Send(pMessage);

            ShowPushMessage(pMessage);
        }

        private static void ShowPushMessage(MessageBase pMessage) {
            LogConn("SignalRHub  ShowPushMessage, " + pMessage.ToString());
            if (pMessage is UpdateCountMessage) {
                UpdateCountMessage _msg = pMessage as UpdateCountMessage;
                if (_msg.Type == "CounterRolling") {
                    if (!string.IsNullOrEmpty(_msg.Type) && LoginInfo.wIsCounter) {
                        string[] _typeArr = (_msg).Type.ToString().Split('_');
                        string _str = Lang.global_msgUpdateCountMessage;
                        if (_typeArr.Count() > 0) {
                            _str += "\r\n" + Utils.GetLangByKey("global_txt" + _typeArr[0]);

                            if (_typeArr.Count() > 1)
                                _str += Utils.GetLangByKey("type" + _typeArr[1] + "_Core");

                            if (!string.IsNullOrEmpty(_msg.UpdByName)) {
                                _str += "(" + _msg.UpdByName + ")";
                            }

                            Messenger.Default.Send(new DialogMessage {
                                dialogType = DialogType.Information,
                                Message = _str
                            });
                        }
                    }
                }
                //else if (_msg.Type == "QuickTranRequest") {
                //    if (!string.IsNullOrEmpty(_msg.Type) && LoginInfo.wIsCounter) {
                //        string[] _typeArr = (_msg).Type.ToString().Split('_');
                //        string _str = Lang.global_msgUpdateCountMessage;
                //        if (_typeArr.Count() > 0) {
                //            _str += "\r\n" + Utils.GetLangByKey("global_txt" + _typeArr[0]);

                //            if (_typeArr.Count() > 1)
                //                _str += Utils.GetLangByKey("type" + _typeArr[1] + "_Core");

                //            if (!string.IsNullOrEmpty(_msg.UpdByName)) {
                //                _str += "(" + _msg.UpdByName + ")";
                //            }

                //            Messenger.Default.Send(new DialogMessage {
                //                dialogType = DialogType.Information,
                //                Message = _str
                //            });
                //        }
                //    }


                //}
            }
            else if (pMessage is ShiftCutMessage) {
                ShiftCutMessage _msg = pMessage as ShiftCutMessage;
                string _dateStr = _msg.CurrentCompDate == null ? "" : ((DateTime)_msg.CurrentCompDate).ToString(ConstantString.STR_DATEMINUTE);
                string _shiftStr = _msg.CurrentCompShift == null ? "" : ("(" + _msg.CurrentCompShift.ToString() + ")");
                string _str = Lang.global_msgShiftCutMessage + "\r\n" + Lang.global_txtShiftCut + _dateStr + _shiftStr;

                if (!string.IsNullOrEmpty(_msg.UpdByName)) {
                    _str += "(" + _msg.UpdByName + ")";
                }

                Messenger.Default.Send(new DialogMessage {
                    dialogType = DialogType.Information,
                    Message = _str
                });
            }
            else if (pMessage is PlaceShiftCutMessage) {
                PlaceShiftCutMessage _msg = pMessage as PlaceShiftCutMessage;
                string _dateStr = _msg.CurrentCompDate == null ? "" : ((DateTime)_msg.CurrentCompDate).ToString(ConstantString.STR_DATEMINUTE);
                string _str = Lang.global_msgPlaceShiftCutMessage + "\r\n" + Lang.global_txtPlace + Lang.global_txtShiftCut + _dateStr;

                if (!string.IsNullOrEmpty(_msg.UpdByName)) {
                    _str += "(" + _msg.UpdByName + ")";
                }

                Messenger.Default.Send(new DialogMessage {
                    dialogType = DialogType.Information,
                    Message = _str
                });
            }
            else if (pMessage is ProcessTokenMessage) {
                Task.Factory.StartNew(async () => {
                    var msgContent = "";
                    ProcessTokenMessage _msg = pMessage as ProcessTokenMessage;
                    if (_msg.IsDue) {
                        msgContent = Lang.txtSystem + Lang.global_txtExpired + "," + string.Format(Lang.txtOSDayPassExpired, Math.Abs(_msg.ExpireDays));
                    }
                    else {
                        msgContent = Lang.txtSystem + Lang.txtComingExpire + "," + Lang.txtExpireTo + _msg.ExpireDate;
                    }
                    var dialogType = DialogType.Caution;
                    var waitTime = TimeSpan.FromSeconds(15);
                    await Task.Delay(waitTime);
                    Messenger.Default.Send(new DialogMessage {
                        dialogType = dialogType,
                        Message = msgContent
                    });
                });
            }
        }

        private static void OnUpdateCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateTelebetCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateTelebetCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateTelebetCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateTelebetTranFundInRequestCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateTelebetTranFundInRequestCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateTelebetTranFundInRequestCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateTelebetPropsChipTranRequestCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateTelebetTranFundInRequestCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateTelebetTranFundInRequestCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateTelebetTranListCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateTelebetTranListCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateTelebetTranListCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateTelebetV2Count(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateTelebetV2CountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateTelebetV2CountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateCashTransferRefundCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateCashTransferRefundCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateCashTransferRefundCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateAgentApplicationCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateAgentApplicationCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateAgentApplicationCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdatePitRequestCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdatePitRequestCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdatePitRequestCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateCFAgentApplicationCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateIRAgentApplicationCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateIRApplTokenCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateIRApplTokenCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnUpdateRemittanceTranExchangeCount(string pType, int pCount, DateTime pShiftDate, char? pShift, string pUpdByName) {
            Messenger.Default.Send(new UpdateRemittanceTranExchangeCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateRemittanceTranExchangeCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnPushRollsMaryVersion(string pVersion, char pForceUpdate) {
            Messenger.Default.Send(new UpdateVersionMessage {
                Version = pVersion,
                ForceUpdate = pForceUpdate
            });
        }

        private static void OnUpdateRemittanceShiftCount(string pType, int pCount, DateTime pShiftDate, string pUpdByName) {
            Messenger.Default.Send(new UpdateRemittanceShiftCountMessage {
                Type = pType,
                Count = pCount
            });

            OnPushMessage(new UpdateRemittanceShiftCountMessage {
                Type = pType,
                Count = pCount,
                UpdByName = pUpdByName
            });
        }

        private static void OnPushDeviceData(string pValue, string pType) {
            if (pType == "CISCO") {
                string[] _valueArr = pValue.Split('|');

                if (_valueArr.Length >= 1) {
                    if (_valueArr[0] == "CALLER_DISPLAY") {
                        if (_valueArr.Length >= 3) {
                            Application.Current.Dispatcher.BeginInvoke(new Action(() => {
                                try {
                                    Messenger.Default.Send(new CiscoDataMessage {
                                        Guid = _valueArr[1],
                                        TelNo = _valueArr[2],
                                        IsHandled = false
                                    });
                                }
                                catch { }
                            }));
                        }
                    }
                    else if (_valueArr[0] == "STATUS") {
                        if (_valueArr.Length >= 7) {
                            Application.Current.Dispatcher.BeginInvoke(new Action(() => {
                                try {
                                    DateTime _statusDateTime;
                                    DateTime.TryParse(_valueArr[6], out _statusDateTime);

                                    Messenger.Default.Send(new CiscoStatusMessage {
                                        Guid = _valueArr[1],
                                        TelExt = _valueArr[2],
                                        Status = _valueArr[3],
                                        PIN = _valueArr[4],
                                        Message = _valueArr[5],
                                        StatusDateTime = _statusDateTime,
                                        IsHandled = false
                                    });

                                    Messenger.Default.Send(new CiscoStatusMessage {
                                        Guid = _valueArr[1],
                                        TelExt = _valueArr[2],
                                        Status = _valueArr[3],
                                        PIN = _valueArr[4],
                                        Message = _valueArr[5],
                                        StatusDateTime = _statusDateTime,
                                        IsHandled = true
                                    });
                                }
                                catch { }
                            }));
                        }
                    }
                }
            }

            LogConn("$$$Push from SignalR " + pType + ": " + pValue);
        }

        private static void OnPushIVRActionVerifyRequestData(string pGuid, string pStatus) {
            Messenger.Default.Send(new IVRActionVerifyRequestMessage {
                wGuid = pGuid,
                wStatus = pStatus
            });
        }

        private static void OnShiftChange(DateTime pShiftDate, char? pCompShift, string pUpdByName) {
            Messenger.Default.Send(new ShiftCutMessage {
                IsLocalChange = false,
                CurrentCompDate = pShiftDate,
                CurrentCompShift = pCompShift
            });

            OnPushMessage(new ShiftCutMessage {
                IsLocalChange = false,
                CurrentCompDate = pShiftDate,
                CurrentCompShift = pCompShift,
                UpdByName = pUpdByName
            });
        }

        private static void OnPlaceShiftChange(DateTime pShiftDate, string pUpdByName) {
            Messenger.Default.Send(new PlaceShiftCutMessage {
                IsLocalChange = false,
                CurrentCompDate = pShiftDate
            });

            OnPushMessage(new PlaceShiftCutMessage {
                IsLocalChange = false,
                CurrentCompDate = pShiftDate,
                UpdByName = pUpdByName
            });
        }

        private static void OnPushUpdateRowID(string pType, long pRowIDList) {
            if (pType == "CurrencyPeriod") {
                Messenger.Default.Send(new UpdateCurrencyPeriodMessage {
                    pRowID = 0 //Reload all
                });
            }
            else if (pType == "CustomerTelebetLog") {
                Messenger.Default.Send(new UpdateCustomerTelebetLogMessage {
                    pCustomerID = "" //Reload all
                });
            }
            else if (pType == "CustExtRollRequest") {
                Messenger.Default.Send(new UpdateCustExtRollRequestMessage {
                    pCustomerID = "" //Reload all
                });
            }
            else if (pType == "CompleteDeptNotification") {
                Messenger.Default.Send(new UpdateDeptNotificationMessage {
                    pRowID = pRowIDList
                });
            }
        }

        private static void OnPushUpdateRowIDLst(string pType, List<long> pRowIDList) {
            if (pType == "QuickTranRequest") {
                Messenger.Default.Send(new UpdateRowIDMessage {
                    RowIDLst = pRowIDList,
                    Type = pType
                });
            }
        }
        private static void OnPushUpdateStringKey(string pType, string pStringKeyList) {
            if (pType == "Function" || pType == "RoleFunction") {
                Messenger.Default.Send(new UpdateFunctionMessage {
                    pFunctionCd = "" //Reload all
                });
            }
            else if (pType == "SysTable") {
                Messenger.Default.Send(new UpdateSysTableMessage {
                    pItemCode = "" //Reload all
                });
            }
            else if (pType == "UserSettings" && pStringKeyList == LoginInfo.wUserId) {
                Messenger.Default.Send(new UpdateUserSettingsMessage {
                    pUserID = "" //Reload all
                });
            }
        }

        private static void OnSubcribeChannel(int obj) {
            //Handle channel subcribe if needed
            //string _str = "SignalR Connection Updated:\r\n" + obj.ToString();
            //Messenger.Default.Send(new DialogMessage {
            //    dialogType = DialogType.Information,
            //    Message = _str
            //});

            //__logger.Info(_str);
        }

        private void SubcribeAgentApplicationChannel() {
            if (LoginInfo.wDept.Equals(Department.DeptCode.CAGE.ToString()) && (SysInfo.mSysTable?.Any(r => AgentApplication.CAGE_COMP_NO_SYS_ITEM_CODE.Equals(r.wItemCode) && LoginInfo.wCompNo == r.wCompNo && r.wValue.Equals("Y")) ?? false))
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateCageAgentApplicationCount", OnUpdateAgentApplicationCount);
            else if (LoginInfo.wDept.Equals(Department.DeptCode.MEMBER.ToString()))
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateMemberAgentApplicationCount", OnUpdateAgentApplicationCount);
            else if (LoginInfo.wDept.Equals(Department.DeptCode.CENTRALCREDIT.ToString()))
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateCentralCreditAgentApplicationCount", OnUpdateAgentApplicationCount);
            else if (LoginInfo.wDept.Equals(Department.DeptCode.ACCOUNT.ToString()))
                __proxy.On<string, int, DateTime, char?, string>("pushUpdateAccountAgentApplicationCount", OnUpdateAgentApplicationCount);

        }

        #region CRM SignalR
        private void OnCRMDataChanged(string pQueryName, string pChangedData) {
            try {
                switch (pQueryName) {
                    case "ReqBookingFilterLog":
                        var _params = HttpUtility.ParseQueryString(pChangedData);
                        var _usr = default(long);
                        var _qty = default(int);
                        long.TryParse(_params["Usr"], out _usr);
                        int.TryParse(_params["Qty"], out _qty);
                        Messenger.Default.Send(new UpdateReqBookingQtyMessage { wUserRid = _usr, wProgressQty = _qty });
                        break;
                    default:
                        Messenger.Default.Send(new Tuple<string, string>(pQueryName, pChangedData), "CRM");
                        break;
                }
            }
            catch {

            }
        }
        #endregion

        #region slow down
        private static void OnCheckTokenExpire(int expireDays, DateTimeOffset expireDate, bool isDue) {
            LogConn("recieve check token expire");
            Messenger.Default.Send(new ProcessTokenMessage {
                ExpireDays = expireDays,
                ExpireDate = expireDate,
                IsDue = isDue
            });
            OnPushMessage(new ProcessTokenMessage {
                ExpireDays = expireDays,
                ExpireDate = expireDate,
                IsDue = isDue
            });
        }
        #endregion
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
