using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class HotelRoomNameSettingDtlView : BaseCore {
        public HotelRoomNameSettingDtlView() {
            this.DataContext = ViewModelLocator.HotelRoomNameSettingDtlViewMain(null);
            InitializeComponent();
        }

        public HotelRoomNameSettingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelRoomNameSettingDtlViewMain(pKey);
            InitializeComponent();
        }

    }

}
