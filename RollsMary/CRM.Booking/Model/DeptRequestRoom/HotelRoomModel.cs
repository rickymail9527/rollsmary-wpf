using Microstar.Navigator.MvvmSharp;

namespace CRM.Booking.Model.DeptRequestRoom {
    public class HotelRoomModel : MvvmObserver {
        private long __hotelRID;
        public long HotelRID {
            get { return __hotelRID; }
            set { this.SetValue(ref __hotelRID, value); }
        }

        private long __rowID;
        public long RowID {
            get { return __rowID; }
            set { this.SetValue(ref __rowID, value); }
        }

        private string __name;
        public string Name {
            get { return __name; }
            set { this.SetValue(ref __name, value); }
        }

        private string __code;
        public string Code {
            get { return __code; }
            set { this.SetValue(ref __code, value); }
        }

        // 房額數量
        private int __allotmentQty;
        public int AllotmentQty {
            get { return __allotmentQty; }
            set { this.SetValue(ref __allotmentQty, value); }
        }

        // 已訂數量
        private int __bookedQty;
        public int BookedQty {
            get { return __bookedQty; }
            set { this.SetValue(ref __bookedQty, value); }
        }

        // 剩餘數量
        private int __balanceQty;
        public int BalanceQty {
            get { return __balanceQty; }
            set { this.SetValue(ref __balanceQty, value); }
        }

        // 待覆數量
        private int __pendingQty;
        public int PendingQty {
            get { return __pendingQty; }
            set { this.SetValue(ref __pendingQty, value); }
        }

        // 未完成數量
        private int __unCompletedQty;
        public int UnCompletedQty {
            get { return __unCompletedQty; }
            set { this.SetValue(ref __unCompletedQty, value); }
        }
    }
}
