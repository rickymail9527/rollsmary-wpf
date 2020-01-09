using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;

namespace CRM.Booking.Model {
    public class RoomResponseModel : MvvmObserver {
        public RoomResponseModel(long pDeptRequestRoomRid, string deptStatus, string responseStatus) {
            this.DeptRequestRoomRid = pDeptRequestRoomRid;
            this.OldDeptStatus = deptStatus;
            this.OldResponseStatus = responseStatus;
        }

        static RoomResponseModel() {
            // 酒店
            __hotelLst = new ReadOnlyObservableCollection<Option>(Helper.OptionLst.HotelLst.Get(null, false));
        }

        // Save Session，每次Update都要把上一次Get到的GUID回傳到DB
        public Guid GUID { get; set; }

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

        private bool __isBusy;
        [JsonIgnore]
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        public long RowId { get; set; }

        // 部門酒店訂房（eDeptReqRoom.RowID）
        public long DeptRequestRoomRid { get; }

        [JsonIgnore]
        public string OldDeptStatus { get; }

        [JsonIgnore]
        public string OldResponseStatus { get; }

        [JsonIgnore]
        public string RegionCd { get; set; }

        // 酒店（酒店所有Record都是一樣的，只需要Get一次就可以了）
        private static ReadOnlyObservableCollection<Option> __hotelLst;
        [JsonIgnore]
        public ReadOnlyObservableCollection<Option> HotelLst => __hotelLst;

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
                    this.SetValue(ref __selectedHotel, value);
                    this.HotelRid = value?.KeyID;
                }
            }
        }

        // 續房
        private bool __isExtRoom;
        public bool IsExtRoom {
            get { return __isExtRoom; }
            set { this.SetValue(ref __isExtRoom, value); }
        }

        // 特別事件類型（優先/節日/一般）
        private string __eventType;
        [JsonIgnore]
        public string EventType {
            get { return __eventType; }
            set { this.SetValue(ref __eventType, value); }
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
                    this.HotelRoomLst = new ReadOnlyObservableCollection<Option>(Helper.OptionLst.HotelRoomLst.Get(value ?? 0));
                    this.SelectedHotelRoom = null;
                    this.__oldSelectedHotelRoom = null;
                }
            }
        }

        // 酒店房間
        private ReadOnlyObservableCollection<Option> __hotelRoomLst;
        [JsonIgnore]
        public ReadOnlyObservableCollection<Option> HotelRoomLst {
            get { return __hotelRoomLst; }
            private set { this.SetValue(ref __hotelRoomLst, value); }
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
                    this.SetValue(ref __selectedHotelRoom, value);
                    this.RoomTypeRid = value?.KeyID;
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
                }
            }
        }

        // 房間總數（值不能小於等於0）
        [JsonIgnore]
        [Range(1, int.MaxValue, ErrorMessage = nameof(Lang.txtTotalRoomTitle))]
        public int TotalRoomQty => this.BigBedRoomQty + this.DoubleBedRoomQty + this.SuiteRoom1Qty + this.SuiteRoom2Qty + this.SuiteRoom3Qty;

        // 大床房數量
        private int __bigBedRoomQty;
        public int BigBedRoomQty {
            get { return __bigBedRoomQty; }
            set {
                if (this.SetValue(ref __bigBedRoomQty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 雙床房數量
        private int __doubleBedRoomQty;
        public int DoubleBedRoomQty {
            get { return __doubleBedRoomQty; }
            set {
                if (this.SetValue(ref __doubleBedRoomQty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 套房1數量
        private int __suiteRoom1Qty;
        public int SuiteRoom1Qty {
            get { return __suiteRoom1Qty; }
            set {
                if (this.SetValue(ref __suiteRoom1Qty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 套房2數量
        private int __suiteRoom2Qty;
        public int SuiteRoom2Qty {
            get { return __suiteRoom2Qty; }
            set {
                if (this.SetValue(ref __suiteRoom2Qty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 套房3數量
        private int __suiteRoom3Qty;
        public int SuiteRoom3Qty {
            get { return __suiteRoom3Qty; }
            set {
                if (this.SetValue(ref __suiteRoom3Qty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 入住天數
        [JsonIgnore]
        public int DateOffset => this.CheckInDate == null || this.CheckOutDate == null ? 0 : (int)this.CheckOutDate?.Subtract(this.CheckInDate.GetValueOrDefault()).TotalDays;

        // 入住日期
        private DateTime? __checkInDate = DateTime.Now.Date;
        [Required(ErrorMessage = nameof(Lang.txtCheckInDateTitle))]
        public DateTime? CheckInDate {
            get { return __checkInDate?.Date; }
            set {
                if (this.SetValue(ref __checkInDate, value?.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));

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
        private DateTime? __checkOutDate;
        [Required(ErrorMessage = nameof(Lang.txtCheckOutDateTitle))]
        public DateTime? CheckOutDate {
            get { return __checkOutDate?.Date; }
            set {
                if (this.SetValue(ref __checkOutDate, value?.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));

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

        // 金額
        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set { this.SetValue(ref __totalAmount, value); }
        }

        // 批核狀態
        private char __isApproved = 'N';
        public char IsApproved {
            get { return __isApproved == 'Y' ? 'Y' : 'N'; }
            set { this.SetValue(ref __isApproved, value == 'Y' ? 'Y' : 'N'); }
        }

        // 部門狀態（不能用Static，因為每條Record的IsEnable都不一樣）
        private ObservableCollection<Option> __deptStatusLst;
        [JsonIgnore]
        public ObservableCollection<Option> DeptStatusLst {
            get { return __deptStatusLst ?? (__deptStatusLst = Helper.OptionLst.DeptStatusLst.Get()); }
        }

        // 需求狀態（不能用Static，因為每條Record的IsEnable都不一樣）
        private ObservableCollection<Option> __respStatusLst;
        [JsonIgnore]
        public ObservableCollection<Option> RespStatusLst {
            get { return __respStatusLst ?? (__respStatusLst = Helper.OptionLst.RequestRoomStatusLst.Get()); }
        }

        // 部門狀態
        private string __deptStatus;
        public string DeptStatus {
            get { return __deptStatus; }
            set {
                if (__deptStatus != value) {
                    // 部門狀態：客人自訂、CS直批、需求確認，批核狀態Auto“已批核”
                    this.IsApproved = value == "CB" || value == "RC" || value == "CS_RA" || value == "CS_AH" ? 'Y' : 'N';

                    switch (value) {
                        case "RA":
                        case "CB":
                        case "CS_RA":
                        case "CS_RU":
                        case "CS_RC":
                        case "CS_AH":
                            this.ResponseStatus = this.OldResponseStatus;
                            break;
                        case "CS_MM": // 部門狀態 --> “輸入錯誤”，需要狀態 --> “取消”
                        case "CS_UQ": // 部門狀態 --> “不達標”，需求狀態 --> “取消”
                        case "CL":    // 部門狀態 --> “行程取消”，需求狀態 --> “取消”
                        case "CL2":   // 部門狀態 --> “行程取消(2)”，需求狀態 --> “取消”(OP#28681，Old: 留待房務部取消確認, New: 自動轉為取消)
                        case "CL3":   // 部門狀態 --> “行程取消(3)”，需求狀態 --> “取消”
                            this.ResponseStatus = "CL";
                            break;
                        case "CS_RJ": // 部門狀態 --> “CS拒絕”，需求狀態 --> “已拒絕”
                            this.ResponseStatus = "RJ";
                            break;
                        default:
                            this.ResponseStatus = this.OldResponseStatus;
                            break;
                    }

                    // 此句要放到最後，否則會因為修改了ResponseStatus導致狀態不對
                    this.SetValue(ref __deptStatus, value);
                }
            }
        }

        // 完成狀態
        private string __responseStatus = "NEW";
        public string ResponseStatus {
            get { return __responseStatus; }
            set {
                if (this.SetValue(ref __responseStatus, value)) {
                    //switch (value) {
                    //    case "CL":
                    //        this.DeptStatus = new[] { "CL", "CL2", "CL3" }.Contains(this.OldDeptStatus) ? this.OldDeptStatus : "CL3"; // 需求狀態 --> “客人取消”，部門狀態 -->“客人取消（3）”
                    //        break;
                    //    case "RJ":
                    //        break;
                    //    default:
                    //        this.DeptStatus = this.OldDeptStatus;
                    //        IsEditabled = true;
                    //        break;
                    //}
                }
            }
        }

        // 酒店預訂編號
        private string __hotelRefNo;
        [JsonIgnore]
        public string HotelRefNo {
            get { return __hotelRefNo.IsNull(string.Empty); }
            set { this.SetValue(ref __hotelRefNo, value); }
        }

        // eBooking.RowID
        private long __hotelBookingRid;
        [JsonIgnore]
        public long HotelBookingRid {
            get { return __hotelBookingRid; }
            set { this.SetValue(ref __hotelBookingRid, value); }
        }

        // 取消原因
        private string __cancelReason;
        public string CancelReason {
            get { return __cancelReason; }
            set { this.SetValue(ref __cancelReason, value); }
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

        // 狀態
        public string Status { get; set; } = "A";

        // 顯示CS更正Message View
        private bool __showDeptRoomMsg;
        [JsonIgnore]
        public bool ShowDeptRoomMsg {
            get { return __showDeptRoomMsg; }
            set { this.SetValue(ref __showDeptRoomMsg, value); }
        }

        // 顯示SunTrip Mapping酒店訂單View
        private bool __showSunTripBookingHotelView;
        [JsonIgnore]
        public bool ShowSunTripBookingHotelView {
            get { return __showSunTripBookingHotelView; }
            set { this.SetValue(ref __showSunTripBookingHotelView, value); }
        }

        // 入住记录
        private ObservableCollection<CheckInModel> __checkInLst;
        [JsonIgnore]
        public ObservableCollection<CheckInModel> CheckInLst {
            get { return __checkInLst ?? (__checkInLst = new ObservableCollection<CheckInModel>()); }
            set { this.SetValue(ref __checkInLst, value); }
        }

        #region AutoCompleteTextBox Events（當輸入的數據在集合中找不到時，自動怕得上一次輸入的數據）
        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelLst?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = hotel == null ? this.__oldSelectedHotel : hotel;
            }
        }

        public void SelectedHotelRoomChanged(string text) {
            if (this.SelectedHotelRoom == null) {
                var hotelRoom = string.IsNullOrWhiteSpace(text) ? null : this.HotelRoomLst?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotelRoom = hotelRoom == null ? this.__oldSelectedHotelRoom : hotelRoom;
            }
        }
        #endregion
    }

    public class CheckInModel : MvvmObserver {
        private DateTime __bookDate;
        public DateTime BookDate {
            get { return __bookDate; }
            set { this.SetValue(ref __bookDate, value); }
        }

        private string __currCode;
        public string CurrCode {
            get { return __currCode; }
            set { this.SetValue(ref __currCode, value); }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set { this.SetValue(ref __cost, value); }
        }

        private decimal __price;
        public decimal Price {
            get { return __price; }
            set {
                this.SetValue(ref __price, value);
                this.NotifyPropertyChanged(nameof(TotalAmount));
            }
        }

        private decimal __breakfastPrice;
        public decimal BreakfastPrice {
            get { return __breakfastPrice; }
            set {
                this.SetValue(ref __breakfastPrice, value);
                this.NotifyPropertyChanged(nameof(TotalAmount));
            }
        }

        private decimal __extraBedPrice;
        public decimal ExtraBedPrice {
            get { return __extraBedPrice; }
            set { this.SetValue(ref __extraBedPrice, value); }
        }

        public decimal TotalAmount => this.Price + this.BreakfastPrice;
    }
}
