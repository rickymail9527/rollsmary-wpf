using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for RESTAURANTSETTINGLstView.xaml
    /// </summary>
    public partial class RestaurantSettingLstView : BaseCore {
        public RestaurantSettingLstView() {
            this.DataContext = ViewModelLocator.RestaurantSettingLstViewMain(null);
            InitializeComponent();
        }
        public RestaurantSettingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RestaurantSettingLstViewMain(null);
            InitializeComponent();
        }
    }
}
