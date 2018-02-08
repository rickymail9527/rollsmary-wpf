namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopUpMDCustomerTarget.xaml
    /// </summary>
    public partial class PopUpMDCustomerTargetView : BaseCore {



        public PopUpMDCustomerTargetView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopUpMDCustomerTarget(null);
            InitializeComponent();
        }

        public PopUpMDCustomerTargetView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopUpMDCustomerTarget(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDCustomerTarget(null);
        }
    }
}
