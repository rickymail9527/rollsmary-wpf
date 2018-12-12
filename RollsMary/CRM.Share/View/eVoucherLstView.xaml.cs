using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View {

    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class eVoucherLstView : BaseCore {

        public eVoucherLstView() {
            this.DataContext = ViewModelLocator.eVoucherLstViewMain(null);
            InitializeComponent();
        }

        public eVoucherLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.eVoucherLstViewMain(pKey);
            InitializeComponent();
        }
    }
}