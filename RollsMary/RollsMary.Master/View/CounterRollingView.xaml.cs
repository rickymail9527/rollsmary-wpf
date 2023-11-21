using System.Windows;
using System.Windows.Controls;
using RollsMary.Base.View;

using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Master.ViewModel;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyLst.
    /// </summary>
    public partial class CounterRollingView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyLst class.
        /// </summary>
        public CounterRollingView() {

            //Check Register before refister View Model
            if (!SimpleIoc.Default.IsRegistered<CounterRollingViewModel>()) {
                SimpleIoc.Default.Register<CounterRollingViewModel>();
            }

            //Create ViewModel Instance and set it to DataContext
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(CounterRollingViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<CounterRollingViewModel>(Key);
            ((CounterRollingViewModel)this.DataContext).TypeKey = Key;

            InitializeComponent();
        }
    }
}