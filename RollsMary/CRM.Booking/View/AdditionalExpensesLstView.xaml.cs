using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for AdditionalExpensesLstView.xaml
    /// </summary>
    public partial class AdditionalExpensesLstView : BaseCore {

        public AdditionalExpensesLstView() {
            this.DataContext = ViewModelLocator.AdditionalExpensesLstViewMain(null);
            InitializeComponent();
        }

        public AdditionalExpensesLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.AdditionalExpensesLstViewMain(null);
            InitializeComponent();
        }
    }
}