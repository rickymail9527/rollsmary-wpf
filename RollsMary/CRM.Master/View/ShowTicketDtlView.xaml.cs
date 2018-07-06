using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShowTicketDtlView.xaml
    /// </summary>
    public partial class ShowTicketDtlView : BaseCore {

        public ShowTicketDtlView() {
            this.DataContext = ViewModelLocator.ShowTicketDtlViewModelMain(null);
            InitializeComponent();
        }

        public ShowTicketDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ShowTicketDtlViewModelMain(null);
            InitializeComponent();
        }

       
    }
    }

