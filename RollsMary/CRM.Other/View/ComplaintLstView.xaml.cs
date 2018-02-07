using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for ContactTranLstView.xaml
    /// </summary>
    public partial class ComplaintLstView : BaseCore {
        public ComplaintLstView() {
            this.DataContext = Other.ViewModel.ViewModelLocator.ComplaintLstViewMain(null);
            InitializeComponent();
        }

        public ComplaintLstView(string pKey = null) {
            this.DataContext = Other.ViewModel.ViewModelLocator.ComplaintLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
