using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RemoteOperationLst.xaml
    /// </summary>
    public partial class RemoteOperationLst : BaseCore {
        public RemoteOperationLst() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RemoteOperationLst(null);
            InitializeComponent();
        }

        public RemoteOperationLst(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RemoteOperationLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemoteOperationLst(null);
        }
    }
}
