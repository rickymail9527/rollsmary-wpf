/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Foreign.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Foreign.Model;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global;

namespace RollsMary.Foreign.ViewModel {
    /// <summary>
    /// This class contains static references to all the view models in the
    /// application and provides an entry point for the bindings.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                SimpleIoc.Default.Register<IDataService, Design.DesignDataService>();
                SimpleIoc.Default.Register<IForeignRepository, ForeignRepository>();
                SimpleIoc.Default.Register<ForeignTourLstViewModel>();
                SimpleIoc.Default.Register<ForeignTourDtlViewModel>();
                SimpleIoc.Default.Register<ForeignTourViewModel>();
                SimpleIoc.Default.Register<ForeignGameSiteLstViewModel>();
                SimpleIoc.Default.Register<ForeignGameSiteViewModel>();
                SimpleIoc.Default.Register<ForeignGameSiteDtlViewModel>();
                SimpleIoc.Default.Register<ForeignIOUViewModel>();
                SimpleIoc.Default.Register<ForeignTranLstViewModel>();
                SimpleIoc.Default.Register<ForeignTranDtlViewModel>();
                SimpleIoc.Default.Register<ForeignTranDtlV2ViewModel>();
                SimpleIoc.Default.Register<Popup.ForeignRatioViewModel>();
                SimpleIoc.Default.Register<Popup.ForeignSettleViewModel>();
                SimpleIoc.Default.Register<Popup.ForeignSettleV2ViewModel>();
                SimpleIoc.Default.Register<Popup.PopupForeignTranDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<IDataService, DataService>();
                SimpleIoc.Default.Register<IForeignRepository, ForeignRepository>();
                SimpleIoc.Default.Register<ForeignTourLstViewModel>();
                SimpleIoc.Default.Register<ForeignTourDtlViewModel>();
                SimpleIoc.Default.Register<ForeignTourViewModel>();
                SimpleIoc.Default.Register<ForeignGameSiteLstViewModel>();
                SimpleIoc.Default.Register<ForeignGameSiteViewModel>();
                SimpleIoc.Default.Register<ForeignGameSiteDtlViewModel>();
                SimpleIoc.Default.Register<ForeignIOUViewModel>();
                SimpleIoc.Default.Register<ForeignTranLstViewModel>();
                SimpleIoc.Default.Register<ForeignTranDtlViewModel>();
                SimpleIoc.Default.Register<ForeignTranDtlV2ViewModel>();
                SimpleIoc.Default.Register<Popup.ForeignRatioViewModel>();
                SimpleIoc.Default.Register<Popup.ForeignSettleViewModel>();
                SimpleIoc.Default.Register<Popup.ForeignSettleV2ViewModel>();
                SimpleIoc.Default.Register<Popup.PopupForeignTranDtlViewModel>();
            }

            SimpleIoc.Default.Register<MainViewModel>();
        }

        /// <summary>
        /// Gets the Main property.
        /// </summary>
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Performance",
            "CA1822:MarkMembersAsStatic",
            Justification = "This non-static member is needed for data binding purposes.")]
        public MainViewModel Main {
            get {
                return ServiceLocator.Current.GetInstance<MainViewModel>();
            }
        }

        public static ForeignTourLstViewModel ForeignTourLst(string pKey) {
            string _key = Func.Get_RealKey<ForeignTourLstViewModel>(pKey);
            ForeignTourLstViewModel _vm = ServiceLocator.Current.GetInstance<ForeignTourLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignTourDtlViewModel ForeignTourDtl(string pKey) {
            string _key = Func.Get_RealKey<ForeignTourDtlViewModel>(pKey);
            ForeignTourDtlViewModel _vm = ServiceLocator.Current.GetInstance<ForeignTourDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignTourViewModel ForeignTour(string pKey) {
            string _key = Func.Get_RealKey<ForeignTourViewModel>(pKey);
            ForeignTourViewModel _vm = ServiceLocator.Current.GetInstance<ForeignTourViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignGameSiteLstViewModel ForeignGameSiteLst(string pKey) {
            string _key = Func.Get_RealKey<ForeignGameSiteLstViewModel>(pKey);
            ForeignGameSiteLstViewModel _vm = ServiceLocator.Current.GetInstance<ForeignGameSiteLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignGameSiteViewModel ForeignGameSite(string pKey) {
            string _key = Func.Get_RealKey<ForeignGameSiteViewModel>(pKey);
            ForeignGameSiteViewModel _vm = ServiceLocator.Current.GetInstance<ForeignGameSiteViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignGameSiteDtlViewModel ForeignGameSiteDtl(string pKey) {
            string _key = Func.Get_RealKey<ForeignGameSiteDtlViewModel>(pKey);
            ForeignGameSiteDtlViewModel _vm = ServiceLocator.Current.GetInstance<ForeignGameSiteDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignIOUViewModel ForeignIOU(string pKey) {
            string _key = Func.Get_RealKey<ForeignIOUViewModel>(pKey);
            ForeignIOUViewModel _vm = ServiceLocator.Current.GetInstance<ForeignIOUViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignTranLstViewModel ForeignTranLst(string pKey) {
            string _key = Func.Get_RealKey<ForeignTranLstViewModel>(pKey);
            ForeignTranLstViewModel _vm = ServiceLocator.Current.GetInstance<ForeignTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignTranDtlViewModel ForeignTranDtl(string pKey) {
            string _key = Func.Get_RealKey<ForeignTranDtlViewModel>(pKey);
            ForeignTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<ForeignTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ForeignTranDtlV2ViewModel ForeignTranDtlV2(string pKey) {
            string _key = Func.Get_RealKey<ForeignTranDtlV2ViewModel>(pKey);
            ForeignTranDtlV2ViewModel _vm = ServiceLocator.Current.GetInstance<ForeignTranDtlV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.ForeignRatioViewModel ForeignRatio(string pKey) {
            string _key = Func.Get_RealKey<Popup.ForeignRatioViewModel>(pKey);
            Popup.ForeignRatioViewModel _vm = ServiceLocator.Current.GetInstance<Popup.ForeignRatioViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.ForeignSettleViewModel ForeignSettle(string pKey) {
            string _key = Func.Get_RealKey<Popup.ForeignSettleViewModel>(pKey);
            Popup.ForeignSettleViewModel _vm = ServiceLocator.Current.GetInstance<Popup.ForeignSettleViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.ForeignSettleV2ViewModel ForeignSettleV2(string pKey) {
            string _key = Func.Get_RealKey<Popup.ForeignSettleV2ViewModel>(pKey);
            Popup.ForeignSettleV2ViewModel _vm = ServiceLocator.Current.GetInstance<Popup.ForeignSettleV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupForeignTranDtlViewModel PopupForeignTranDtl(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupForeignTranDtlViewModel>(pKey);
            Popup.PopupForeignTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupForeignTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.ForeignRepository>();
            SimpleIoc.Default.Unregister<ForeignTourLstViewModel>();
            SimpleIoc.Default.Unregister<ForeignTourDtlViewModel>();
            SimpleIoc.Default.Unregister<ForeignTourViewModel>();
            SimpleIoc.Default.Unregister<ForeignGameSiteLstViewModel>();
            SimpleIoc.Default.Unregister<ForeignGameSiteViewModel>();
            SimpleIoc.Default.Unregister<ForeignGameSiteDtlViewModel>();
            SimpleIoc.Default.Unregister<ForeignTranLstViewModel>();
            SimpleIoc.Default.Unregister<ForeignTranDtlViewModel>();
            SimpleIoc.Default.Unregister<ForeignTranDtlV2ViewModel>();
            SimpleIoc.Default.Unregister<Popup.ForeignRatioViewModel>();
            SimpleIoc.Default.Unregister<Popup.ForeignSettleViewModel>();
            SimpleIoc.Default.Unregister<Popup.ForeignSettleV2ViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupForeignTranDtlViewModel>();
        }
    }
}