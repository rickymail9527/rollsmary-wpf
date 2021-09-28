using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Base.View;
using RollsMary.Marker.ViewModel;
namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for CapitalTranWithdraw.xaml
    /// </summary>
    public partial class CapitalTranWithdrawView : BaseCore {

        public CapitalTranWithdrawView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CapitalTranWithdraw(null);
            InitializeComponent();
        }

        public CapitalTranWithdrawView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CapitalTranWithdraw(pKey);
            InitializeComponent();
        }
    }
}
