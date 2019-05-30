using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for RESTAURANTSETTINGDtlView.xaml
    /// </summary>
    public partial class RestaurantSettingDtlView : BaseCore {
        public RestaurantSettingDtlView() {
            this.DataContext = ViewModelLocator.RestaurantSettingDtlViewMain(null);
            InitializeComponent();
        }
        public RestaurantSettingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RestaurantSettingDtlViewMain(null);
            InitializeComponent();
        }


    }
}
