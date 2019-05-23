using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for EventDtlView.xaml
    /// </summary>
    public partial class GiftTranRedemView : BaseCore {
        public GiftTranRedemView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.GiftTranRedem(null);
            InitializeComponent();
        }
        public GiftTranRedemView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.GiftTranRedem(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GiftTranRedem(null);
        }
    }
}
