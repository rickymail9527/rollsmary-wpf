using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class HotelSettingLstView : BaseCore {
        public HotelSettingLstView() {
            this.DataContext = ViewModelLocator.HotelSettingLstViewMain(null);
            InitializeComponent();
        }

        public HotelSettingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelSettingLstViewMain(pKey);
            InitializeComponent();
        }

    }
}
