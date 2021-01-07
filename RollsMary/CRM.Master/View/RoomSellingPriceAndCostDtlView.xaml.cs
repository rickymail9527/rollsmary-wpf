using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RoomSellingPriceAndCostDtlView : BaseCore {
        public RoomSellingPriceAndCostDtlView() {
            this.DataContext = ViewModelLocator.RoomSellingPriceAndCostDtlViewMain(null);
            InitializeComponent();
        }

        public RoomSellingPriceAndCostDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomSellingPriceAndCostDtlViewMain(pKey);
            InitializeComponent();
        }

    }

}
