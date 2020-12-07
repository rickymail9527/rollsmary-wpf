using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Description for CCAgentIOUOsView.
    /// </summary>
    public partial class ForeignIOUView : BaseCore {

        public ForeignIOUView() {
            this.DataContext = ViewModel.ViewModelLocator.ForeignIOU(null);
            InitializeComponent();
        }

        public ForeignIOUView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ForeignIOU(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignIOU(null);
        }
    }
}