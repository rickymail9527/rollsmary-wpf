using RollsMary.Base.View;


namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for PitRequestLstView.xaml
    /// </summary>
    public partial class PitRequestLstView : BaseCore {
        public PitRequestLstView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PitRequestLst(null);
            InitializeComponent();
        }

        public PitRequestLstView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PitRequestLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PitRequestLst(null);
        }

    }
}
