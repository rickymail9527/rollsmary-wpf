using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RoomAllotmentNameDtlView : BaseCore {
        public RoomAllotmentNameDtlView() {
            this.DataContext = ViewModelLocator.RoomAllotmentNameDtlViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentNameDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentNameDtlViewMain(pKey);
            InitializeComponent();
        }

    }

}
