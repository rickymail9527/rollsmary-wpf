using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for RemittanceTranLstView.xaml
    /// </summary>
    public partial class RemittanceTranLstView : BaseCore {
        public RemittanceTranLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceTranLst(null);
            InitializeComponent();
        }

        public RemittanceTranLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceTranLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemittanceTranLst(null);
        }
    }
}
