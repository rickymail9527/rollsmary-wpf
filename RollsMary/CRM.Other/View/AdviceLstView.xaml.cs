using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for AdvicenLstView.xaml
    /// </summary>
    public partial class AdviceLstView : BaseCore {
        public AdviceLstView() {
            this.DataContext = Other.ViewModel.ViewModelLocator.AdviceLstViewMain(null);
            InitializeComponent();
        }

        public AdviceLstView(string pKey = null) {
            this.DataContext = Other.ViewModel.ViewModelLocator.AdviceLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
