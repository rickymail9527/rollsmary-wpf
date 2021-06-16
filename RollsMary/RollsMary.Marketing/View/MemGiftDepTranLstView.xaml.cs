
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    public partial class MemGiftDepTranLstView : BaseCore {
        public MemGiftDepTranLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftDepTranLstView(null);
            InitializeComponent();
        }

        public MemGiftDepTranLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftDepTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftDepTranLstView(null);
        }
    }
}