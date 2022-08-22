using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for CreditDtlView.xaml
    /// </summary>
    public partial class CreditDtlView : BaseCore {
        //public CreditDtlView() {
        //    InitializeComponent();
        //}

        public CreditDtlView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CreditDtl(null);
            InitializeComponent();
        }

        public CreditDtlView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CreditDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditDtl(null);
        }

        private void LbForeignCreditType_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {

        }
    }
}
