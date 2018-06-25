using CRM.Master.ViewModel;
using RollsMary.Base.View;
namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShowTicketPriceDtlView.xaml
    /// </summary>
    public partial class ShowTicketPriceDtlView : BaseCore {
        public ShowTicketPriceDtlView() {
             this.DataContext = ViewModelLocator.ShowTicketPriceDtlViewModelMain(null);
            InitializeComponent();
        }
        public ShowTicketPriceDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ShowTicketPriceDtlViewModelMain(null);
            InitializeComponent();
        }

    }
}
