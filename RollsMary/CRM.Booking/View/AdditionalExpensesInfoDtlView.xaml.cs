using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for AdditionalExpensesInfoDtlView
    /// </summary>
    public partial class AdditionalExpensesInfoDtlView : BaseCore {

        public AdditionalExpensesInfoDtlView() {
            this.DataContext = ViewModelLocator.AdditionalExpensesInfoDtlViewMain(null);
            InitializeComponent();
        }

        public AdditionalExpensesInfoDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.AdditionalExpensesInfoDtlViewMain(null);
            InitializeComponent();
        }
    }
}