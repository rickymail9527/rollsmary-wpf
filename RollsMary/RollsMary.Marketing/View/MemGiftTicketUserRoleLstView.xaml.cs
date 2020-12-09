
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    public partial class MemGiftTicketUserRoleLstView : BaseCore {
        public MemGiftTicketUserRoleLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketUserRoleLstView(null);
            InitializeComponent();
        }

        public MemGiftTicketUserRoleLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketUserRoleLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketUserRoleLstView(null);
        }
    }
}