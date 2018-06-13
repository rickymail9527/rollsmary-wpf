using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RoomAllotmentQuantityDtlView : BaseCore {
        public RoomAllotmentQuantityDtlView() {
            this.DataContext = ViewModelLocator.RoomAllotmentQuantityDtlViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentQuantityDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentQuantityDtlViewMain(pKey);
            InitializeComponent();
        }

    }

}
