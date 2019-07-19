using RollsMary.Base.View;


namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RollTranMgmLstView.xaml
    /// </summary>
    public partial class RollTranMgmLstView : BaseCore {
        public RollTranMgmLstView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollTranMgmLst(null);
            InitializeComponent();
        }

        public RollTranMgmLstView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollTranMgmLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollTranMgmLst(null);
        }
    }
}
