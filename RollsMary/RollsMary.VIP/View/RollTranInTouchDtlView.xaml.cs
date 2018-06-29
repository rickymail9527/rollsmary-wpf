using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for RollTranInTouchDtlView.xaml
    /// </summary>
    public partial class RollTranInTouchDtlView : BaseCore {
        public RollTranInTouchDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.RollTranInTouchDtlView(null);
            InitializeComponent();
        }


        public RollTranInTouchDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.RollTranInTouchDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollTranInTouchDtlView(null);
        }

    }
}
