using RollsMary.Base.View;


namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RollTranTBLstView.xaml
    /// </summary>
    public partial class RollTranTBLstView : BaseCore {
        public RollTranTBLstView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollTranTBLst(null);
            InitializeComponent();
        }

        public RollTranTBLstView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollTranTBLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollTranTBLst(null);
        }
    }
}
