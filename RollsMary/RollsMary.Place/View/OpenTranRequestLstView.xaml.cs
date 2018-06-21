using RollsMary.Base.View;
using RollsMary.Place.ViewModel;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for OpenTranRequestLstView.xaml
    /// </summary>
    public partial class OpenTranRequestLstView : BaseCore {
        public OpenTranRequestLstView() {
            this.DataContext = ViewModelLocator.OpenTranRequestLstView(null);
            InitializeComponent();
        }

        public OpenTranRequestLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.OpenTranRequestLstView(pKey);
            InitializeComponent();
        }
    }
}
