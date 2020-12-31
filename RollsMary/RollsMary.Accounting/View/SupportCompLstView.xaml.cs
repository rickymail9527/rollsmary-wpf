using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for AccountingSupportCompLstView.xaml
    /// </summary>
    public partial class SupportCompLstView : BaseCore {
        public SupportCompLstView() {
            this.DataContext = ViewModel.ViewModelLocator.SupportCompLst(null);
            InitializeComponent();
        }

        public SupportCompLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.SupportCompLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SupportCompLst(null);
        }

    }
}
