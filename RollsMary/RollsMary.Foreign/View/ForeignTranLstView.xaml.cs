using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignTourLst.xaml
    /// </summary>
    public partial class ForeignTranLstView : BaseCore {
        public ForeignTranLstView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTranLst(null);
            InitializeComponent();
        }

        public ForeignTranLstView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignTranLst(null);
        }
    }
}
