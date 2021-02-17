using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for CreditLstView.xaml
    /// </summary>
    public partial class CreditLstView : BaseCore {
        public CreditLstView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CreditLst(null);
            InitializeComponent();
        }

        public CreditLstView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CreditLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditLst(null);
        }
    }
}
