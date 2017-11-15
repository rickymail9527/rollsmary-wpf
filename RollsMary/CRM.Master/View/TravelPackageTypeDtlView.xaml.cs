using CRM.Master.ViewModel;
using RollsMary.Base.View;
namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for TravelPackageTypeDtlViewModelMain.xaml
    /// </summary>
    public partial class TravelPackageTypeDtlView : BaseCore {
        public TravelPackageTypeDtlView() {
            this.DataContext = ViewModelLocator.TravelPackageTypeDtlViewModelMain(null);
            InitializeComponent();
        }
        public TravelPackageTypeDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TravelPackageTypeDtlViewModelMain(null);
            InitializeComponent();
        }
    }

}
