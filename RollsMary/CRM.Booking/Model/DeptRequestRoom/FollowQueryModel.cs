using Microstar.Navigator.MvvmSharp;

namespace CRM.Booking.Model {
    public class FollowQueryModel : MvvmObserver {
        private bool __isSelected;
        public bool IsSelected {
            get { return __isSelected; }
            set { this.SetValue(ref __isSelected, value); }
        }

        private long __staffRID;
        public long StaffRID {
            get { return __staffRID; }
            set { this.SetValue(ref __staffRID, value); }
        }

        private string __staffName;
        public string StaffName {
            get { return __staffName; }
            set { this.SetValue(ref __staffName, value); }
        }
    }
}
