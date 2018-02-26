using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignTourDtl.xaml
    /// </summary>
    public partial class ForeignTourDtlView : BaseCore {
        public ForeignTourDtlView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTourDtl(null);
            InitializeComponent();
        }

        public ForeignTourDtlView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTourDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignTourDtl(null);
        }
    }
}
