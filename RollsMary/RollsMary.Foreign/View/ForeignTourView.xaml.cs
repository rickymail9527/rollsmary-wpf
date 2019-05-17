using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignTourView.xaml
    /// </summary>
    public partial class ForeignTourView : BaseCore {
        public ForeignTourView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTour(null);
            InitializeComponent();
        }

        public ForeignTourView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTour(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignTour(null);
        }
    }
}
