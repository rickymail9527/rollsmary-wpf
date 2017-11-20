using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentQuantityLstView : BaseCore {
        public RoomAllotmentQuantityLstView() {
            this.DataContext = ViewModelLocator.RoomAllotmentQuantityLstViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentQuantityLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentQuantityLstViewMain(pKey);
            InitializeComponent();
        }

    }
}
