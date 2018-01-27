using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for Hotel 
    /// </summary>
    public partial class AdditionalExpensesDtlView : BaseCore {
        public AdditionalExpensesDtlView() {
            this.DataContext = ViewModelLocator.AdditionalExpensesDtlViewMain(null);
            InitializeComponent();
        }
        public AdditionalExpensesDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.AdditionalExpensesDtlViewMain(null);
            InitializeComponent();
        }


    }
}
