using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for SunTripBookingHotelView.xaml
    /// </summary>
    public partial class SunTripBookingHotelView : UserControl {
        public SunTripBookingHotelView(object pSaveDeptRespRoom, object pDeptRespRoom) {
            this.DataContext = new SunTripBookingHotelViewModel(pSaveDeptRespRoom, pDeptRespRoom);

            InitializeComponent();
        }
    }
}
