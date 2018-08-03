using System.Windows;
using System.Windows.Controls;
using RollsMary.Base.View;

using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Store.ViewModel;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranBDtlView.
    /// </summary>
    public partial class ChipTranBDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the ChipTranBDtlView class.
        /// </summary>
        public ChipTranBDtlView() {

            //Check Register before refister View Model
            if (!SimpleIoc.Default.IsRegistered<ChipTranBDtlViewModel>()) {
                SimpleIoc.Default.Register<ChipTranBDtlViewModel>();
            }

            //Create ViewModel Instance and set it to DataContext
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(ChipTranBDtlViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<ChipTranBDtlViewModel>(Key);
            ((ChipTranBDtlViewModel)this.DataContext).TypeKey = Key;

            InitializeComponent();

        }

    }
}