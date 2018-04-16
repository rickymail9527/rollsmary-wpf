using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {
    /// <summary>
    /// Interaction logic for RemittanceTranLstView.xaml
    /// </summary>
    public partial class DeptNotificationLstView : BaseCore {
        public DeptNotificationLstView() {
            this.DataContext = ViewModelLocator.DeptNotificationLst(null);
            InitializeComponent();
        }

        public DeptNotificationLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.DeptNotificationLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DeptNotificationLst(null);
        }
    }
}
