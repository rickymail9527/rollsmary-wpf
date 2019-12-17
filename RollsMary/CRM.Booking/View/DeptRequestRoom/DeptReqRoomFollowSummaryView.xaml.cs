using CRM.Booking.ViewModel.DeptRequestRoom;
using RollsMary.Share.Models;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for DeptReqRoomFollowSummaryView.xaml
    /// </summary>
    public partial class DeptReqRoomFollowSummaryView : UserControl {
        public DeptReqRoomFollowSummaryView(string pDeptCd) {

            this.DataContext = new DeptReqRoomFollowSummaryViewModel(pDeptCd);
            InitializeComponent();
        }
    }
}
