using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for RollTranInTouchLstView.xaml
    /// </summary>
    public partial class RollTranInTouchLstView : BaseCore {
        public RollTranInTouchLstView() {
            this.DataContext = ViewModel.ViewModelLocator.RollTranInTouchLstView(null);
            InitializeComponent();
        }


        public RollTranInTouchLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.RollTranInTouchLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollTranInTouchLstView(null);
        }

    }
}
