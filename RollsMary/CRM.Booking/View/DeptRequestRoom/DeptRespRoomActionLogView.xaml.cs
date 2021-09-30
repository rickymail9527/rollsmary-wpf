using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for DeptRespRoomActionLogView.xaml
    /// </summary>
    public partial class DeptRespRoomActionLogView : UserControl {
        public DeptRespRoomActionLogView(long pDeptReqRoomRid, long pDeptRespRoomRid) {
            this.DataContext = new DeptRespRoomActionLogViewModel(pDeptReqRoomRid, pDeptRespRoomRid);

            InitializeComponent();
        }
    }
}
