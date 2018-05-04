using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for IOUWarnLstView.xaml
    /// </summary>
    public partial class IOUWarnLstView : BaseCore {
        public IOUWarnLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.IOUWarnLst(null);
            InitializeComponent();
        }

        public IOUWarnLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.IOUWarnLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUWarnLst(null);
        }
    }
}
