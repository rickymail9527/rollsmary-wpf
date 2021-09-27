
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    public partial class MemGiftFreezeTranLstView : BaseCore {
        public MemGiftFreezeTranLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftFreezeTranLstView(null);
            InitializeComponent();
        }

        public MemGiftFreezeTranLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftFreezeTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftFreezeTranLstView(null);
        }
    }
}