using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentNameLstView : BaseCore {
        public RoomAllotmentNameLstView() {
            this.DataContext = ViewModelLocator.RoomAllotmentNameLstViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentNameLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentNameLstViewMain(pKey);
            InitializeComponent();
        }

    }
}
