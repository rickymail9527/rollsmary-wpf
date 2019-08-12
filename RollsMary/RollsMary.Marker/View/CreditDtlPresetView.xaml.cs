using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for CreditDtlView.xaml
    /// </summary>
    public partial class CreditDtlPresetView : BaseCore {
        //public CreditDtlView() {
        //    InitializeComponent();
        //}

        public CreditDtlPresetView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CreditDtlPreset(null);
            InitializeComponent();
        }

        public CreditDtlPresetView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CreditDtlPreset(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditDtlPreset(null);
        }
    }
}
