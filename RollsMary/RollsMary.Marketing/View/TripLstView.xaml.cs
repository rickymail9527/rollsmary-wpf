using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for TripLstView.xaml
    /// </summary>
    public partial class TripLstView : BaseCore {
        public TripLstView() {
             this.DataContext = Marketing.ViewModel.ViewModelLocator.TripLstView(null);
            InitializeComponent();
        }

        public TripLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripLstView(null);
        }
    }
}
