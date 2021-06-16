using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    public partial class DeptReqRoomFollowSummaryView : UserControl {
        public DeptReqRoomFollowSummaryView() {
            this.DataContext = new DeptReqRoomFollowSummaryViewModel();

            InitializeComponent();
        }
    }
}
