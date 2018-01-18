using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Base.View;
using RollsMary.Marker.ViewModel;
namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for CapitalDtlView.xaml
    /// </summary>
    public partial class CapitalDtlView : BaseCore {
        //public CapitalDtlView() {
        //    InitializeComponent();
        //}

        public CapitalDtlView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CapitalDtl(null);
            InitializeComponent();
        }

        public CapitalDtlView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.CapitalDtl(pKey);
            InitializeComponent();
        }
    }
}
