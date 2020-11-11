
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    public partial class MemGiftTicketLstView : BaseCore {
        public MemGiftTicketLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketLstView(null);
            InitializeComponent();
        }

        public MemGiftTicketLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketLstView(null);
        }
    }
}