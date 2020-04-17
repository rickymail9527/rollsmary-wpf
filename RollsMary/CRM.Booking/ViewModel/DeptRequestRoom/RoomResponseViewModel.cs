using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using CRM.Booking.Model.DeptRequestRoom;
using CRM.Booking.Service;
using CRM.Booking.View;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Service;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomResponseViewModel : DeptRoomBase {
        private bool __isRollingLoaded;
        private RoomResponseModel __editRoomResponse;
        private List<RoomResponseModel> __editRoomResponseHistory = new List<RoomResponseModel>();
        private readonly IBookingRepository __repositoty = new BookingRepository();

        // 客人取消1(CL)、客人取消2(CL2)、需求更正(RU)、CS更正(CS_RU）
        // Save Action Binding To DeptRoomMsgViewModel
        public Func<RoomResponseModel, Task<bool>> SaveDeptRespRoom => this.SaveDeptResponseRoom;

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
        // 特別事件
        public long EventRid { get; set; }
        // 要求部門
        public string RequestDeptCd { get; set; }
        // 申請部門
        private string __applyDeptCd;
        public string ApplyDeptCd {
            get { return __applyDeptCd; }
            set {
                if (this.SetValue(ref __applyDeptCd, value)) {
                    // 如果申請部門發生變化，如果有新增的Sub Record，Click佐Create Button，尚未保存，要自動轉一下部門狀態
                    this.RoomResponseLst.Where(item => item.RowId == 0).Foreach(item => item.DeptStatus = (__applyDeptCd == "CS_ROOM" && this.RequestDeptCd == "ROOM") || __applyDeptCd == this.RequestDeptCd ? "CB" : "RA");
                }
            }
        }

        // 要求人
        public long? ApplyStaffRid { get; set; }
        // 跟進人
        private long? __followedStaffRid;
        public long? FollowedStaffRid {
            get { return __followedStaffRid; }
            set { this.SetValue(ref __followedStaffRid, value); }
        }

        // 回覆是否可見（RoomRequestModel反射設置值）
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

        // 集團轉碼
        private ObservableCollection<RollingModel> __groupRollingLst;
        public ObservableCollection<RollingModel> GroupRollingLst {
            get {
                return __groupRollingLst ?? (__groupRollingLst = new ObservableCollection<RollingModel> {
                    new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date },
                    new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-1) },
                    new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-2) }
                });
            }
        }

        // 場館轉碼
        private ObservableCollection<RollingModel> __companyRollingLst;
        public ObservableCollection<RollingModel> CompanyRollingLst {
            get {
                return __companyRollingLst ?? (__companyRollingLst = new ObservableCollection<RollingModel> {
                    new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date },
                    new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-1) },
                    new RollingModel(this.AgentCodeIn) { Date = DateTime.Now.Date.AddMonths(-2) }
                });
            }
        }

        // 共通積分
        private decimal __sharePointAmt;
        public decimal SharePointAmt {
            get { return __sharePointAmt; }
            set { this.SetValue(ref __sharePointAmt, value); }
        }

        // 永利積分
        private decimal __noSharePointAmt;
        public decimal NoSharePointAmt {
            get { return __noSharePointAmt; }
            set { this.SetValue(ref __noSharePointAmt, value); }
        }

        // 佣金
        private decimal __commissionAmt;
        public decimal CommissionAmt {
            get { return __commissionAmt; }
            set { this.SetValue(ref __commissionAmt, value); }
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

        private ObservableCollection<IMChatMessageModel> __IMChatMessageLst;
        public ObservableCollection<IMChatMessageModel> IMChatMessageLst {
            get { return __IMChatMessageLst ?? (__IMChatMessageLst = new ObservableCollection<IMChatMessageModel>()); }
        }

        // 未讀數量
        private ulong __unreadMessageCount;
        public ulong UnreadMessageCount {
            get { return __unreadMessageCount; }
            set { this.SetValue(ref __unreadMessageCount, value); }
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = wFunctionCd;
            base.ResetCommand();

            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _roomResponse = this.__editRoomResponse;
            var _message = string.Empty;
            if (!_roomResponse.IsValid(out _message)) {
                var propertyValue = typeof(Lang).GetProperty(_message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? _message : propertyValue));
                return false;
            } else if (LoginDept == "CS_ROOM" && _roomResponse.RowId > 0 && new[] { "P", "C" }.Contains(_roomResponse.OldResponseStatus) && this.FollowedStaffRid.GetValueOrDefault(0) <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtFollowStaffTitle));
                return false;
            } else if (_roomResponse.RowId <= 0 && _roomResponse.CheckInDate < DateTime.Today) {
                ShowMessage(DialogType.Caution, Lang.txtCheckInDateLessThanTodayError);
                return false;
            } else if (_roomResponse.RowId > 0 && (_roomResponse.OldResponseStatus == "NEW" || _roomResponse.OldResponseStatus == "P") && _roomResponse.CheckInDate < DateTime.Today) {
                if (MessageBox.Show(Lang.txtCheckInDateLessThanTodayTips, string.Empty, MessageBoxButton.YesNo) != MessageBoxResult.Yes) {
                    return false;
                }
            } else {
                if (_roomResponse.RowId > 0 && (_roomResponse.OldDeptStatus == "CB" && _roomResponse.DeptStatus == "RA") || (_roomResponse.OldDeptStatus == "RA" && _roomResponse.DeptStatus == "CB")) {
                    if (MessageBox.Show(string.Format(Lang.txtChangeDeptStatus.Replace("/r/n", "\r\n"), _roomResponse.DeptStatusLst.First(x => x.Key == _roomResponse.DeptStatus).Title)) == MessageBoxResult.No) {
                        return false;
                    }
                }
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomResponse清空了
            var _roomResponse = this.__editRoomResponse;

            // 數據沒有變化，不保存
            //var historyRoomResponse = this.__editRoomResponseHistory.FirstOrDefault(item => item.RowId == _roomResponse.RowId);
            //if (historyRoomResponse != null) {
            //    string oldValue = JsonConvert.SerializeObject(historyRoomResponse);
            //    string newValue = JsonConvert.SerializeObject(_roomResponse);

            //    if (oldValue == newValue) {
            //        _roomResponse.IsEdit = false;
            //        return;
            //    }
            //}

            if (_roomResponse?.IsBusy == false) {
                var _oldDeptStatus = _roomResponse.OldDeptStatus;
                // CS更正Popup更正內容View
                // 需求申請（RA） --> 客人取消（CL）
                // 需求申請（RA）、需求更正（RU） --> CS更正（CS_RU）
                // CS確認（CS_RC）、CS更正（CS_RU） --> 需求更正（RU）
                // CS確認（CS_RC）、CS更正（CS_RU） --> 需求取消2（CL2）
                //if ((_oldDeptStatus == "RA" && _roomResponse.DeptStatus == "CL")
                //    || ((_oldDeptStatus == "RA" || _oldDeptStatus == "RU") && _roomResponse.DeptStatus == "CS_RU")
                //    || ((_oldDeptStatus == "CS_RC" || _oldDeptStatus == "CS_RU") && _roomResponse.DeptStatus == "RU")
                //    || ((_oldDeptStatus == "CS_RC" || _oldDeptStatus == "CS_RU" || _oldDeptStatus == "CS_ST") && _roomResponse.DeptStatus == "CL2")) {
                //    _roomResponse.ShowDeptRoomMsg = true;
                //}

                // 2019-02-26：中央訂房部在“普通事件”下可以隨便改狀態
                if ((_oldDeptStatus != "CL" && _roomResponse.DeptStatus == "CL")
                 || (_oldDeptStatus != "CS_RU" && _roomResponse.DeptStatus == "CS_RU")
                 || (_oldDeptStatus != "RU" && _roomResponse.DeptStatus == "RU")
                 || (_oldDeptStatus != "CL2" && _roomResponse.DeptStatus == "CL2")) {
                    _roomResponse.ShowDeptRoomMsg = true;
                } else {
                    _roomResponse.IsBusy = true;
                    await this.SaveDeptResponseRoom(_roomResponse);
                    _roomResponse.IsBusy = false;
                }
            }
        }

        public override bool Before_DelCommand() {
            // 如果是刪除新增需求（未保存），直接刪除就可以，不需要Call wcf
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
                    case nameof(_roomResponse.TotalRoomQty):
                        this.LoadHotelRoomAmount(_roomResponse);
                        break;
                    default:
                        break;
                }
            }
        }

        public void AddRoomResponse(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            //var _rep = new RoomResponseModel(this.DeptRequestRoomRid, LoginInfo.wDept?.ToUpper() == "ROOM" ? "CB" : "RA", "P") {
            //    IsEdit = true,
            //    HotelRid = this.HotelRid,
            //    RoomTypeRid = this.RoomTypeRid,
            //    CheckInDate = this.CheckInDate,
            //    CheckOutDate = this.CheckOutDate,
            //    DeptStatus = LoginInfo.wDept?.ToUpper() == "ROOM" ? "CB" : "RA"
            //};

            // this.RoomResponseLst.Insert(0, _rep);

            // 2019-01-03
            var _req = roomRequest;
            if (_req != null) {
                var _deptStatus = (_req.ApplyDeptCd == "CS_ROOM" && _req.RequestDeptCd == "ROOM") || _req.RequestDeptCd == _req.ApplyDeptCd ? "CB" : "RA";

                var _rep = new RoomResponseModel(_req.RowId, _deptStatus, "NEW") {
                    IsEdit = true,
                    BigBedRoomQty = _req.BigBedRoomQty,
                    DoubleBedRoomQty = _req.DoubleBedRoomQty,
                    SuiteRoom1Qty = _req.SuiteRoom1Qty,
                    SuiteRoom2Qty = _req.SuiteRoom2Qty,
                    SuiteRoom3Qty = _req.SuiteRoom3Qty,
                    HotelRid = _req.HotelRid,
                    CheckInDate = _req.CheckInDate,
                    CheckOutDate = _req.CheckOutDate,
                    DeptStatus = _deptStatus
                };

                this.RoomResponseLst.Insert(0, _rep);

                // 從需求把房間數量帶了過來，此處要計算一次總值
                this.LoadHotelRoomAmount(_rep);
            }
        }

        public void SaveRoomResponse(RoomResponseModel roomResponse) {
            this.__editRoomResponse = roomResponse;
        }

        public void EditRoomResponse(RoomResponseModel roomResponse) {
            if (roomResponse?.IsEditabled == true) {
                roomResponse.IsEdit = true;

                var copyRoomResponse = new RoomResponseModel(roomResponse.DeptRequestRoomRid, roomResponse.DeptStatus, roomResponse.ResponseStatus);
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
                        this.SaveCommand.Execute(roomResponse);
                    }
                }
            }
        }

        public void DeleteRoomResponse(RoomResponseModel roomResponse) {
            this.__editRoomResponse = roomResponse;
        }

        public void CreateBookingHotel(RoomResponseModel roomResponse) {
            if (this.RequestNo.StartsWith("T")) { // SunTrip
                roomResponse.ShowSunTripBookingHotelView = true;
            } else {
                var _reqCountRid = default(long?);

                if (this.RequestNo.StartsWith("P")) // SunPeople
                    _reqCountRid = SysInfo.mServiceCounter?.Where(item => item.wStatus == 'A').FirstOrDefault(item => item.wCode == "CR")?.RowID;

                var result = new GetHotelBookingRequestResult {
                    wHotelRid = roomResponse.HotelRid?.ToString(),
                    wNumberOfRoom = roomResponse.TotalRoomQty,
                    wStartDate = roomResponse.CheckInDate.Value,
                    wEndDate = roomResponse.CheckOutDate.Value,
                    wDayOfStay = roomResponse.DateOffset,
                    wRegionCode = roomResponse.RegionCd,
                    wAgentCodeIn = this.AgentCodeIn,
                    wDebitAgentCodeIn = this.AgentCodeIn,
                    wDebitCounterRid = LoginInfo.wServiceCounterRid,
                    wReqCounterRid = _reqCountRid ?? LoginInfo.wServiceCounterRid,
                    wReqDepartment = DeptRoomStaffLst.GetUsrDept(this.ApplyStaffRid.GetValueOrDefault()),
                    wReqUserRid = this.ApplyStaffRid,
                    wAsstBooker = DeptRoomStaffLst.GetUsrName(this.ApplyStaffRid.GetValueOrDefault()),
                    wAssBookerTel = DeptRoomStaffLst.GetUsrTel(this.ApplyStaffRid.GetValueOrDefault())
                };

                ModelBase _param = new ModelBase() { bRowID = roomResponse.RowId, bData = result, bActionType = ActionType.INSERT, bPageActionType = "DeptRequestRoom", bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
                CreatePopup(typeof(HotelBookingDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadDeptResponseRoom();
            }
        }

        public void OpenBookingHotel(RoomResponseModel roomResponse) {
            ModelBase _param = new ModelBase() { bRowID = roomResponse.HotelBookingRid, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(HotelBookingDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

            this.LoadDeptResponseRoom();
        }
        #endregion

        #region LOADDATE
        public void LoadData() {
            if (this.IsResponseVisible) {
                this.LoadDeptResponseRoom();

                this.LoadRollingSummary();

                //if (!this.__isRollingLoaded)
                //    this.__isRollingLoaded = this.LoadRollingSummaryCallback(this.LoadRollingSummary(this.AgentCodeIn));

                this.LoadLastMessage(RequestNo);
            }
        }

        private async void LoadRollingSummary() {
            if (!this.__isRollingLoaded) {
                var _rp = await Task.Run(() => this.LoadRollingSummary(this.AgentCodeIn, this.DeptRequestRoomRid));
                this.__isRollingLoaded = this.LoadRollingSummaryCallback(_rp);
            }
        }

        private GetRollingWinLossForDeptRoomRp LoadRollingSummary(string pAgentCodeIn, long pDeptReqRoomRid) {
            var _rt = new GetRollingWinLossForDeptRoomRt {
                pAgentCodeIn = pAgentCodeIn,
                pDeptReqRoomRid = pDeptReqRoomRid,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repositoty.GetRollingWinLossForDeptRoom(_rt);
        }

        private bool LoadRollingSummaryCallback(GetRollingWinLossForDeptRoomRp rp) {
            if (rp?.msg == "OK") {
                // 集團轉碼
                if (rp.GroupRollingLst?.Length > 0) {
                    this.GroupRollingLst.Foreach(item => {
                        var result = rp.GroupRollingLst.FirstOrDefault(x => x.wYearMonth == item.Date.ToString("yyyyMM"));
                        if (result != null) {
                            item.RollingAmt = result.wRollingHKD / 10000; // 單位【萬】
                            item.RollingPercent = result.wWinLossRatio;
                        }
                    });
                }

                // 場館轉碼
                if (rp.CompanyRollingLst?.Length > 0) {
                    this.CompanyRollingLst.Foreach(item => {
                        var result = rp.CompanyRollingLst.FirstOrDefault(x => x.wYearMonth == item.Date.ToString("yyyyMM"));
                        if (result != null) {
                            item.RollingAmt = result.wRollingHKD / 10000; // 單位【萬】
                            item.RollingPercent = result.wWinLossRatio;
                        }
                    });
                }

                // 消費積分
                if (rp.ExpPoint != null) {
                    this.SharePointAmt = rp.ExpPoint.SharePointAmt;
                    this.NoSharePointAmt = rp.ExpPoint.NoSharePointAmt;
                    this.CommissionAmt = rp.ExpPoint.CommissionAmt;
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
                this.__editRoomResponseHistory.Remove(item => item.RowId > 0);
                if (rp.wLst?.Length > 0) {
                    var _lst = rp.wLst.Where(item => item != null).Select(result => this.SetRoomResponseModel(result));
                    this.RoomResponseLst.AddRange(_lst);

                    // 設置【部門狀態】IsEnabled = true(可選)，默認IsEnabled = false（不可選）
                    this.RoomResponseLst.Foreach(item => {
                        switch (item.DeptStatus) {
                            case "CB":  // 客人自訂
                                if (LoginDept == "CS_ROOM") { // 中央服務部
                                    if (item.OldResponseStatus == "NEW") { // 需求狀態為"新增中"時可以自選"部門狀態"(客人自訂/需求申請)
                                        if (this.RoomResponseLst.Count(x => x.RowId > 0 && x.OldResponseStatus != "CL") == 1) {
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CB" || x.Key == "RA" || x.Key == "CS_MM")); // 客人自訂、需求申請、輸入錯誤
                                        } else { // 如果有多條記錄, 只可以做“輸入錯誤”，否則多條的情況可以修改，會出現既有“需求申請”，又有“客人自訂”，整個flow就會出現混亂
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_MM"));
                                        }
                                    } else {
                                        item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CL3" || x.Key == "CS_AH" || x.Key == "CS_MM")); // 客人取消3、確認派房、輸入錯誤

                                        // 房務部有 場館、市場、貴賓服務部 權限
                                        // 如果係房務部起的“客人自訂”，冇“排隊”選項
                                        if (ApplyDeptCd != "CS_ROOM") {
                                            if (this.WorkflowDept.Contains(ApplyDeptCd) || (!new[] { "CS_ROOM", "SC_ROOM", "DEVELOP", "HOUSEKEEPER" }.Contains(ApplyDeptCd) && this.WorkflowDept.Contains("DEVELOP")))
                                                item.DeptStatusLst.Where(x => x.IsEnabled == false).Foreach(x => x.IsEnabled = (x.Key == "RQ")); // 排隊
                                        }
                                    }
                                } else { // 市場部、VIP部
                                    if (item.OldResponseStatus == "NEW") { // 需求狀態為"新增中"時可以自選"部門狀態"(客人自訂/需求申請)
                                        if (this.RoomResponseLst.Count(x => x.RowId > 0 && x.OldResponseStatus != "CL") == 1) {
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CB" || x.Key == "RA" || x.Key == "CS_MM")); // 客人自訂、需求申請、輸入錯誤
                                        } else { // 如果有多條記錄, 只可以做“輸入錯誤”，否則多條的情況可以修改，會出現既有“需求申請”，又有“客人自訂”，整個flow就會出現混亂
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_MM"));
                                        }
                                    } else {
                                        // 如果係房務部起的“客人自訂”，冇“排隊”選項
                                        if (ApplyDeptCd != "CS_ROOM") {
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "RQ")); // 排隊
                                        }
                                    }
                                }
                                break;
                            case "RQ": // 排隊
                                item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CB" || x.Key == "CL")); // 排隊

                                // 房務部有 場館、市場、貴賓服務部 權限
                                if (LoginDept == "CS_ROOM" && (this.WorkflowDept.Contains(ApplyDeptCd) || (!new[] { "CS_ROOM", "SC_ROOM", "DEVELOP", "HOUSEKEEPER" }.Contains(ApplyDeptCd) && this.WorkflowDept.Contains("DEVELOP"))))
                                    item.DeptStatusLst.Where(x => x.IsEnabled == false).Foreach(x => x.IsEnabled = (x.Key == "CS_MM")); // 輸入錯誤
                                break;
                            case "CS_RA": // CS直批
                            case "RC": // 需求確認 
                                item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CL3" || x.Key == "CS_AH" || x.Key == "CS_MM")); // 客人取消3、確認派房、輸入錯誤
                                break;
                            case "RA": // 需求申請
                                if (LoginDept == "CS_ROOM") { // 中央服務部
                                    if (item.OldResponseStatus == "NEW") { // 需求狀態為"新增中"時可以自選"部門狀態"(客人自訂/需求申請)
                                        if (this.RoomResponseLst.Count(x => x.RowId > 0 && x.OldResponseStatus != "CL") == 1) {
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CB" || x.Key == "RA" || x.Key == "CS_MM")); // 客人自訂、需求申請、輸入錯誤
                                        } else { // 如果有多條記錄, 只可以做“輸入錯誤”，否則多條的情況可以修改，會出現既有“需求申請”，又有“客人自訂”，整個flow就會出現混亂
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_MM"));
                                        }
                                    } else {
                                        item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_RQ" || x.Key == "CS_RA" || x.Key == "CS_RC" || x.Key == "CS_RU" || x.Key == "CS_ST" || x.Key == "CS_UQ" || x.Key == "CS_MM")); // CS排隊、 CS直批、CS拒絕、CS確認、CS更正、CS轉介太旅、不達標、不需要、輸入錯誤

                                        // 房務部有 場館、市場、貴賓服務部 權限
                                        if (this.WorkflowDept.Contains(ApplyDeptCd) || (!new[] { "CS_ROOM", "SC_ROOM", "DEVELOP", "HOUSEKEEPER" }.Contains(ApplyDeptCd) && this.WorkflowDept.Contains("DEVELOP")))
                                            item.DeptStatusLst.Where(x => x.IsEnabled == false).Foreach(x => x.IsEnabled = x.Key == "CL"); // 客人取消1（CS確認前）
                                    }
                                } else {
                                    if (item.OldResponseStatus == "NEW") { // '中央訂房部'介面內新增的訂單的需求狀態為"新增中"時可以自選"部門狀態"(客人自訂/需求申請)
                                        if (this.RoomResponseLst.Count(x => x.RowId > 0 && x.OldResponseStatus != "CL") == 1) {
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CB" || x.Key == "RA" || x.Key == "CS_MM")); // 客人自訂、需求申請、輸入錯誤
                                        } else { // 如果有多條記錄, 只可以做“輸入錯誤”，否則多條的情況可以修改，會出現既有“需求申請”，又有“客人自訂”，整個flow就會出現混亂
                                            item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_MM"));
                                        }
                                    }
                                    //else if (LoginDept == "SC_ROOM") { // 場館服務部
                                    //    item.DeptStatusLst.Foreach(x => x.IsEnabled = x.Key == "CS_ST" || x.Key == "CL"); // CS轉介太旅、 客人取消1（CS確認前）
                                    //} 
                                    else { // 市場部、VIP部
                                        item.DeptStatusLst.Foreach(x => x.IsEnabled = x.Key == "CL"); // 客人取消1（CS確認前）
                                    }
                                }
                                break;
                            case "CS_RQ": // 排隊
                                if (LoginDept == "CS_ROOM") { // 房務部權限
                                    item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_RQ" || x.Key == "CS_RA" || x.Key == "CS_RC" || x.Key == "CS_RU" || x.Key == "CS_ST" || x.Key == "CS_UQ" || x.Key == "CS_MM")); // CS排隊、 CS直批、CS拒絕、CS確認、CS更正、CS轉介太旅、不達標、不需要、輸入錯誤

                                    // 房務部有 場館、市場、貴賓服務部 權限
                                    if (this.WorkflowDept.Contains(ApplyDeptCd) || (!new[] { "CS_ROOM", "SC_ROOM", "DEVELOP", "HOUSEKEEPER" }.Contains(ApplyDeptCd) && this.WorkflowDept.Contains("DEVELOP")))
                                        item.DeptStatusLst.Where(x => x.IsEnabled == false).Foreach(x => x.IsEnabled = x.Key == "CL2"); // 客人取消2
                                } else { // 市場部、VIP部
                                    item.DeptStatusLst.Foreach(x => x.IsEnabled = x.Key == "CL2"); // 客人取消2
                                }
                                break;
                            case "RU":
                                item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CS_RQ" || x.Key == "CS_RA" || x.Key == "CS_RC" || x.Key == "CS_RU" || x.Key == "CS_ST" || x.Key == "CS_UQ" || x.Key == "CS_MM")); // CS排隊、 CS直批、CS拒絕、CS確認、CS更正、CS轉介太旅、不達標、不需要、輸入錯誤
                                break;
                            case "CS_RC":
                            case "CS_RU":
                                item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "RC" || x.Key == "RU" || x.Key == "CL2")); // 需求確認、需求更正、客人取消2

                                // 房務部有 場館、市場、貴賓服務部 權限
                                if (LoginDept == "CS_ROOM" && (this.WorkflowDept.Contains(ApplyDeptCd) || (!new[] { "CS_ROOM", "SC_ROOM", "DEVELOP", "HOUSEKEEPER" }.Contains(ApplyDeptCd) && this.WorkflowDept.Contains("DEVELOP"))))
                                    item.DeptStatusLst.Where(x => x.IsEnabled == false).Foreach(x => x.IsEnabled = (x.Key == "CS_MM")); // 輸入出錯
                                break;
                            case "CS_AH":
                                item.DeptStatusLst.Foreach(x => x.IsEnabled = (x.Key == "TK")); // 已取匙
                                break;
                            default:
                                break;
                        }

                        // item.DeptStatusLst.Where(x => x.Key == item.DeptStatus).Foreach(x => x.IsEnabled = true);
                    });

                    // 設置【需求狀態】IsEnabled = true(可選)，默認IsEnabled = false（不可選）
                    this.RoomResponseLst.Foreach(item => {
                        switch (item.DeptStatus) {
                            case "CB":
                            case "RA": // 新增中
                                item.RespStatusLst.Foreach(x => x.IsEnabled = (x.Key == "P")); // 處理中
                                break;
                            case "CL2":  // 客人取消(2)
                                item.RespStatusLst.Foreach(x => x.IsEnabled = (x.Key == "CL")); // 客人取消
                                break;
                            case "CS_AH": // 確認派房
                            case "TK": // 已取匙
                                item.RespStatusLst.Foreach(x => x.IsEnabled = (x.Key == "P" || x.Key == "CL" || x.Key == "C")); // 確認派房
                                break;
                            case "CS_ST": // CS轉介太旅
                                item.RespStatusLst.Foreach(x => x.IsEnabled = (x.Key == "P" || x.Key == "CL" || x.Key == "C"));
                                break;
                            default:
                                break;
                        }
                    });
                }
            }
        }

        private RoomResponseModel SetRoomResponseModel(GetDeptResponseRoomLstResult result) {
            var _result = result == null ? null : new RoomResponseModel(result.wDeptReqRoomRid, result.wDeptStatus, result.wRepStatus) {
                RowId = result.RowID,
                BigBedRoomQty = result.wBigBedQty,
                DoubleBedRoomQty = result.wTwinBedQty,
                SuiteRoom1Qty = result.wSuiteRoom1Qty,
                SuiteRoom2Qty = result.wSuiteRoom2Qty,
                SuiteRoom3Qty = result.wSuiteRoom3Qty,
                CheckInDate = result.wStartDate,
                CheckOutDate = result.wEndDate,
                RegionCd = result.wRegionCd,
                EventType = result.wEventType,
                HotelRid = result.wHotelRid,
                RoomTypeRid = result.wRoomRid,
                Remark = result.wRemark,
                TotalAmount = result.wTotalAmount,
                IsApproved = result.wIsApproved == "Y" ? 'Y' : 'N',
                DeptStatus = result.wDeptStatus,
                ResponseStatus = result.wRepStatus,
                CrtByRid = result.wCrtBy,
                CrtByName = "",
                CrtDt = result.wCrtDt,
                UpdByRid = result.wUpdBy,
                UpdByName = "",
                UpdDt = result.wUpdDt,
                Status = result.wStatus,
                HotelBookingRid = result.wBookingRid,
                HotelRefNo = result.wHotelRefNo,
                GUID = result.wGUID,
                IsExtRoom = result.wIsExtRoom == "Y"
            };

            if (_result != null && result.wCheckInLst?.Length > 0) {
                _result.CheckInLst = new ObservableCollection<CheckInModel>(
                    result.wCheckInLst.OrderBy(item => item.wBookDate).Select(item => new CheckInModel {
                        BookDate = item.wBookDate,
                        CurrCode = item.wCurrCode,
                        Cost = item.wCost,
                        Price = item.wPrice,
                        BreakfastPrice = item.wBreakfastPrice,
                        ExtraBedPrice = item.wExtraBedPrice
                    })
                );
            }

            return _result;
        }

        // 最後三則消息
        public async void LoadLastMessage(string pRequestNo) {
            if (!string.IsNullOrWhiteSpace(pRequestNo)) {
                var xmpp = XMPPChatService.GetSingleton();
                var _lst = await Task.Run(() => xmpp.GetLastMessageInChatRoom(XMPPHelper.GetRoomStr("roomchat_" + pRequestNo)));
                if (_lst != null) {
                    this.IMChatMessageLst.Clear();

                    string dept;
                    string userid;
                    string name;
                    foreach (var msg in _lst.OrderBy(item => item.sentDate)) {
                        dept = string.Empty;
                        userid = string.Empty;
                        name = string.Empty;

                        xmpp.ProccessMessage(msg.toJIDResource, ref dept, ref userid, ref name);

                        var _msg = new IMChatMessageModel {
                            IMChatTime = DateTime.Parse("1970-01-01 08:00:00").AddMilliseconds(msg.sentDate),
                            IMChatDept = dept,
                            IMChatNickName = name + ": ",
                            IMChatMessage = $"{msg.body}{(msg.stanza?.Contains("jabber:x:data") == true ? RollsMary.Share.IM.Resources.Lang.txtPhoto_IM : string.Empty)}"
                        };

                        this.IMChatMessageLst.Insert(0, _msg);
                        if (this.IMChatMessageLst.Count > 3)
                            this.IMChatMessageLst.RemoveAt(3);
                    }
                }
            }
        }

        // 房間總值
        private void LoadHotelRoomAmount(RoomResponseModel RoomResponse) {
            var _roomResponse = RoomResponse;
            if (_roomResponse?.IsEdit == true) {
                if (_roomResponse.RoomTypeRid > 0 && _roomResponse.CheckInDate != null && _roomResponse.CheckOutDate != null) {
                    GetDeptReqRoomHotelDailyLstRp _rp = null;

                    BgWorker.DoWork(
                        () => {
                            var _rt = new GetDeptReqRoomHotelDailyLstRt {
                                pRoomRid = _roomResponse.RoomTypeRid.Value,
                                pStartDate = _roomResponse.CheckInDate.Value,
                                pEndDate = _roomResponse.CheckOutDate.Value
                            };

                            _rp = this.__repositoty.GetDeptReqRoomHotelDailyLst(_rt);
                        },
                        () => {
                            if (_rp?.wLst?.Length > 0) {
                                _roomResponse.TotalAmount = _rp.wLst.Sum(item => item.wRoomPrice + item.wBreakfastPrice) * _roomResponse.TotalRoomQty;
                                _roomResponse.CheckInLst = new ObservableCollection<CheckInModel>(
                                 _rp.wLst.OrderBy(item => item.wDate).Select(item => new CheckInModel {
                                     BookDate = item.wDate,
                                     CurrCode = item.wCurrCode,
                                     Cost = item.wRoomCost,
                                     Price = item.wRoomPrice,
                                     BreakfastPrice = item.wBreakfastPrice,
                                     ExtraBedPrice = item.wExtraBedPrice
                                 })
                                );
                            } else {
                                _roomResponse.TotalAmount = 0;
                                _roomResponse.CheckInLst = new ObservableCollection<CheckInModel>();
                            }
                        }
                    );
                }
            }
        }
        #endregion

        private async Task<bool> SaveDeptResponseRoom(RoomResponseModel _roomResponse) {
            var _isValid = false;

            var pActionType = _roomResponse.RowId > 0 ? 'U' : 'I';
            var _rp = await Task.Run(() => this.SaveDeptResponseRoom(_roomResponse, pActionType));
            if (_rp?.msg == "OK") {
                var RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;
                if (RowId > 0) {
                    _isValid = true;

                    _roomResponse.RowId = RowId;
                    _roomResponse.IsEdit = false;

                    this.LoadDeptResponseRoom();

                    // 刪除Edit Record History
                    this.__editRoomResponseHistory.Remove(item => item.RowId == _roomResponse.RowId);

                    Messenger.Default.Send("Saved_Command", typeof(RoomResponseViewModel));
                    Messenger.Default.Send(_roomResponse.DeptRequestRoomRid, typeof(RoomResponseViewModel));
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }

            return _isValid;
        }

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
                wBigBedQty = roomResponse.BigBedRoomQty,
                wTwinBedQty = roomResponse.DoubleBedRoomQty,
                wSuiteRoom1Qty = roomResponse.SuiteRoom1Qty,
                wSuiteRoom2Qty = roomResponse.SuiteRoom2Qty,
                wSuiteRoom3Qty = roomResponse.SuiteRoom3Qty,
                wDayOfStay = roomResponse.DateOffset,
                wStartDate = roomResponse.CheckInDate.GetValueOrDefault(),
                wEndDate = roomResponse.CheckOutDate.GetValueOrDefault(),
                wRemark = roomResponse.Remark,
                wTotalAmount = roomResponse.TotalAmount,
                wIsApproved = roomResponse.IsApproved,
                wDeptStatus = roomResponse.DeptStatus,
                wRepStatus = roomResponse.ResponseStatus ?? "P",
                wStatus = actionType == 'I' ? "A" : roomResponse.Status,
                wCrtBy = actionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : roomResponse.CrtByRid,
                wCrtDt = actionType == 'I' ? DateTime.Now : roomResponse.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now,
                wGUID = roomResponse.GUID,
                wBookingRid = roomResponse.HotelBookingRid,
                wCancelReason = roomResponse.CancelReason,
                wIsExtRoom = roomResponse.IsExtRoom ? 'Y' : 'N'
            };
        }
    }
}
