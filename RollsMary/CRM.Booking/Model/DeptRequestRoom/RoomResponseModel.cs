using CRM.Booking.Provider;
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel.DataAnnotations;
using System.Linq;

namespace CRM.Booking.Model {
    public class RoomResponseModel : MvvmObserver {
        public RoomResponseModel(long pDeptRequestRoomRid) {
            this.DeptRequestRoomRid = pDeptRequestRoomRid;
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

        private bool __isBusy;
        [JsonIgnore]
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        public long RowId { get; set; }

        // 部門酒店訂房（eDeptReqRoom.RowID）
        public long DeptRequestRoomRid { get; }

        // 酒店
        private DeptRequestRoomOptionProvider __hotelProvider;
        [JsonIgnore]
        public DeptRequestRoomOptionProvider HotelProvider {
            get { return __hotelProvider ?? (__hotelProvider = new DeptRequestRoomOptionProvider(Helper.OptionLst.HotelLst.Get(null, false))); }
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
                    this.SetValue(ref __selectedHotel, value);
                    this.HotelRid = value?.KeyID;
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

                    this.SelectedHotel = this.HotelProvider?.ItemsSource?.FirstOrDefault(item => item.KeyID == value);
                    this.HotelRoomProvider = new DeptRequestRoomOptionProvider(Helper.OptionLst.HotelRoomLst.Get(value ?? 0));
                    this.SelectedHotelRoom = null;
                    this.__oldSelectedHotelRoom = null;
                }
            }
        }

        // 酒店房間
        private DeptRequestRoomOptionProvider __hotelRoomProvider;
        [JsonIgnore]
        public DeptRequestRoomOptionProvider HotelRoomProvider {
            get { return __hotelRoomProvider; }
            private set { this.SetValue(ref __hotelRoomProvider, value); }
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
                    this.SelectedHotelRoom = this.HotelRoomProvider?.ItemsSource?.FirstOrDefault(item => item.KeyID == value);
                }
            }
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
        public int DateOffset => this.CheckInDate == null || this.CheckOutDate == null ? 0 : (int)this.CheckOutDate?.Subtract(this.CheckInDate.GetValueOrDefault()).TotalDays;

        // 入住日期
        private DateTime? __checkInDate = DateTime.Now.Date;
        [Required(ErrorMessage = nameof(Lang.txtCheckInDateTitle))]
        public DateTime? CheckInDate {
            get { return __checkInDate?.Date; }
            set {
                if (this.SetValue(ref __checkInDate, value?.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));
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
                }
            }
        }

        // 備註
        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        private char __isApproved = 'N';
        // 批核狀態
        public char IsApproved {
            get { return __isApproved == 'Y' ? 'Y' : 'N'; }
            set { this.SetValue(ref __isApproved, value == 'Y' ? 'Y' : 'N'); }
        }

        // 金額
        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set { this.SetValue(ref __totalAmount, value); }
        }

        // 完成狀態
        private string __responseStatus = "P";
        public string ResponseStatus {
            get { return __responseStatus; }
            set {
                if (this.SetValue(ref __responseStatus, value)) {
                    switch (value) {
                        default:
                            IsEditabled = true;
                            break;
                    }
                }
            }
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

        #region AutoCompleteTextBox Events（當輸入的數據在集合中找不到時，自動怕得上一次輸入的數據）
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
        #endregion
    }
}
