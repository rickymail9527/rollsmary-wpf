using Microstar.Navigator.MvvmSharp;
using System.Collections.ObjectModel;

namespace CRM.Booking.Model {
    public sealed class ScheduleModel : MvvmObserver {
        private int __allotmentQty;
        public int AllotmentQty {
            get { return __allotmentQty; }
            set { this.SetValue(ref __allotmentQty, value); }
        }

        private int __requestQty;
        public int RequestQty {
            get { return __requestQty; }
            set { this.SetValue(ref __requestQty, value); }
        }

        private int __competedQty;
        public int CompletedQty {
            get { return __competedQty; }
            set { this.SetValue(ref __competedQty, value); }
        }

        private int __queueQty;
        public int QueueQty {
            get { return __queueQty; }
            set { this.SetValue(ref __queueQty, value); }
        }

        private int __newRequestQty;
        public int NewRequestQty {
            get { return __newRequestQty; }
            set { this.SetValue(ref __newRequestQty, value); }
        }

        private ObservableCollection<SpecialDayModel> __specialDayLst;
        public ObservableCollection<SpecialDayModel> SpecialDayLst {
            get { return __specialDayLst ?? (__specialDayLst = new ObservableCollection<SpecialDayModel>()); }
            set { this.SetValue(ref __specialDayLst, value); }
        }
    }
}
