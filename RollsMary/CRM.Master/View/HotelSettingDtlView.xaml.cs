using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class HotelSettingDtlView : BaseCore {
        public HotelSettingDtlView() {
            this.DataContext = ViewModelLocator.HotelSettingDtlViewMain(null);
            InitializeComponent();
        }

        public HotelSettingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelSettingDtlViewMain(pKey);
            InitializeComponent();
        }

    }

}
