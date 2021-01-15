
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    public partial class MemGiftTicketSetView : BaseCore {
        public MemGiftTicketSetView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketSetView(null);
            InitializeComponent();
        }

        public MemGiftTicketSetView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketSetView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemGiftTicketSetView(null);
        }
    }
}