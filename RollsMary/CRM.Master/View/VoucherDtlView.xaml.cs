using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class VoucherDtlView : BaseCore {
        public VoucherDtlView() {
            this.DataContext = ViewModelLocator.VoucherDtlViewMain(null);
            InitializeComponent();
        }

        public VoucherDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.VoucherDtlViewMain(pKey);
            InitializeComponent();          
        }

        
    }


}
