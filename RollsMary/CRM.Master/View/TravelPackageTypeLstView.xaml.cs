using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for TravelPackageTypeLstViewModelMain.xaml
    /// </summary>
    public partial class TravelPackageTypeLstView : BaseCore {
        public TravelPackageTypeLstView() {
            this.DataContext = ViewModelLocator.TravelPackageTypeLstViewModelMain(null);
            InitializeComponent();
        }

        public TravelPackageTypeLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.TravelPackageTypeLstViewModelMain(null);
            InitializeComponent();
        }
    }

}
