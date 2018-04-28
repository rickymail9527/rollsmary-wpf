using CRM.Booking.Provider;
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Reflection;

namespace CRM.Booking.Model {
    public sealed class RoomRequestModel<T> : MvvmObserver where T : class, new() {
        public RoomRequestModel(string dept, long eventRid) {
            this.RequestDeptCd = dept;
            this.EventRid = eventRid;

            this.DeptFollowedCd = LoginInfo.wDept == "ROOM" ? "ROOM" : "DEVELOP";
            this.StaffFollowedRid = LoginInfo.wUserRid;
        }

        private bool __isBusy;
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        // 正在撥號呼叫
        private bool __isCalling;
        public bool IsCalling {
            get { return __isCalling; }
            set { this.SetValue(ref __isCalling, value); }
        }

        private bool __isExpanded;
        public bool IsExpanded {
            get { return __isExpanded; }
            set { this.SetValue(ref __isExpanded, value); }
        }

        private long __rowId;
        public long RowId {
            get { return __rowId; }
            set {
                if (__rowId != value) {
                    this.SetValue(ref __rowId, value);

                    // 反射方式給Room Response設置Room Request RowId
                    this.UpdateRoomResponse("DeptRequestRoomRid", value);
                }
            }
        }

        public long EventRid { get; set; }

        private bool __isEditabled = true;
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        private string __requestDeptCd;
        public string RequestDeptCd {
            get { return string.IsNullOrWhiteSpace(__requestDeptCd) ? "MD" : __requestDeptCd; }
            set { this.SetValue(ref __requestDeptCd, value); }
        }

        private string __agentCodeIn;
        [Required(AllowEmptyStrings = false, ErrorMessage = "txtAgentCodeInTitle")]
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set {
                if (__agentCodeIn != value) {
                    this.SetValue(ref __agentCodeIn, value);

                    // 反射方式給Room Response設置AgentCodeIn
                    this.UpdateRoomResponse("AgentCodeIn", value);
                }
            }
        }

        private string __agentCode_Display;
        public string AgentCode_Display {
            get { return __agentCode_Display; }
            set { this.SetValue(ref __agentCode_Display, value); }
        }

        private string __agentCName;
        public string AgentCName {
            get { return __agentCName; }
            set { this.SetValue(ref __agentCName, value); }
        }

        private string __agentIdentity;
        public string AgentIdentity {
            get { return __agentIdentity; }
            set { this.SetValue(ref __agentIdentity, value); }
        }

        private string __requestNo;
        public string RequestNo {
            get { return __requestNo; }
            set {
                if (__requestNo != value) {
                    this.SetValue(ref __requestNo, value);

                    this.UpdateRoomResponse("RequestNo", value);
                }
            }
        }

        private DeptRequestRoomOptionProvider __hotelProvider;
        public DeptRequestRoomOptionProvider HotelProvider {
            get { return __hotelProvider ?? (__hotelProvider = new DeptRequestRoomOptionProvider(Helper.OptionLst.HotelLst.Get(includeAllHotel: false))); }
        }

        private Option __oldSelectedHotel;
        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (__selectedHotel != value) {
                    __oldSelectedHotel = value != null ? value : __oldSelectedHotel;
                    __selectedHotel = value;
                    this.HotelRid = value?.KeyID;
                    this.HotelName = value?.Title;

                    this.NotifyPropertyChanged(nameof(SelectedHotel));
                }
            }
        }

        private long? __hotelRid;
        [Required(ErrorMessage = "txtHotelNameTitle")]
        [Range(1, long.MaxValue, ErrorMessage = "txtHotelNameTitle")]
        public long? HotelRid {
            get { return __hotelRid; }
            set {
                if (__hotelRid != value) {
                    this.SetValue(ref __hotelRid, value);

                    this.SelectedHotel = this.HotelProvider?.ItemsSource?.FirstOrDefault(item => item.KeyID == value);
                    this.HotelRoomProvider = new DeptRequestRoomOptionProvider(Helper.OptionLst.HotelRoomLst.Get(value ?? 0));
                    this.SelectedHotelRoom = null;
                    this.__oldSelectedHotelRoom = null;

                    // 反射方式給Room Response設置Hotel RowId
                    this.UpdateRoomResponse("HotelRid", value);
                }
            }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            private set { this.SetValue(ref __hotelName, value); }
        }

        private DeptRequestRoomOptionProvider __hotelRoomProvider;
        public DeptRequestRoomOptionProvider HotelRoomProvider {
            get { return __hotelRoomProvider; }
            private set { this.SetValue(ref __hotelRoomProvider, value); }
        }

        private Option __oldSelectedHotelRoom;
        private Option __selectedHotelRoom;
        public Option SelectedHotelRoom {
            get { return __selectedHotelRoom; }
            set {
                if (__selectedHotelRoom != value) {
                    __oldSelectedHotelRoom = value != null ? value : __oldSelectedHotelRoom;
                    __selectedHotelRoom = value;
                    this.RoomTypeRid = value?.KeyID;
                    this.HotelRoomName = value?.Title;

                    this.NotifyPropertyChanged(nameof(SelectedHotelRoom));
                }
            }
        }

        private long? __roomTypeRid;
        public long? RoomTypeRid {
            get { return __roomTypeRid; }
            set {
                if (__roomTypeRid != value) {
                    this.SetValue(ref __roomTypeRid, value);
                    this.SelectedHotelRoom = this.HotelRoomProvider?.ItemsSource?.FirstOrDefault(item => item.KeyID == value);

                    // 反射方式給Room Response設置Room Type RowId
                    this.UpdateRoomResponse("RoomTypeRid", value);
                }
            }
        }

        private string __hotelRoomName;
        public string HotelRoomName {
            get { return __hotelRoomName; }
            private set { this.SetValue(ref __hotelRoomName, value); }
        }

        private int __bigBedRoomAmt;
        public int BigBedRoomAmt {
            get { return __bigBedRoomAmt; }
            set {
                if (this.SetValue(ref __bigBedRoomAmt, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomAmt));
            }
        }

        private int __doubleBedRoomAmt;
        public int DoubleBedRoomAmt {
            get { return __doubleBedRoomAmt; }
            set {
                if (this.SetValue(ref __doubleBedRoomAmt, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomAmt));
            }
        }

        private int __suiteRoomAmt;
        public int SuiteRoomAmt {
            get { return __suiteRoomAmt; }
            set {
                if (this.SetValue(ref __suiteRoomAmt, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomAmt));
            }
        }

        [Range(1, int.MaxValue, ErrorMessage = "txtTotalRoomAmtTitle")]
        public int TotalRoomAmt => this.BigBedRoomAmt + this.DoubleBedRoomAmt + this.SuiteRoomAmt;

        public int DateOffset => this.CheckInDate == null || this.CheckOutDate == null ? 0 : (int)this.CheckOutDate?.Subtract(this.CheckInDate.GetValueOrDefault()).TotalDays;

        // 入住日期
        private DateTime? __checkInDate = DateTime.Now.Date;
        [Required(ErrorMessage = "txtCheckInDateTitle")]
        public DateTime? CheckInDate {
            get { return __checkInDate?.Date; }
            set {
                if (__checkInDate != value) {
                    this.SetValue(ref __checkInDate, value?.Date);
                    this.NotifyPropertyChanged(nameof(DateOffset));

                    this.UpdateRoomResponse("CheckInDate", value);
                }
            }
        }

        // 退房日期
        private DateTime? __checkOutDate;
        [Required(ErrorMessage = "txtCheckOutDateTitle")]
        public DateTime? CheckOutDate {
            get { return __checkOutDate?.Date; }
            set {
                if (__checkOutDate != value) {
                    this.SetValue(ref __checkOutDate, value?.Date);
                    this.NotifyPropertyChanged(nameof(DateOffset));

                    this.UpdateRoomResponse("CheckOutDate", value);
                }
            }
        }

        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        private string __deptFollowedCd;
        public string DeptFollowedCd {
            get { return __deptFollowedCd; }
            set {
                if (__deptFollowedCd != value) {
                    this.SetValue(ref __deptFollowedCd, value);

                    this.StaffFollowedProvider = new DeptRequestRoomOptionProvider(CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(value, "ACTIVE", LoginInfo.wUsrSysLang)?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = item.wCName }).OrderBy(item => item.Title));
                    this.StaffFollowed = null;
                    this.__oldStaffFollowed = null;
                }
            }
        }

        private DeptRequestRoomOptionProvider __staffFollowedProvider;
        public DeptRequestRoomOptionProvider StaffFollowedProvider {
            get { return __staffFollowedProvider; }
            private set { this.SetValue(ref __staffFollowedProvider, value); }
        }

        private Option __oldStaffFollowed;
        private Option __staffFollowed;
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

        private long? __staffFollowedRid;
        [Required(ErrorMessage = "txtFollowByTitle")]
        [Range(1, long.MaxValue, ErrorMessage = "txtFollowByTitle")]
        public long? StaffFollowedRid {
            get { return __staffFollowedRid; }
            set {
                if (__staffFollowedRid != value) {
                    this.SetValue(ref __staffFollowedRid, value);
                    if (value > 0) {
                        this.StaffFollowed = this.StaffFollowedProvider?.ItemsSource?.FirstOrDefault(item => item.KeyID == value);
                        if (this.StaffFollowed == null)
                            __staffFollowedRid = null;
                    }
                }
            }
        }

        private string __followedStaffName;
        public string FollowedStaffName {
            get { return __followedStaffName; }
            private set { this.SetValue(ref __followedStaffName, value); }
        }

        private string __followedStaffTel;
        public string FollowedStaffTel {
            get { return __followedStaffTel; }
            set { this.SetValue(ref __followedStaffTel, string.IsNullOrWhiteSpace(value) ? null : value); }
        }

        private string __followedStaffTelExt;
        public string FollowedStaffTelExt {
            get { return __followedStaffTelExt; }
            set { this.SetValue(ref __followedStaffTelExt, string.IsNullOrWhiteSpace(value) ? null : value); }
        }

        private string __followedStaffTelCountryCd;
        public string FollowedStaffTelCountryCd {
            get { return __followedStaffTelCountryCd; }
            set { this.SetValue(ref __followedStaffTelCountryCd, string.IsNullOrWhiteSpace(value) ? null : value); }
        }

        private string __requestStatus;
        public string RequestStatus {
            get { return __requestStatus; }
            set { this.SetValue(ref __requestStatus, value); }
        }

        private int __unreadMessageCount = 0;
        public int UnreadMessageCount {
            get { return __unreadMessageCount; }
            set { this.SetValue(ref __unreadMessageCount, value); }
        }

        public long CrtByRid { get; set; }
        private string __crtByName;
        public string CrtByName {
            get { return __crtByName; }
            set { this.SetValue(ref __crtByName, value); }
        }

        private DateTime __crtDt = DateTime.Now;
        public DateTime CrtDt {
            get { return __crtDt; }
            set { this.SetValue(ref __crtDt, value); }
        }

        public long UpdByRid { get; set; }
        private string __updByName;
        public string UpdByName {
            get { return __updByName; }
            set { this.SetValue(ref __updByName, value); }
        }

        private DateTime __updDt = DateTime.Now;
        public DateTime UpdDt {
            get { return __updDt; }
            set { this.SetValue(ref __updDt, value); }
        }

        public string Status { get; set; } = "A";

        private int __requestRoomAmt;
        public int RequestRoomAmt {
            get { return __requestRoomAmt; }
            set { this.SetValue(ref __requestRoomAmt, value); }
        }

        private int __complateRoomAmt;
        public int CompletedRoomAmt {
            get { return __complateRoomAmt; }
            set { this.SetValue(ref __complateRoomAmt, value); }
        }

        private int __approvedRoomAmt;
        public int ApprovedRoomAmt {
            get { return __approvedRoomAmt; }
            set { this.SetValue(ref __approvedRoomAmt, value); }
        }

        // 酒店房間詳細資料
        private T __roomResponse;
        [JsonIgnore]
        public T RoomResponse {
            get { return __roomResponse ?? (__roomResponse = new T()); }
        }

        private void UpdateRoomResponse<TValue>(string propertyName, TValue value) {
            // 反射方式給Room Response設置Hotel RowId
            var property = this.RoomResponse.GetType().GetProperty(propertyName, BindingFlags.Instance | BindingFlags.Public | BindingFlags.SetProperty);
            if (property?.CanWrite == true) {
                property.SetValue(this.RoomResponse, value);
            }
        }

        #region Events
        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = hotel == null ? this.__oldSelectedHotel : hotel;
            }
        }

        public void SelectedHotelRoomChanged(string text) {
            if (this.SelectedHotelRoom == null) {
                var hotelRoom = string.IsNullOrWhiteSpace(text) ? null : this.HotelRoomProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotelRoom = hotelRoom == null ? this.__oldSelectedHotelRoom : hotelRoom;
            }
        }

        public void SelectedStaffFollowedChanged(string text) {
            if (this.StaffFollowed == null) {
                var staffFollowed = string.IsNullOrWhiteSpace(text) ? null : this.StaffFollowedProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.StaffFollowed = staffFollowed == null ? this.__oldStaffFollowed : staffFollowed;
            }
        }
        #endregion
    }
}
