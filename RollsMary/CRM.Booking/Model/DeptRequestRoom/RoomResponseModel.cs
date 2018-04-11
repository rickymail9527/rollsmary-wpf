using CRM.Booking.Provider;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Models;
using System;
using System.ComponentModel.DataAnnotations;
using System.Linq;

namespace CRM.Booking.Model {
    public class RoomResponseModel : MvvmObserver {
        public long RowId { get; set; }

        public long DeptRequestRoomRid { get; }

        private bool __isBusy;
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        private bool __isEditabled = true;
        public bool IsEditabled {
            get { return __isEditabled; }
            private set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        private DeptRequestRoomOptionProvider __hotelProvider;
        public DeptRequestRoomOptionProvider HotelProvider {
            get { return __hotelProvider ?? (__hotelProvider = new DeptRequestRoomOptionProvider(Helper.OptionLst.HotelLst.Get(null, false))); }
        }

        private Option __oldSelectedHotel;
        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (__selectedHotel != value) {
                    __oldSelectedHotel = value != null ? value : __oldSelectedHotel;
                    this.SetValue(ref __selectedHotel, value);
                    this.HotelRid = value?.KeyID;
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
                }
            }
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
                    this.SetValue(ref __selectedHotelRoom, value);
                    this.RoomTypeRid = value?.KeyID;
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
                }
            }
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
                if (this.SetValue(ref __checkInDate, value?.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));
                }
            }
        }

        // 退房日期
        private DateTime? __checkOutDate;
        [Required(ErrorMessage = "txtCheckOutDateTitle")]
        public DateTime? CheckOutDate {
            get { return __checkOutDate?.Date; }
            set {
                if (this.SetValue(ref __checkOutDate, value?.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));
                }
            }
        }

        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        private char __isApproved = 'N';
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


        public RoomResponseModel(long pDeptRequestRoomRid) {
            this.DeptRequestRoomRid = pDeptRequestRoomRid;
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
        #endregion
    }
}
