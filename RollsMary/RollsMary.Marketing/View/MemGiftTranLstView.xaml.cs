
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementView.xaml
    /// </summary>
    public partial class MemGiftTranLstView : BaseCore {
        public MemGiftTranLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTranLstView(null);
            InitializeComponent();
        }

        public MemGiftTranLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTranLstView(null);
        }
    }
}