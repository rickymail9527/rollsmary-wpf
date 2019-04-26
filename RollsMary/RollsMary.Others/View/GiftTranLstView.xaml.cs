using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// 
    /// Interaction logic for AgentCardLstView.xaml
    /// </summary>
    public partial class GiftTranLstView : BaseCore {
        public GiftTranLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.GiftTranLst(null);
            InitializeComponent();
        }

        public GiftTranLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.GiftTranLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GiftTranLst(null);
        }
    }
}
