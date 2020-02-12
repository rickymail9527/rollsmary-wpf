using Microstar.Navigator.MvvmSharp;

namespace CRM.Booking.Model {
    public sealed class RoomRequestQtyFilterModel : MvvmObserver {
        private bool __isSelected;
        public bool IsSelected {
            get { return __isSelected; }
            set { this.SetValue(ref __isSelected, value); }
        }

        private int __qty;
        public int Qty {
            get { return __qty; }
            set { this.SetValue(ref __qty, value); }
        }
    }
}
