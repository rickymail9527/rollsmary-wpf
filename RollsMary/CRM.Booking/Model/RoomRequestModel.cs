using Microstar.Navigator.MvvmSharp;
using System;
using System.Reflection;

namespace CRM.Booking.Model {
    public sealed class RoomRequestModel<T> : MvvmObserver where T : class, new() {
        private bool __isExpanded;
        public bool IsExpanded {
            get { return __isExpanded; }
            set { this.SetValue(ref __isExpanded, value); }
        }

        private int __rowId;
        public int RowId {
            get { return __rowId; }
            set {
                if (__rowId != value) {
                    __rowId = value;

                    // 反射方式給Room Response設置Room Request RowId
                    var roomRequestRid = this.RoomResponse.GetType().GetProperty("RoomRequestRid", BindingFlags.Instance | BindingFlags.Public | BindingFlags.SetProperty);
                    if (roomRequestRid?.CanWrite == true) {
                        roomRequestRid.SetValue(this.RoomResponse, value);
                    }
                }
            }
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

        private string __deptCd;
        public string DeptCd {
            get { return string.IsNullOrWhiteSpace(__deptCd) ? "MD" : __deptCd; }
            set { this.SetValue(ref __deptCd, value); }
        }

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            private set { this.SetValue(ref __agentCodeIn, value); }
        }

        private string __agentCode_Display;
        public string AgentCode_Display {
            get { return __agentCode_Display; }
            set { this.SetValue(ref __agentCode_Display, value); }
        }

        private string __agentCode_CName;
        public string AgentCode_CName {
            get { return __agentCode_CName; }
            set { this.SetValue(ref __agentCode_CName, value); }
        }

        private string __requestNo;
        public string RequestNo {
            get { return __requestNo; }
            set { this.SetValue(ref __requestNo, value); }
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

        // 酒店房間詳細資料
        private T __roomResponse;
        public T RoomResponse {
            get { return __roomResponse ?? (__roomResponse = new T()); }
        }
    }
}
