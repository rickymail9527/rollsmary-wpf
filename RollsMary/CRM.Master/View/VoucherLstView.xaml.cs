using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class VoucherLstView : BaseCore {
        public VoucherLstView() {
            this.DataContext = ViewModelLocator.VoucherLstViewMain(null);
            InitializeComponent();
        }

        public VoucherLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.VoucherLstViewMain(pKey);
            InitializeComponent();
        }


    }


}
