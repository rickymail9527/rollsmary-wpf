using RollsMary.Base.View;


namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupStoreCTransferToView.xaml
    /// </summary>
    public partial class PopupStoreCTransferToView : BaseCore {
        public PopupStoreCTransferToView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopupStoreCTransferTo(null);
            InitializeComponent();
        }

        public PopupStoreCTransferToView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopupStoreCTransferTo(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupStoreCTransferTo(null);
        }
    }
}
