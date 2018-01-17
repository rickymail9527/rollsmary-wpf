using Microstar.Navigator.MvvmSharp;

namespace CRM.Booking.Model {
    public sealed class ScheduleModel : MvvmObserver {
        private int __allotmentRoomAmt;
        public int AllotmentRoomAmt {
            get { return __allotmentRoomAmt; }
            set { this.SetValue(ref __allotmentRoomAmt, value); }
        }

        private int __requestRoomAmt;
        public int RequestRoomAmt {
            get { return __requestRoomAmt; }
            set { this.SetValue(ref __requestRoomAmt, value); }
        }

        private int __providedRoomAmt;
        public int ProvidedRoomAmt {
            get { return __providedRoomAmt; }
            set { this.SetValue(ref __providedRoomAmt, value); }
        }
    }
}
