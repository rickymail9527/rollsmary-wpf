using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RoomAllotmentStrCounterDtlView : BaseCore {
        public RoomAllotmentStrCounterDtlView() {
            this.DataContext = ViewModelLocator.RoomAllotmentStrCounterDtlViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentStrCounterDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentStrCounterDtlViewMain(pKey);
            InitializeComponent();
        }

    }

}