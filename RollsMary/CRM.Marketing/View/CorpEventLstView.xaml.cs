using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for BookingCheckInLstView.xaml
    /// </summary>
    public partial class CorpEventLstView : BaseCore
    {
        public CorpEventLstView()
        {
            this.DataContext = ViewModelLocator.CorpEventLstViewMain(null);
            InitializeComponent();
        }

        public CorpEventLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.CorpEventLstViewMain(pKey);            
            InitializeComponent();
        }
    }
}
