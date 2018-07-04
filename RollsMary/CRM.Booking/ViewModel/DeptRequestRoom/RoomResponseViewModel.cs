using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Service;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomResponseViewModel : MvvmObserver {
        private bool __isVisible;
        private bool __isRollingLoaded;
        private IBookingRepository __repositoty;
        private RoomResponseModel __editRoomResponse;
        private List<RoomResponseModel> __editRoomResponseHistory = new List<RoomResponseModel>();

        // eDeptReqRoom.RowID
        public long DeptRequestRoomRid { get; set; }
        public string RequestNo { get; set; }
        public long? HotelRid { get; set; }
        public long? RoomTypeRid { get; set; }

        // 入住日期
        public DateTime CheckInDate { get; set; } = DateTime.Now.Date;

        // 退房日期
        public DateTime CheckOutDate { get; set; } = DateTime.Now.Date.AddDays(1);

        public Visibility IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand) ? Visibility.Visible : Visibility.Hidden;
        public Visibility IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        public Visibility IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand) ? Visibility.Visible : Visibility.Hidden;

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set {
                // 戶口已改變，且Detail可見，Get Agent Rolling
                if (this.SetValue(ref __agentCodeIn, value)) {
                    this.__isRollingLoaded = false;

                    if (this.__isVisible)
                        this.LoadRollingSummary();
                }
            }
        }

        private ObservableCollection<RollingModel> __rollingLst;
        public ObservableCollection<RollingModel> RollingLst {
            get { return __rollingLst ?? (__rollingLst = new ObservableCollection<RollingModel>()); }
            private set { this.SetValue(ref __rollingLst, value); }
        }

        private ObservableCollection<RoomResponseModel> __roomResponseLst;
        public ObservableCollection<RoomResponseModel> RoomResponseLst {
            get { return __roomResponseLst ?? (__roomResponseLst = new ObservableCollection<RoomResponseModel>()); }
            private set { this.SetValue(ref __roomResponseLst, value); }

        }

        #region WeChat
        private bool __isIMChatOpened;
        public bool IsIMChatOpened {
            get { return __isIMChatOpened; }
            set { this.SetValue(ref __isIMChatOpened, value); }
        }

        public string IMChatDeptColor => DeptLst.GetDeptColor(this.IMChatDept);

        private string __imChatDept;
        public string IMChatDept {
            get { return __imChatDept?.Trim(); }
            set {
                this.SetValue(ref __imChatDept, value);
                this.NotifyPropertyChanged(nameof(IMChatDeptColor));
            }
        }

        private string __imChatNickName;
        public string IMChatNickName {
            get { return __imChatNickName; }
            set { this.SetValue(ref __imChatNickName, value); }
        }

        private string __imChatMessage;
        public string IMChatMessage {
            get { return __imChatMessage; }
            set { this.SetValue(ref __imChatMessage, value); }
        }

        private ulong __unreadMessageCount;
        public ulong UnreadMessageCount {
            get { return __unreadMessageCount; }
            set { this.SetValue(ref __unreadMessageCount, value); }
        }
        #endregion

        public RoomResponseViewModel() {
            this.__repositoty = new BookingRepository();

            this.RollingLst.Add(new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date });
            this.RollingLst.Add(new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-1) });
            this.RollingLst.Add(new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-2) });


        }

        public ICommand RoomResponseSaveCommand {
            get { return this.Binding_RelayCommand(CommandLst.SaveCommand); }
        }

        public ICommand RoomResponseDeleteCommand {
            get { return this.Binding_RelayCommand(CommandLst.DelCommand); }
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "DEPTREQUESTROOM_ROOM";
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _roomResponse = this.__editRoomResponse;
            var _message = string.Empty;
            if (!_roomResponse.IsValid(out _message)) {
                var propertyValue = typeof(Lang).GetProperty(_message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? _message : propertyValue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomResponse清空了
            var _roomResponse = this.__editRoomResponse;
            if (_roomResponse?.IsBusy == false) {
                _roomResponse.IsBusy = true;
                var pActionType = _roomResponse.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Factory.StartNew(() => this.SaveDeptResponseRoom(_roomResponse, pActionType));
                if (_rp?.msg == "OK") {
                    var RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;
                    if (RowId > 0) {
                        _roomResponse.RowId = RowId;
                        _roomResponse.IsEdit = false;

                        // 刪除Edit Record History
                        this.__editRoomResponseHistory.Remove(item => item.RowId == _roomResponse.RowId);

                        Messenger.Default.Send("Saved_Command", typeof(RoomResponseViewModel));
                        Messenger.Default.Send(_roomResponse.DeptRequestRoomRid, typeof(RoomResponseViewModel));
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Save Dept Request Room", _rp.msg));
                }

                _roomResponse.IsBusy = false;
            }
        }

        public override bool Before_DelCommand() {
            if (this.__editRoomResponse?.RowId <= 0) {
                this.RoomResponseLst.Remove(this.__editRoomResponse);

                return false;
            }

            return base.Before_DelCommand();
        }

        public async override void Run_DelCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomResponse清空了
            var _roomResponse = this.__editRoomResponse;
            if (_roomResponse?.IsBusy == false) {
                _roomResponse.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => this.SaveDeptResponseRoom(_roomResponse, 'D'));
                if (_rp?.msg == "OK") {
                    this.RoomResponseLst.Remove(_roomResponse);

                    Messenger.Default.Send("Saved_Command", typeof(RoomResponseViewModel));
                    Messenger.Default.Send(_roomResponse.DeptRequestRoomRid, typeof(RoomResponseViewModel));
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Save Dept Request Room", _rp.msg));
                }

                _roomResponse.IsBusy = false;
            }
        }

        #region Events
        public void OnLoaded(RoomResponseModel RoomResponse) {
            if (RoomResponse != null) {
                RoomResponse.PropertyChanged -= OnPropertyChanged;
                RoomResponse.PropertyChanged += OnPropertyChanged;
            }
        }

        private void OnPropertyChanged(object sender, PropertyChangedEventArgs e) {
            var _roomResponse = sender as RoomResponseModel;
            if (_roomResponse != null) {
                switch (e.PropertyName) {
                    case nameof(_roomResponse.RoomTypeRid):
                    case nameof(_roomResponse.CheckInDate):
                    case nameof(_roomResponse.CheckOutDate):
                        this.LoadHotelRoomAmount(_roomResponse);
                        break;
                    default:
                        break;
                }
            }
        }

        public void RoomResponseVisibleChanged(Visibility visibility) {
            this.__isVisible = visibility == Visibility.Visible;

            if (this.__isVisible && !this.__isRollingLoaded)
                this.LoadRollingSummary();

            this.LoadDeptResponseRoom();

            if (this.__isVisible)
                this.LoadLastMessage(RequestNo);
        }

        public void CreateRoomResponse() {
            var _rep = new RoomResponseModel(this.DeptRequestRoomRid) {
                IsEdit = true,
                HotelRid = this.HotelRid,
                RoomTypeRid = this.RoomTypeRid,
                CheckInDate = this.CheckInDate,
                CheckOutDate = this.CheckOutDate
            };

            this.RoomResponseLst.Insert(0, _rep);
        }

        public void SaveRoomResponse(RoomResponseModel roomResponse) {
            this.__editRoomResponse = roomResponse;
        }

        public void EditRoomResponse(RoomResponseModel roomResponse) {
            if (roomResponse != null) {
                if (roomResponse.IsEditabled) {
                    roomResponse.IsEdit = true;

                    var copyRoomResponse = new RoomResponseModel(roomResponse.DeptRequestRoomRid);
                    RollsMary.Share.Utils.CopyClassProperties(roomResponse, ref copyRoomResponse);
                    this.__editRoomResponseHistory.Add(copyRoomResponse);
                }
            }
        }

        public void CancelEditRoomResponse(RoomResponseModel roomResponse) {
            if (roomResponse == null) {

            } else if (roomResponse.RowId <= 0) {
                this.RoomResponseLst.Remove(roomResponse);
            } else {
                // 恢復顯示舊數據
                var historyRoomResponse = this.__editRoomResponseHistory.FirstOrDefault(item => item.RowId == roomResponse.RowId);
                if (historyRoomResponse != null) {
                    string oldValue = JsonConvert.SerializeObject(historyRoomResponse);
                    string newValue = JsonConvert.SerializeObject(roomResponse);
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        RollsMary.Share.Utils.CopyClassProperties(historyRoomResponse, ref roomResponse);
                        this.__editRoomResponseHistory.Remove(item => item.RowId == historyRoomResponse.RowId);

                        roomResponse.IsEdit = false;
                    } else {
                        this.SaveRoomResponse(roomResponse);
                        this.RoomResponseSaveCommand.Execute(roomResponse);
                    }
                }
            }
        }

        public void DeleteRoomResponse(RoomResponseModel roomResponse) {
            this.__editRoomResponse = roomResponse;
        }
        #endregion

        private async void LoadRollingSummary() {
            var _rp = await Task.Factory.StartNew(() => this.LoadRollingSummary(this.AgentCodeIn));
            this.__isRollingLoaded = this.LoadRollingSummaryCallback(_rp);
        }

        private GetRollingAndWinLossForThreeMonthRp LoadRollingSummary(string pAgentCodeIn) {
            if (string.IsNullOrWhiteSpace(pAgentCodeIn)) return null;

            var _rt = new GetRollingAndWinLossForThreeMonthRt {
                pAgentCodeIn = pAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repositoty.GetRollingAndWinLossForThreeMonth(_rt);
        }

        private bool LoadRollingSummaryCallback(GetRollingAndWinLossForThreeMonthRp rp) {
            if (rp?.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    this.RollingLst.Foreach(item => {
                        var result = rp.wLst.FirstOrDefault(x => x.wYearMonth == item.Date.ToString("yyyyMM"));
                        if (result != null) {
                            item.RollingSummary = (result.wRollingHKD ?? 0) / 10000; // 單位【萬】
                            item.RollingPercent = result.wWinLossRatio ?? 0;
                        }
                    });
                }

                return true;
            }

            return false;
        }

        private async void LoadDeptResponseRoom() {
            var _rt = new GetDeptResponseRoomLstRt {
                pDeptReqRoomRid = this.DeptRequestRoomRid,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var _rp = await Task.Factory.StartNew(() => this.__repositoty.GetDeptResponseRoomLst(_rt));

                this.LoadDeptResponseRoomCallback(_rp);
            } catch (Exception) {

            }
        }

        private void LoadDeptResponseRoomCallback(GetDeptResponseRoomLstRp rp) {
            if (rp?.msg == "OK") {
                this.RoomResponseLst.Remove(item => item.RowId > 0);
                if (rp.wLst?.Length > 0) {
                    var list = rp.wLst.Select(result => this.ConvertToRoomResponseModel(result)).Where(item => item != null);
                    this.RoomResponseLst.AddRange(list);

                }
            }
        }

        private void LoadHotelRoomAmount(RoomResponseModel RoomResponse) {
            var _roomResponse = RoomResponse;
            if (_roomResponse?.IsEdit == true) {
                if (_roomResponse.RoomTypeRid > 0 && _roomResponse.CheckInDate != null && _roomResponse.CheckOutDate != null) {
                    GetDeptReqRoomHotelDailyLstRp _rp = null;

                    BgWorker.DoWork(() => {
                        var _rt = new GetDeptReqRoomHotelDailyLstRt {
                            pHotemRoomRid = _roomResponse.RoomTypeRid.Value,
                            pStartDate = _roomResponse.CheckInDate.Value,
                            pEndDate = _roomResponse.CheckOutDate.Value
                        };

                        _rp = this.__repositoty.GetDeptReqRoomHotelDailyLst(_rt);
                    }, () => {
                        if (_rp?.wLst?.Length > 0) {
                            _roomResponse.TotalAmount = _rp.wLst.Sum(item => item.wRoomPrice + item.wBreakfastPrice) * _roomResponse.TotalRoomAmt;
                        } else {
                            _roomResponse.TotalAmount = 0;
                        }
                    });
                }
            }
        }

        public async void LoadLastMessage(string requestno) {
            var xmpp = XMPPChatService.GetSingleton();
            var msg = await Task.Factory.StartNew(() => xmpp.GetLastMessageInChatRoom(XMPPHelper.GetRoomStr("roomchat_" + requestno)));
            if (msg != null) {
                var dept = "";
                var userid = "";
                var name = "";
                xmpp.ProccessMessage(msg.toJIDResource, ref dept, ref userid, ref name);
                IMChatNickName = name + ": ";
                IMChatDept = dept;
                IMChatMessage = msg.body;

                if (msg.stanza != null && msg.stanza.Contains("jabber:x:data")) {
                    IMChatMessage += RollsMary.Share.IM.Resources.Lang.txtPhoto_IM;
                }
            }
            //IMChatNickName = "test";
        }

        private SetDeptResponseRoomRp SaveDeptResponseRoom(RoomResponseModel pRoomResponse, char pActionType) {
            try {
                var _rt = new SetDeptResponseRoomRt {
                    pReturnResult = 'Y',
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                    pDeptRespRoomLst = new[] { this.ConvertToSetDeptResponseRoomResult(pRoomResponse, pActionType) }
                };

                return this.__repositoty.SetDeptResponseRoom(_rt);
            } catch (Exception e) {
                return new SetDeptResponseRoomRp { msg = e.Message };
            }
        }

        private SetDeptResponseRoomResult ConvertToSetDeptResponseRoomResult(RoomResponseModel pRoomResponse, char pActionType) {
            return new SetDeptResponseRoomResult {
                RowID = pActionType == 'I' ? 0 : pRoomResponse.RowId,
                wHotelRid = pRoomResponse.HotelRid ?? 0,
                wRoomRid = pRoomResponse.RoomTypeRid ?? 0,
                wDeptReqRoomRid = pActionType == 'I' ? this.DeptRequestRoomRid : pRoomResponse.DeptRequestRoomRid,
                wBigBedCount = pRoomResponse.BigBedRoomAmt,
                wTwinBedCount = pRoomResponse.DoubleBedRoomAmt,
                wSetRoomCount = pRoomResponse.SuiteRoomAmt,
                wDayOfStay = pRoomResponse.DateOffset,
                wStartDate = pRoomResponse.CheckInDate.GetValueOrDefault(),
                wEndDate = pRoomResponse.CheckOutDate.GetValueOrDefault(),
                wRemark = pRoomResponse.Remark,
                wTotalAmount = pRoomResponse.TotalAmount,
                wIsApproved = pRoomResponse.IsApproved,
                wRepStatus = pRoomResponse.ResponseStatus ?? "P",
                wStatus = pActionType == 'I' ? "A" : pRoomResponse.Status,
                wCrtBy = pActionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : pRoomResponse.CrtByRid,
                wCrtDt = pActionType == 'I' ? DateTime.Now : pRoomResponse.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now
            };
        }

        private RoomResponseModel ConvertToRoomResponseModel(GetDeptResponseRoomLstResult pResult) {
            return pResult == null ? null : new RoomResponseModel(pResult.wDeptReqRoomRid) {
                RowId = pResult.RowID,
                BigBedRoomAmt = pResult.wBigBedCount,
                DoubleBedRoomAmt = pResult.wTwinBedCount,
                SuiteRoomAmt = pResult.wSetRoomCount,
                CheckInDate = pResult.wStartDate,
                CheckOutDate = pResult.wEndDate,
                HotelRid = pResult.wHotelRid,
                RoomTypeRid = pResult.wRoomRid,
                Remark = pResult.wRemark,
                TotalAmount = pResult.wTotalAmount,
                IsApproved = pResult.wIsApproved,
                ResponseStatus = pResult.wRepStatus,
                CrtByRid = pResult.wCrtBy,
                CrtByName = "",
                CrtDt = pResult.wCrtDt,
                UpdByRid = pResult.wUpdBy,
                UpdByName = "",
                UpdDt = pResult.wUpdDt,
                Status = pResult.wStatus
            };
        }
    }
}
