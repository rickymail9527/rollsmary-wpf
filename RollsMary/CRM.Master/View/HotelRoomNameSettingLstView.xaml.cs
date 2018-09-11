using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class HotelRoomNameSettingLstView : BaseCore {
        public HotelRoomNameSettingLstView() {
            this.DataContext = ViewModelLocator.HotelRoomNameSettingLstViewMain(null);
            InitializeComponent();
        }

        public HotelRoomNameSettingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelRoomNameSettingLstViewMain(pKey);
            InitializeComponent();
        }

    }
}
