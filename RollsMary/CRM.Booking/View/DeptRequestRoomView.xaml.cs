using CRM.Booking.ViewModels;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MDRequestRoomView.xaml
    /// </summary>
    public partial class DeptRequestRoomView : BaseCore {
        public DeptRequestRoomView() {
            InitializeComponent();

            this.DataContext = new DeptRequestRoomViewModel();
        }
    }
}
