using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for TipsTranLstView.xaml
    /// </summary>
    public partial class TipsTranLstView : BaseCore {

        public TipsTranLstView() {
            this.DataContext = ViewModel.ViewModelLocator.TipsTranLstView(null);
            InitializeComponent();
        }
        public TipsTranLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.TipsTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TipsTranLstView(null);
        }

    }
}
