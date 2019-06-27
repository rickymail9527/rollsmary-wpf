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
    public partial class RollingCapitalLstView : BaseCore {
        public RollingCapitalLstView() {
            //Check Register before refister View Model
            if (!SimpleIoc.Default.IsRegistered<RollingCapitalLstViewModel>()) {
                SimpleIoc.Default.Register<RollingCapitalLstViewModel>();
            }

            //Create ViewModel Instance and set it to DataContext
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(RollingCapitalLstViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<RollingCapitalLstViewModel>(Key);
            ((RollingCapitalLstViewModel)this.DataContext).TypeKey = Key;

            InitializeComponent();
        }
    }
}
