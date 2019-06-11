using System.Windows;
using System.Windows.Controls;
using RollsMary.Base.View;

using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Master.ViewModel;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class RollingEditRefNoView : BaseCore {
        public RollingEditRefNoView() {
            //Check Register before refister View Model
            if (!SimpleIoc.Default.IsRegistered<RollingEditRefNoViewModel>()) {
                SimpleIoc.Default.Register<RollingEditRefNoViewModel>();
            }

            //Create ViewModel Instance and set it to DataContext
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(RollingEditRefNoViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<RollingEditRefNoViewModel>(Key);
            ((RollingEditRefNoViewModel)this.DataContext).TypeKey = Key;

            InitializeComponent();
        }
    }
}
