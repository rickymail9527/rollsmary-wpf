using Microstar.Navigator.MvvmSharp;
using System;

namespace CRM.Booking.Model {
    public class RoomResponseModel : MvvmObserver {
        public int RowId { get; set; }

        public int RoomRequestRid { get; }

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

        private int __hotelRid;
        public int HotelRid {
            get { return __hotelRid; }
            set { this.SetValue(ref __hotelRid, value); }
        }

        private int __roomTypeRid;
        public int RoomTypeRid {
            get { return __roomTypeRid; }
            set { this.SetValue(ref __roomTypeRid, value); }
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

        public int TotalRoomAmt => this.BigBedRoomAmt + this.DoubleBedRoomAmt + this.SuiteRoomAmt;

        public int DateOffset => (int)this.CheckOutDate.Date.Subtract(this.CheckInDate.Date).TotalDays;

        // 入住日期
        private DateTime __checkInDate = DateTime.Now.Date;
        public DateTime CheckInDate {
            get { return __checkInDate.Date; }
            set {
                if (this.SetValue(ref __checkInDate, value.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));
                }
            }
        }

        // 退房日期
        private DateTime __checkOutDate = DateTime.Now.Date.AddDays(1);
        public DateTime CheckOutDate {
            get { return __checkOutDate.Date; }
            set {
                if (this.SetValue(ref __checkOutDate, value.Date)) {
                    this.NotifyPropertyChanged(nameof(DateOffset));
                }
            }
        }

        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        private string __responseStatus;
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

        public RoomResponseModel(int roomRequestRid) {
            this.RoomRequestRid = roomRequestRid;
        }
    }
}
