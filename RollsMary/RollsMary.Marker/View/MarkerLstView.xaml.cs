using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerLst.xaml
    /// </summary>
    public partial class MarkerLstView : BaseCore {
        public MarkerLstView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerLst(null);
            InitializeComponent();
        }

        public MarkerLstView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerLst(null);
        }
    }
}
