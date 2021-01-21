using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for PitRequestLstView.xaml
    /// </summary>
    public partial class PitRequestDtlView : BaseCore {
        public PitRequestDtlView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PitRequestDtl(null);
            InitializeComponent();
        }

        public PitRequestDtlView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PitRequestDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PitRequestDtl(null);
        }

    }
}
