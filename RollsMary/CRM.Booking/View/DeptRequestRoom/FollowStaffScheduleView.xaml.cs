using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for FollowStaffAllotmentView.xaml
    /// </summary>
    public partial class FollowStaffScheduleView : UserControl {
        public FollowStaffScheduleView() {
            this.DataContext = new FollowStaffScheduleViewModel();
            InitializeComponent();
        }

    }
}
