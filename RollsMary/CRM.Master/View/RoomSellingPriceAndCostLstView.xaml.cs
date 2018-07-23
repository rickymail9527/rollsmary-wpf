using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomSellingPriceAndCostLstView : BaseCore
    {
        public RoomSellingPriceAndCostLstView()
        {
            this.DataContext = ViewModelLocator.RoomSellingPriceAndCostLstViewMain(null);
            InitializeComponent();
        }

        public RoomSellingPriceAndCostLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RoomSellingPriceAndCostLstViewMain(pKey);
            InitializeComponent();
        }
        
    }
}
