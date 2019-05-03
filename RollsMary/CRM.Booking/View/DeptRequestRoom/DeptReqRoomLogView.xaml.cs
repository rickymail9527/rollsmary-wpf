using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    public partial class DeptReqRoomLogView : UserControl {
        public DeptReqRoomLogView() {
            this.DataContext = new DeptReqRoomLogViewModel();

            InitializeComponent();
        }
    }
}
