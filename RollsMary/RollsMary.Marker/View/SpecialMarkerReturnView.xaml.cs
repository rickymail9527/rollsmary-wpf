using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for SpecialMarkerReturnView.xaml
    /// </summary>
    public partial class SpecialMarkerReturnView : BaseCore {
        public SpecialMarkerReturnView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.SpecialMarkerReturn(null);
            InitializeComponent();
        }

        public SpecialMarkerReturnView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.SpecialMarkerReturn(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialMarkerReturn(null);
        }
    }
}
