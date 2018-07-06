using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for MonitorPhotoLst.xaml
    /// </summary>
    public partial class MonitorPhotoLstView : BaseCore {
        public MonitorPhotoLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.MonitorPhotoLst(null);
            InitializeComponent();
        }

        public MonitorPhotoLstView(string pKey) {
            this.DataContext = Master.ViewModel.ViewModelLocator.MonitorPhotoLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MonitorPhotoLst(null);
        }
    }
}