using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RoomAllotmentQtyWithDtlMappingView : BaseCore {
        public RoomAllotmentQtyWithDtlMappingView() {
            this.DataContext = ViewModelLocator.RoomAllotmentQtyWithDtlMappingViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentQtyWithDtlMappingView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentQtyWithDtlMappingViewMain(pKey);
            InitializeComponent();
        }

    }

}
