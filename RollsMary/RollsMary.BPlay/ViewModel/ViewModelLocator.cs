/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.BPlay.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.BPlay.ViewModel {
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
                SimpleIoc.Default.Register<Service.IBPlayRepository, Service.BPlayRepository>();
                SimpleIoc.Default.Register<BPlayLstViewModel>();
                SimpleIoc.Default.Register<BPlayDtlViewModel>();
                SimpleIoc.Default.Register<BPlaySettingViewModel>();
                SimpleIoc.Default.Register<BPlaySettleItemSetLstViewModel>();
                SimpleIoc.Default.Register<Popup.BPlayRatioViewModel>();
                SimpleIoc.Default.Register<Popup.BPlaySettleViewModel>();
                SimpleIoc.Default.Register<Popup.BPlayExchangeViewModel>();
            } else {
                SimpleIoc.Default.Register<Service.IBPlayRepository, Service.BPlayRepository>();
                SimpleIoc.Default.Register<BPlayLstViewModel>();
                SimpleIoc.Default.Register<BPlayDtlViewModel>();
                SimpleIoc.Default.Register<BPlaySettingViewModel>();
                SimpleIoc.Default.Register<BPlaySettleItemSetLstViewModel>();
                SimpleIoc.Default.Register<Popup.BPlayRatioViewModel>();
                SimpleIoc.Default.Register<Popup.BPlaySettleViewModel>();
                SimpleIoc.Default.Register<Popup.BPlayExchangeViewModel>();
            }

        }


        public static BPlayLstViewModel BPlayLst(string pKey) {
            string _key = Func.Get_RealKey<BPlayLstViewModel>(pKey);
            BPlayLstViewModel _vm = ServiceLocator.Current.GetInstance<BPlayLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BPlayDtlViewModel BPlayDtl(string pKey) {
            string _key = Func.Get_RealKey<BPlayDtlViewModel>(pKey);
            BPlayDtlViewModel _vm = ServiceLocator.Current.GetInstance<BPlayDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BPlaySettingViewModel BPlaySetting(string pKey) {
            string _key = Func.Get_RealKey<BPlaySettingViewModel>(pKey);
            BPlaySettingViewModel _vm = ServiceLocator.Current.GetInstance<BPlaySettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.BPlayRatioViewModel BPlayRatio(string pKey) {
            string _key = Func.Get_RealKey<Popup.BPlayRatioViewModel>(pKey);
            Popup.BPlayRatioViewModel _vm = ServiceLocator.Current.GetInstance<Popup.BPlayRatioViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.BPlaySettleViewModel BPlaySettle(string pKey) {
            string _key = Func.Get_RealKey<Popup.BPlaySettleViewModel>(pKey);
            Popup.BPlaySettleViewModel _vm = ServiceLocator.Current.GetInstance<Popup.BPlaySettleViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.BPlayExchangeViewModel BPlayExchange(string pKey) {
            string _key = Func.Get_RealKey<Popup.BPlayExchangeViewModel>(pKey);
            Popup.BPlayExchangeViewModel _vm = ServiceLocator.Current.GetInstance<Popup.BPlayExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BPlaySettleItemSetLstViewModel BPlaySettleItemSetLst(string pKey) {
            string _key = Func.Get_RealKey<BPlaySettleItemSetLstViewModel>(pKey);
            BPlaySettleItemSetLstViewModel _vm = ServiceLocator.Current.GetInstance<BPlaySettleItemSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IBPlayRepository>();
            SimpleIoc.Default.Unregister<BPlayLstViewModel>();
            SimpleIoc.Default.Unregister<BPlayDtlViewModel>();
            SimpleIoc.Default.Unregister<BPlaySettingViewModel>();
            SimpleIoc.Default.Unregister<Popup.BPlayRatioViewModel>();
            SimpleIoc.Default.Unregister<Popup.BPlaySettleViewModel>();
            SimpleIoc.Default.Unregister<Popup.BPlayExchangeViewModel>();
            SimpleIoc.Default.Unregister<BPlaySettleItemSetLstViewModel>();

        }

    }
}