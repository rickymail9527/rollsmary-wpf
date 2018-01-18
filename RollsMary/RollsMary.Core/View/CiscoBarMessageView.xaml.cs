using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {

    public partial class CiscoBarMessageView : BaseCore {

        public CiscoBarMessageView() {
            InitializeComponent();
            DataContext = ViewModelLocator.CiscoBarMessage;
        }
    }
}