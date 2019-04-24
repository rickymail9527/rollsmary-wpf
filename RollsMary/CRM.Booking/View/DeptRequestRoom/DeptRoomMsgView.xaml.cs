using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for DeptRoomMsgView.xaml
    /// </summary>
    public partial class DeptRoomMsgView : UserControl {
        public DeptRoomMsgView(long pDeptReqRoomRid, long pDeptRespRoomRid) {
            this.DataContext = new DeptRoomMsgViewModel(pDeptReqRoomRid, pDeptRespRoomRid);

            InitializeComponent();
        }
    }
}
