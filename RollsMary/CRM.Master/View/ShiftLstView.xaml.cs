using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShiftLstView.xaml
    /// </summary>
    public partial class ShiftLstView : BaseCore {
        public ShiftLstView() {
            this.DataContext = ViewModelLocator.ShiftLstViewModelMain(null);
            InitializeComponent();
        }

        public ShiftLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.ShiftLstViewModelMain(null);
            InitializeComponent();
        }
    }
}
