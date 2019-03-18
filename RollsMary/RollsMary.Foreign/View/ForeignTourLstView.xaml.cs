using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignTourLst.xaml
    /// </summary>
    public partial class ForeignTourLstView : BaseCore {
        public ForeignTourLstView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTourLst(null);
            InitializeComponent();
        }

        public ForeignTourLstView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTourLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignTourLst(null);
        }
    }
}
