using CRM.Booking.BookingService;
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
        private bool __isRollingLoaded;
        private IBookingRepository __repositoty;
        private RoomResponseModel __editRoomResponse;
        private List<RoomResponseModel> __editRoomResponseHistory = new List<RoomResponseModel>();

        // 部門酒店訂房（eDeptReqRoom.RowID）
        public long DeptRequestRoomRid { get; set; }
        // 部門酒店訂房（eDeptReqRoom.wRequestNo）
        public string RequestNo { get; set; }
        // 酒店
        public long? HotelRid { get; set; }
        // 酒店房間
        public long? RoomTypeRid { get; set; }
        // 入住日期
        public DateTime? CheckInDate { get; set; } = DateTime.Now.Date;
        // 退房日期
        public DateTime? CheckOutDate { get; set; } = DateTime.Now.Date.AddDays(1);

        // 允許添加訂房回覆（同時剔新增、更新權限）
        public Visibility IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand) && this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        // 允許保存訂房回覆
        public Visibility IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        // 允許刪除訂房回覆
        public Visibility IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand) ? Visibility.Visible : Visibility.Hidden;

        // 回覆是否可見
        private bool __isResponseVisible;
        public bool IsResponseVisible {
            get { return __isResponseVisible; }
            set { this.SetValue(ref __isResponseVisible, value); }
        }

        // 訂房戶口
        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set {
                // 戶口已改變，且Detail可見，Get Agent Rolling
                if (this.SetValue(ref __agentCodeIn, value)) {
                    // 沒有加載過轉碼
                    this.__isRollingLoaded = false;
                    // 如果當前可見，立即更新轉碼，否則下次可見時再更新轉碼
                    if (this.IsResponseVisible)
                        this.LoadRollingSummary();
                }
            }
        }

        // 戶口轉碼
        private ObservableCollection<RollingModel> __rollingLst;
        public ObservableCollection<RollingModel> RollingLst {
            get { return __rollingLst ?? (__rollingLst = new ObservableCollection<RollingModel>()); }
        }

        // 訂房回覆
        private ObservableCollection<RoomResponseModel> __roomResponseLst;
        public ObservableCollection<RoomResponseModel> RoomResponseLst {
            get { return __roomResponseLst ?? (__roomResponseLst = new ObservableCollection<RoomResponseModel>()); }

        }

        #region WeChat
        // 是否打開IM版面
        private bool __isIMChatOpened;
        public bool IsIMChatOpened {
            get { return __isIMChatOpened; }
            set { this.SetValue(ref __isIMChatOpened, value); }
        }

        // 最後回覆的部門
        public string IMChatDeptColor => DeptLst.GetDeptColor(this.IMChatDept);

        // 最後回覆的部門
        private string __imChatDept;
        public string IMChatDept {
            get { return __imChatDept?.Trim(); }
            set {
                this.SetValue(ref __imChatDept, value);
                this.NotifyPropertyChanged(nameof(IMChatDeptColor));
            }
        }

        // 最後回覆的部門
        private string __imChatNickName;
        public string IMChatNickName {
            get { return __imChatNickName; }
            set { this.SetValue(ref __imChatNickName, value); }
        }

        // 最後回覆的消息
        private string __imChatMessage;
        public string IMChatMessage {
            get { return __imChatMessage; }
            set { this.SetValue(ref __imChatMessage, value); }
        }

        // 未讀數量
        private ulong __unreadMessageCount;
        public ulong UnreadMessageCount {
            get { return __unreadMessageCount; }
            set { this.SetValue(ref __unreadMessageCount, value); }
        }
        #endregion

        #region ICOMMAND
        public ICommand RoomResponseSaveCommand => this.Binding_RelayCommand(CommandLst.SaveCommand);

        public ICommand RoomResponseDeleteCommand => this.Binding_RelayCommand(CommandLst.DelCommand);
        #endregion

        #region CONSTRUCTOR
        public RoomResponseViewModel() {
            this.__repositoty = new BookingRepository();

            // 三月轉碼
            this.RollingLst.Add(new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date });
            this.RollingLst.Add(new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-1) });
            this.RollingLst.Add(new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-2) });
        }
        #endregion


        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = "DEPTRESPONSEROOM_ROOM";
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
                var _rp = await Task.Run(() => this.SaveDeptResponseRoom(_roomResponse, pActionType));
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
                    ShowMessage(DialogType.Error, _rp.msg);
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
                var _rp = await Task.Run(() => this.SaveDeptResponseRoom(_roomResponse, 'D'));
                if (_rp?.msg == "OK") {
                    this.RoomResponseLst.Remove(_roomResponse);

                    Messenger.Default.Send("Saved_Command", typeof(RoomResponseViewModel));
                    Messenger.Default.Send(_roomResponse.DeptRequestRoomRid, typeof(RoomResponseViewModel));
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _roomResponse.IsBusy = false;
            }
        }
        #endregion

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
                    case nameof(_roomResponse.TotalRoomAmt):
                        this.LoadHotelRoomAmount(_roomResponse);
                        break;
                    default:
                        break;
                }
            }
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
            if (roomResponse?.IsEditabled == true) {
                roomResponse.IsEdit = true;

                var copyRoomResponse = new RoomResponseModel(roomResponse.DeptRequestRoomRid);
                RollsMary.Share.Utils.CopyClassProperties(roomResponse, ref copyRoomResponse);
                this.__editRoomResponseHistory.Add(copyRoomResponse);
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
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.msgConfirmSaveOrNotBeforeExit, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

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

        #region LOADDATE
        public void LoadData() {
            if (this.IsResponseVisible) {
                this.LoadDeptResponseRoom();

                if (!this.__isRollingLoaded)
                    this.__isRollingLoaded = this.LoadRollingSummaryCallback(this.LoadRollingSummary(this.AgentCodeIn));

                this.LoadLastMessage(RequestNo);
            }
        }

        private async void LoadRollingSummary() {
            var _rp = await Task.Run(() => this.LoadRollingSummary(this.AgentCodeIn));
            this.__isRollingLoaded = this.LoadRollingSummaryCallback(_rp);
        }

        private GetRollingAndWinLossForThreeMonthRp LoadRollingSummary(string pAgentCodeIn) {
            var _rt = new GetRollingAndWinLossForThreeMonthRt {
                pAgentCodeIn = pAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repositoty.GetRollingAndWinLossForThreeMonth(_rt);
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
            var _rp = await Task.Run(() => this.LoadDeptResponseRoom(this.DeptRequestRoomRid));

            Application.Current?.Dispatcher.Invoke(() => this.LoadDeptResponseRoomCallback(_rp));
        }

        private GetDeptResponseRoomLstRp LoadDeptResponseRoom(long pDeptReqRoomRid) {
            var _rt = new GetDeptResponseRoomLstRt {
                pDeptReqRoomRid = pDeptReqRoomRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pDeptReqRoomRid <= 0 ? null : __repositoty.GetDeptResponseRoomLst(_rt);
        }

        private void LoadDeptResponseRoomCallback(GetDeptResponseRoomLstRp rp) {
            if (rp?.msg == "OK") {
                this.RoomResponseLst.Remove(item => item.RowId > 0);
                if (rp.wLst?.Length > 0) {
                    var list = rp.wLst.Select(result => this.SetRoomResponseModel(result)).Where(item => item != null);
                    this.RoomResponseLst.AddRange(list);

                }
            }
        }

        private void LoadHotelRoomAmount(RoomResponseModel RoomResponse) {
            var _roomResponse = RoomResponse;
            if (_roomResponse?.IsEdit == true) {
                if (_roomResponse.RoomTypeRid > 0 && _roomResponse.CheckInDate != null && _roomResponse.CheckOutDate != null) {
                    GetDeptReqRoomHotelDailyLstRp _rp = null;

                    BgWorker.DoWork(
                        () => {
                            var _rt = new GetDeptReqRoomHotelDailyLstRt {
                                pHotemRoomRid = _roomResponse.RoomTypeRid.Value,
                                pStartDate = _roomResponse.CheckInDate.Value,
                                pEndDate = _roomResponse.CheckOutDate.Value
                            };

                            _rp = this.__repositoty.GetDeptReqRoomHotelDailyLst(_rt);
                        },
                        () => {
                            if (_rp?.wLst?.Length > 0) {
                                _roomResponse.TotalAmount = _rp.wLst.Sum(item => item.wRoomPrice + item.wBreakfastPrice) * _roomResponse.TotalRoomAmt;
                            } else {
                                _roomResponse.TotalAmount = 0;
                            }
                        }
                    );
                }
            }
        }

        public async void LoadLastMessage(string requestno) {
            var xmpp = XMPPChatService.GetSingleton();
            var msg = await Task.Run(() => xmpp.GetLastMessageInChatRoom(XMPPHelper.GetRoomStr("roomchat_" + requestno)));
            if (msg != null) {
                var dept = "";
                var userid = "";
                var name = "";
                xmpp.ProccessMessage(msg.toJIDResource, ref dept, ref userid, ref name);
                IMChatNickName = name + ": ";
                IMChatDept = dept;
                IMChatMessage = msg.body;

                if (msg.stanza?.Contains("jabber:x:data") == true) {
                    IMChatMessage += RollsMary.Share.IM.Resources.Lang.txtPhoto_IM;
                }
            }
        }
        #endregion

        private SetDeptResponseRoomRp SaveDeptResponseRoom(RoomResponseModel pRoomResponse, char pActionType) {
            try {
                var _rt = new SetDeptResponseRoomRt {
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                    pDeptRespRoomLst = new[] { this.SetDeptResponseRoomResult(pRoomResponse, pActionType) }
                };

                return this.__repositoty.SetDeptResponseRoom(_rt);
            } catch (Exception e) {
                return new SetDeptResponseRoomRp { msg = e.Message };
            }
        }

        private SetDeptResponseRoomResult SetDeptResponseRoomResult(RoomResponseModel roomResponse, char actionType) {
            return new SetDeptResponseRoomResult {
                RowID = actionType == 'I' ? 0 : roomResponse.RowId,
                wHotelRid = roomResponse.HotelRid ?? 0,
                wRoomRid = roomResponse.RoomTypeRid ?? 0,
                wDeptReqRoomRid = actionType == 'I' ? this.DeptRequestRoomRid : roomResponse.DeptRequestRoomRid,
                wBigBedCount = roomResponse.BigBedRoomAmt,
                wTwinBedCount = roomResponse.DoubleBedRoomAmt,
                wSetRoomCount = roomResponse.SuiteRoomAmt,
                wDayOfStay = roomResponse.DateOffset,
                wStartDate = roomResponse.CheckInDate.GetValueOrDefault(),
                wEndDate = roomResponse.CheckOutDate.GetValueOrDefault(),
                wRemark = roomResponse.Remark,
                wTotalAmount = roomResponse.TotalAmount,
                wIsApproved = roomResponse.IsApproved,
                wRepStatus = roomResponse.ResponseStatus ?? "P",
                wStatus = actionType == 'I' ? "A" : roomResponse.Status,
                wCrtBy = actionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : roomResponse.CrtByRid,
                wCrtDt = actionType == 'I' ? DateTime.Now : roomResponse.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now
            };
        }

        private RoomResponseModel SetRoomResponseModel(GetDeptResponseRoomLstResult result) {
            return result == null ? null : new RoomResponseModel(result.wDeptReqRoomRid) {
                RowId = result.RowID,
                BigBedRoomAmt = result.wBigBedCount,
                DoubleBedRoomAmt = result.wTwinBedCount,
                SuiteRoomAmt = result.wSetRoomCount,
                CheckInDate = result.wStartDate,
                CheckOutDate = result.wEndDate,
                HotelRid = result.wHotelRid,
                RoomTypeRid = result.wRoomRid,
                Remark = result.wRemark,
                TotalAmount = result.wTotalAmount,
                IsApproved = result.wIsApproved,
                ResponseStatus = result.wRepStatus,
                CrtByRid = result.wCrtBy,
                CrtByName = "",
                CrtDt = result.wCrtDt,
                UpdByRid = result.wUpdBy,
                UpdByName = "",
                UpdDt = result.wUpdDt,
                Status = result.wStatus
            };
        }
    }
}
