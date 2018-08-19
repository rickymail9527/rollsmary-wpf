using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopUpIOURejectLogView.xaml
    /// </summary>
    public partial class PopUpIOURejectLogView : BaseCore {
        public PopUpIOURejectLogView() {
            this.DataContext = ViewModel.ViewModelLocator.PopUpIOURejectLogView(null);
            InitializeComponent();
        }

        public PopUpIOURejectLogView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopUpIOURejectLogView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpIOURejectLogView(null);
        }
    }
}
