using Microstar.Navigator.MvvmSharp;
using System.Collections.ObjectModel;

namespace CRM.Booking.Model {
    public sealed class ScheduleModel : MvvmObserver {
        private int __roomAllotmentAmt;
        public int RoomAllotmentAmt {
            get { return __roomAllotmentAmt; }
            set { this.SetValue(ref __roomAllotmentAmt, value); }
        }

        private int __roomRequestAmt;
        public int RoomRequestAmt {
            get { return __roomRequestAmt; }
            set { this.SetValue(ref __roomRequestAmt, value); }
        }

        private int __roomCompetedAmt;
        public int RoomCompletedAmt {
            get { return __roomCompetedAmt; }
            set { this.SetValue(ref __roomCompetedAmt, value); }
        }

        private int __newRequestAmt;
        public int NewRequestAmt {
            get { return __newRequestAmt; }
            set { this.SetValue(ref __newRequestAmt, value); }
        }

        private ObservableCollection<SpecialDayModel> __specialDayLst;
        public ObservableCollection<SpecialDayModel> SpecialDayLst {
            get { return __specialDayLst ?? (__specialDayLst = new ObservableCollection<SpecialDayModel>()); }
        }
    }
}
