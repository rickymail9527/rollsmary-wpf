using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for DeptRoomMsgView.xaml
    /// </summary>
    public partial class DeptRoomMsgView : UserControl {
        public DeptRoomMsgView(object pSaveDeptRespRoom, object pDeptRespRoom) {
            this.DataContext = new DeptRoomMsgViewModel(pSaveDeptRespRoom, pDeptRespRoom);

            InitializeComponent();
        }
    }
}
