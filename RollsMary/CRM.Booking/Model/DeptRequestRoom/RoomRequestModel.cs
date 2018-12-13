using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Reflection;
using System.Windows.Media;

namespace CRM.Booking.Model {
    public sealed class RoomRequestModel<T> : MvvmObserver where T : class, new() {
        public RoomRequestModel(string reqDept, long eventRid) {
            this.RequestDeptCd = reqDept;
            this.EventRid = eventRid;

            this.DeptFollowedCd = new[] { "DEVELOP", "ROOM", "HOUSEKEEPER" }.Contains(LoginInfo.wDept) ? LoginInfo.wDept : "DEVELOP";
            this.StaffFollowedRid = LoginInfo.wUserRid;
        }

        private bool __isEditabled = true;
        [JsonIgnore]
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        [JsonIgnore]
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        private bool __isLoaded;
        [JsonIgnore]
        public bool IsLoaded {
            get { return __isLoaded; }
            set { this.SetValue(ref __isLoaded, value); }
        }

        private bool __isBusy;
        [JsonIgnore]
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        private bool __isExpanded;
        [JsonIgnore]
        public bool IsExpanded {
            get { return __isExpanded; }
            set {
                this.SetValue(ref __isExpanded, value);

                // 反射方式給Room Response設置Room Request IsResponseVisible
                this.SetRoomResponse("IsResponseVisible", value);
            }
        }

        // 新建未處理記錄
        private bool __isNewRequest = true;
        public bool IsNewRequest {
            get { return __isNewRequest; }
            set { this.SetValue(ref __isNewRequest, value); }
        }

        // 是否申請取消
        private bool __isCancel;
        public bool IsCancel {
            get { return __isCancel; }
            set { this.SetValue(ref __isCancel, value); }
        }

        // 正在撥號呼叫
        private bool __isCalling;
        [JsonIgnore]
        public bool IsCalling {
            get { return __isCalling; }
            set { this.SetValue(ref __isCalling, value); }
        }

        private long __rowId;
        public long RowId {
            get { return __rowId; }
            set {
                if (__rowId != value) {
                    this.SetValue(ref __rowId, value);

                    // 反射方式給Room Response設置Room Request RowId
                    this.SetRoomResponse("DeptRequestRoomRid", value);
                }
            }
        }

        // 請求編號
        private string __requestNo;
        public string RequestNo {
            get { return __requestNo; }
            set {
                if (__requestNo != value) {
                    this.SetValue(ref __requestNo, value);

                    this.SetRoomResponse("RequestNo", value);
                }
            }
        }

        // 特別事件
        public long EventRid { get; }

        // 要求部門
        private string __requestDeptCd;
        public string RequestDeptCd {
            get { return string.IsNullOrWhiteSpace(__requestDeptCd) ? "MD" : __requestDeptCd; }
            private set { this.SetValue(ref __requestDeptCd, value); }
        }

        // 戶口編號
        private string __agentCodeIn;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtAgentCodeInTitle))]
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set {
                if (__agentCodeIn != value) {
                    this.SetValue(ref __agentCodeIn, value);

                    // 反射方式給Room Response設置AgentCodeIn
                    this.SetRoomResponse("AgentCodeIn", value);
                }
            }
        }

        // 戶口編碼
        private string __agentCode_Display;
        [JsonIgnore]
        public string AgentCode_Display {
            get { return __agentCode_Display; }
            set { this.SetValue(ref __agentCode_Display, value); }
        }

        // 戶口名稱
        private string __agentCName;
        [JsonIgnore]
        public string AgentCName {
            get { return __agentCName; }
            set { this.SetValue(ref __agentCName, value); }
        }

        // 戶口身份
        private string __agentIdentity;
        [JsonIgnore]
        public string AgentIdentity {
            get { return __agentIdentity; }
            set { this.SetValue(ref __agentIdentity, value); }
        }

        // 戶口星級
        private string __agentLevel;
        [JsonIgnore]
        public string AgentLevel {
            get { return __agentLevel; }
            set { this.SetValue(ref __agentLevel, value); }
        }

        // 戶口肖像（縮略）
        private ImageSource __agentPortrait;
        [JsonIgnore]
        public ImageSource AgentPortrait {
            get { return __agentPortrait; }
            set { this.SetValue(ref __agentPortrait, value); }
        }

        // 是否加載過肖像原圖，如果加載過不再加載
        [JsonIgnore]
        public bool IsOrgPortraitLoaded { get; set; }

        // 戶口肖像
        private ImageSource __agentOrgPortrait;
        [JsonIgnore]
        public ImageSource AgentOrgPortrait {
            get { return __agentOrgPortrait; }
            set { this.SetValue(ref __agentOrgPortrait, value); }
        }

        // 酒店
        private ObservableCollection<Option> __hotelLst;
        [JsonIgnore]
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = Helper.OptionLst.HotelLst.Get(null, false)); }
        }

        // 酒店
        // 酒店不允許為空，如果選擇了空值，用oldvalue替換回去
        private Option __oldSelectedHotel;
        private Option __selectedHotel;
        [JsonIgnore]
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (__selectedHotel != value) {
                    __oldSelectedHotel = value ?? __oldSelectedHotel;
                    __selectedHotel = value;
                    this.HotelRid = value?.KeyID;
                    this.HotelName = value?.Title;

                    this.NotifyPropertyChanged(nameof(SelectedHotel));
                }
            }
        }

        // 酒店
        private long? __hotelRid;
        [Required(ErrorMessage = nameof(Lang.txtHotelNameTitle))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtHotelNameTitle))]
        public long? HotelRid {
            get { return __hotelRid; }
            set {
                if (__hotelRid != value) {
                    this.SetValue(ref __hotelRid, value);

                    this.SelectedHotel = this.HotelLst?.FirstOrDefault(item => item.KeyID == value);
                    this.HotelRoomLst = Helper.OptionLst.HotelRoomLst.Get(value ?? 0);
                    this.SelectedHotelRoom = null;
                    this.__oldSelectedHotelRoom = null;

                    // 反射方式給Room Response設置Hotel RowId
                    this.SetRoomResponse("HotelRid", value);
                }
            }
        }

        // 酒店(排序)
        private string __hotelName;
        [JsonIgnore]
        public string HotelName {
            get { return __hotelName; }
            private set { this.SetValue(ref __hotelName, value); }
        }

        // 酒店房間
        private ObservableCollection<Option> __hotelRoomLst;
        [JsonIgnore]
        public ObservableCollection<Option> HotelRoomLst {
            get { return __hotelRoomLst; }
            set { this.SetValue(ref __hotelRoomLst, value); }
        }

        // 酒店房間
        private Option __oldSelectedHotelRoom;
        private Option __selectedHotelRoom;
        [JsonIgnore]
        public Option SelectedHotelRoom {
            get { return __selectedHotelRoom; }
            set {
                if (__selectedHotelRoom != value) {
                    __oldSelectedHotelRoom = value ?? __oldSelectedHotelRoom;
                    __selectedHotelRoom = value;
                    this.RoomTypeRid = value?.KeyID;
                    this.HotelRoomName = value?.Title;

                    this.NotifyPropertyChanged(nameof(SelectedHotelRoom));
                }
            }
        }

        // 酒店房間（非必填）
        private long? __roomTypeRid;
        public long? RoomTypeRid {
            get { return __roomTypeRid; }
            set {
                if (__roomTypeRid != value) {
                    this.SetValue(ref __roomTypeRid, value);
                    this.SelectedHotelRoom = this.HotelRoomLst?.FirstOrDefault(item => item.KeyID == value);

                    // 反射方式給Room Response設置Room Type RowId
                    this.SetRoomResponse("RoomTypeRid", value);
                }
            }
        }

        // 房間類型(排序)
        private string __hotelRoomName;
        [JsonIgnore]
        public string HotelRoomName {
            get { return __hotelRoomName; }
            private set { this.SetValue(ref __hotelRoomName, value); }
        }

        // 房間總數（值不能小於等於0）
        [JsonIgnore]
        [Range(1, int.MaxValue, ErrorMessage = nameof(Lang.txtTotalRoomAmtTitle))]
        public int TotalRoomAmt => this.BigBedRoomAmt + this.DoubleBedRoomAmt + this.SuiteRoomAmt;

        // 大床房數量
        private int __bigBedRoomAmt;
        public int BigBedRoomAmt {
            get { return __bigBedRoomAmt; }
            set {
                if (this.SetValue(ref __bigBedRoomAmt, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomAmt));
            }
        }

        // 雙床房數量
        private int __doubleBedRoomAmt;
        public int DoubleBedRoomAmt {
            get { return __doubleBedRoomAmt; }
            set {
                if (this.SetValue(ref __doubleBedRoomAmt, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomAmt));
            }
        }

        // 套房數量
        private int __suiteRoomAmt;
        public int SuiteRoomAmt {
            get { return __suiteRoomAmt; }
            set {
                if (this.SetValue(ref __suiteRoomAmt, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomAmt));
            }
        }

        // 入住天數
        [JsonIgnore]
        public int DateOffset => this.CheckInDate == null || this.CheckOutDate == null ? 0 : (int)this.CheckOutDate.Value.Subtract(this.CheckInDate.Value).TotalDays;

        // 入住日期
        private DateTime? __checkInDate = DateTime.Now.Date;
        [Required(ErrorMessage = nameof(Lang.txtCheckInDateTitle))]
        public DateTime? CheckInDate {
            get { return __checkInDate?.Date; }
            set {
                if (__checkInDate != value) {
                    this.SetValue(ref __checkInDate, value?.Date);
                    this.NotifyPropertyChanged(nameof(DateOffset));

                    this.SetRoomResponse(nameof(CheckInDate), value);

                    if (!value.HasValue) { // 如果入住日期為空，退房日期也為空
                        this.CheckOutDate = null;
                    } else if (!this.CheckOutDate.HasValue) { // 如果入住日期有值，退房日期為空，退房日期 = 入住日期 + 1
                        this.CheckOutDate = value.Value.AddDays(1);
                    } else if (value.Value.Date >= this.CheckOutDate.Value) { // 如果入住日期有值，退房日期有值，且入住日期 >= 退房日期，退房日期 = 入住日期 + 1
                        this.CheckOutDate = value.Value.AddDays(1);
                    }
                }
            }
        }

        // 退房日期
        private DateTime? __checkOutDate = DateTime.Now.Date.AddDays(1);
        [Required(ErrorMessage = nameof(Lang.txtCheckOutDateTitle))]
        public DateTime? CheckOutDate {
            get { return __checkOutDate?.Date; }
            set {
                if (__checkOutDate != value) {
                    this.SetValue(ref __checkOutDate, value?.Date);
                    this.NotifyPropertyChanged(nameof(DateOffset));

                    this.SetRoomResponse(nameof(CheckOutDate), value);

                    if (!value.HasValue) { // 如果退房日期沒有值，

                    } else if (!this.CheckInDate.HasValue) { // 如果退房日期有值，入住日期為空， 入住日期 = 退房日期 - 1
                        this.CheckInDate = value.Value.AddDays(-1);
                    } else if (value.Value.Date <= this.CheckInDate.Value) { // 如果退房日期有值， 入住日期有值，且退房日期 <= 入住日期， 入住日期 = 退房日期 - 1
                        this.CheckInDate = value.Value.AddDays(-1);
                    }
                }
            }
        }

        // 備註
        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        // 跟進部門
        private string __deptFollowedCd;
        public string DeptFollowedCd {
            get { return __deptFollowedCd; }
            set {
                if (__deptFollowedCd != value) {
                    this.SetValue(ref __deptFollowedCd, value);

                    var _staffLst = new ObservableCollection<Option>();
                    _staffLst.AddRange(CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(value, "ACTIVE", LoginInfo.wUsrSysLang)?.Where(item => !string.IsNullOrWhiteSpace(item.Ename)).Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = item.Ename }).OrderBy(item => item.Title));
                    this.StaffFollowedLst = _staffLst;
                    this.StaffFollowed = null;
                    this.__oldStaffFollowed = null;
                }
            }
        }

        // 跟進人
        private ObservableCollection<Option> __staffFollowedLst;
        [JsonIgnore]
        public ObservableCollection<Option> StaffFollowedLst {
            get { return __staffFollowedLst; }
            set { this.SetValue(ref __staffFollowedLst, value); }
        }

        // 跟進人
        private Option __oldStaffFollowed;
        private Option __staffFollowed;
        [JsonIgnore]
        public Option StaffFollowed {
            get { return __staffFollowed; }
            set {
                if (__staffFollowed != value) {
                    __oldStaffFollowed = value != null ? value : __oldStaffFollowed;
                    this.SetValue(ref __staffFollowed, value);
                    this.StaffFollowedRid = value?.KeyID;
                    this.FollowedStaffName = value?.Title;
                }
            }
        }

        // 跟進人
        private long? __staffFollowedRid;
        [Required(ErrorMessage = nameof(Lang.txtFollowByTitle))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtFollowByTitle))]
        public long? StaffFollowedRid {
            get { return __staffFollowedRid; }
            set {
                if (__staffFollowedRid != value) {
                    this.SetValue(ref __staffFollowedRid, value);
                    if (value > 0) {
                        this.StaffFollowed = this.StaffFollowedLst?.FirstOrDefault(item => item.KeyID == value);
                        if (this.StaffFollowed == null)
                            __staffFollowedRid = null;
                    }
                }
            }
        }

        // 跟進人(排序)
        private string __followedStaffName;
        [JsonIgnore]
        public string FollowedStaffName {
            get { return __followedStaffName; }
            private set { this.SetValue(ref __followedStaffName, value); }
        }

        // 跟進人電話
        private string __followedStaffTel;
        [JsonIgnore]
        public string FollowedStaffTel {
            get { return __followedStaffTel; }
            set { this.SetValue(ref __followedStaffTel, string.IsNullOrWhiteSpace(value) ? null : value); }
        }

        // 跟進人電話區號
        private string __followedStaffTelExt;
        [JsonIgnore]
        public string FollowedStaffTelExt {
            get { return __followedStaffTelExt; }
            set { this.SetValue(ref __followedStaffTelExt, string.IsNullOrWhiteSpace(value) ? null : value); }
        }

        // 跟進人電話國家
        private string __followedStaffTelCountryCd;
        [JsonIgnore]
        public string FollowedStaffTelCountryCd {
            get { return __followedStaffTelCountryCd; }
            set { this.SetValue(ref __followedStaffTelCountryCd, string.IsNullOrWhiteSpace(value) ? null : value); }
        }

        // 由Room Response計算得到
        private string __requestStatus;
        [JsonIgnore]
        public string RequestStatus {
            get { return __requestStatus; }
            set { this.SetValue(ref __requestStatus, value); }
        }

        // 由Room Response計算得到
        private int __requestRoomAmt;
        [JsonIgnore]
        public int RequestRoomAmt {
            get { return __requestRoomAmt; }
            set { this.SetValue(ref __requestRoomAmt, value); }
        }

        // 由Room Response計算得到
        private int __complateRoomAmt;
        [JsonIgnore]
        public int CompletedRoomAmt {
            get { return __complateRoomAmt; }
            set { this.SetValue(ref __complateRoomAmt, value); }
        }

        // 由Room Response計算得到
        private int __approvedRoomAmt;
        [JsonIgnore]
        public int ApprovedRoomAmt {
            get { return __approvedRoomAmt; }
            set { this.SetValue(ref __approvedRoomAmt, value); }
        }

        // 創建人
        [JsonIgnore]
        public long CrtByRid { get; set; }
        // 排序
        private string __crtByName;
        [JsonIgnore]
        public string CrtByName {
            get { return __crtByName; }
            set { this.SetValue(ref __crtByName, value); }
        }

        // 創建時間
        private DateTime __crtDt = DateTime.Now;
        [JsonIgnore]
        public DateTime CrtDt {
            get { return __crtDt; }
            set { this.SetValue(ref __crtDt, value); }
        }

        // 經手人（最後修改）
        [JsonIgnore]
        public long UpdByRid { get; set; }
        // 排序
        private string __updByName;
        [JsonIgnore]
        public string UpdByName {
            get { return __updByName; }
            set { this.SetValue(ref __updByName, value); }
        }

        // 修改時間
        private DateTime __updDt = DateTime.Now;
        [JsonIgnore]
        public DateTime UpdDt {
            get { return __updDt; }
            set { this.SetValue(ref __updDt, value); }
        }

        // 記錄狀態（A/T）
        public string Status { get; set; } = "A";

        // 酒店房間詳細資料
        private T __roomResponse;
        [JsonIgnore]
        public T RoomResponse {
            get { return __roomResponse ?? (__roomResponse = new T()); }
        }

        /// <summary>
        /// 反射方式更新RoomResponse屬性
        /// </summary>
        /// <typeparam name="TValue">屬性類型</typeparam>
        /// <param name="propertyName">屬性名稱</param>
        /// <param name="value">屬性值</param>
        private void SetRoomResponse<TValue>(string propertyName, TValue value) {
            var property = typeof(T).GetProperty(propertyName, BindingFlags.Instance | BindingFlags.Public | BindingFlags.SetProperty);
            if (property?.CanWrite == true && property.PropertyType == typeof(TValue)) {
                property.SetValue(this.RoomResponse, value);
            }
        }

        #region AutoCompleteTextBox Events（當輸入的數據在集合中找不到時，自動怕得上一次輸入的數據）
        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelLst?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = hotel ?? this.__oldSelectedHotel;
            }
        }

        public void SelectedHotelRoomChanged(string text) {
            if (this.SelectedHotelRoom == null) {
                var hotelRoom = string.IsNullOrWhiteSpace(text) ? null : this.HotelRoomLst?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotelRoom = hotelRoom ?? this.__oldSelectedHotelRoom;
            }
        }

        public void SelectedStaffFollowedChanged(string text) {
            if (this.StaffFollowed == null) {
                var staffFollowed = string.IsNullOrWhiteSpace(text) ? null : this.StaffFollowedLst?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.StaffFollowed = staffFollowed ?? this.__oldStaffFollowed;
            }
        }
        #endregion
    }
}
