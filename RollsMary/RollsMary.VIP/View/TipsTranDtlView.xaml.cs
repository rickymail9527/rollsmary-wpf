using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for TipsTranDtlView.xaml
    /// </summary>
    public partial class TipsTranDtlView : BaseCore {
        public TipsTranDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.TipsTranDtlView(null);
            InitializeComponent();
        }
        public TipsTranDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.TipsTranDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TipsTranDtlView(null);
        }

    }
}
