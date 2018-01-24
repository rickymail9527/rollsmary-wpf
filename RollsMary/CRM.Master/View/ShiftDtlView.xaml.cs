using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShiftDtlView.xaml
    /// </summary>
    public partial class ShiftDtlView : BaseCore {
        public ShiftDtlView() {
            this.DataContext = ViewModelLocator.ShiftDtlViewModelMain(null);
            InitializeComponent();
        }

        public ShiftDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ShiftDtlViewModelMain(null);
            InitializeComponent();
        }
    }
}
