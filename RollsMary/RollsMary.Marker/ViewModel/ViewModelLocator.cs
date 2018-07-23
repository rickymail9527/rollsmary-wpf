/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Marker.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Marker.ViewModel {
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
                //will change to design service
                SimpleIoc.Default.Register<Marker.Service.IMarkerRepository, Marker.Service.MarkerRepository>();
                //  Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
                //SimpleIoc.Default.Register<Popup.PrintPreviewMarker_AustViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewMarker_GhenLangViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewMarkerViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewPenaltyRtnReceiptViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewSpecialMarkerViewModel>();   

                //SimpleIoc.Default.Register<CapitalDtlViewModel>();
                //SimpleIoc.Default.Register<CapitalTranWithdrawViewModel>();                
                SimpleIoc.Default.Register<CreditDtlViewModel>();
                SimpleIoc.Default.Register<CreditDtlPresetViewModel>();
                SimpleIoc.Default.Register<CreditLstViewModel>();
                SimpleIoc.Default.Register<IOUBonusLstViewModel>();
                SimpleIoc.Default.Register<MarkerDtlViewModel>();
                SimpleIoc.Default.Register<MarkerLstViewModel>();
                SimpleIoc.Default.Register<MarkerReturnDtlViewModel>();
                SimpleIoc.Default.Register<SpecialMarkerDtlViewModel>();
                SimpleIoc.Default.Register<SpecialMarkerLstViewModel>();
                SimpleIoc.Default.Register<SpecialMarkerReturnViewModel>();
                SimpleIoc.Default.Register<IOUPenaltyStatusViewModel>();
                SimpleIoc.Default.Register<MarkerDtlV2ViewModel>();
                SimpleIoc.Default.Register<MarkerRoveRefNoLstViewModel>();
                SimpleIoc.Default.Register<MarkerDtlV2_DICJViewModel>();
            } else {
                SimpleIoc.Default.Register<Marker.Service.IMarkerRepository, Marker.Service.MarkerRepository>();
                //Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
                //SimpleIoc.Default.Register<Popup.PrintPreviewMarker_AustViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewMarker_GhenLangViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewMarkerViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewPenaltyRtnReceiptViewModel>();
                //SimpleIoc.Default.Register<Popup.PrintPreviewSpecialMarkerViewModel>();

                //SimpleIoc.Default.Register<CapitalDtlViewModel>();
                //SimpleIoc.Default.Register<CapitalTranWithdrawViewModel>();
                SimpleIoc.Default.Register<CreditDtlViewModel>();
                SimpleIoc.Default.Register<CreditDtlPresetViewModel>();
                SimpleIoc.Default.Register<CreditLstViewModel>();
                SimpleIoc.Default.Register<IOUBonusLstViewModel>();
                SimpleIoc.Default.Register<MarkerDtlViewModel>();
                SimpleIoc.Default.Register<MarkerLstViewModel>();
                SimpleIoc.Default.Register<MarkerReturnDtlViewModel>();
                SimpleIoc.Default.Register<SpecialMarkerDtlViewModel>();
                SimpleIoc.Default.Register<SpecialMarkerLstViewModel>();
                SimpleIoc.Default.Register<SpecialMarkerReturnViewModel>();
                SimpleIoc.Default.Register<IOUPenaltyStatusViewModel>();
                SimpleIoc.Default.Register<MarkerDtlV2ViewModel>();
                SimpleIoc.Default.Register<MarkerRoveRefNoLstViewModel>();
                SimpleIoc.Default.Register<MarkerDtlV2_DICJViewModel>();
            }

        }

        /*
       *** Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel

        public static Popup.PrintPreviewMarker_AustViewModel PrintPreviewMarker_Aust(string pKey) {
            string _key = Func.Get_RealKey<Popup.PrintPreviewMarker_AustViewModel>(pKey);
            Popup.PrintPreviewMarker_AustViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PrintPreviewMarker_AustViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PrintPreviewMarker_GhenLangViewModel PrintPreviewMarker_GhenLang(string pKey) {
            string _key = Func.Get_RealKey<Popup.PrintPreviewMarker_GhenLangViewModel>(pKey);
            Popup.PrintPreviewMarker_GhenLangViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PrintPreviewMarker_GhenLangViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PrintPreviewMarkerViewModel PrintPreviewMarker(string pKey) {
            string _key = Func.Get_RealKey<Popup.PrintPreviewMarkerViewModel>(pKey);
            Popup.PrintPreviewMarkerViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PrintPreviewMarkerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PrintPreviewPenaltyRtnReceiptViewModel PrintPreviewPenaltyRtnReceipt(string pKey) {
            string _key = Func.Get_RealKey<Popup.PrintPreviewPenaltyRtnReceiptViewModel>(pKey);
            Popup.PrintPreviewPenaltyRtnReceiptViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PrintPreviewPenaltyRtnReceiptViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PrintPreviewSpecialMarkerViewModel PrintPreviewSpecialMarker(string pKey) {
            string _key = Func.Get_RealKey<Popup.PrintPreviewSpecialMarkerViewModel>(pKey);
            Popup.PrintPreviewSpecialMarkerViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PrintPreviewSpecialMarkerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        ***end         Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
        */
        //public static CapitalDtlViewModel CapitalDtl(string pKey) {
        //    string _key = Func.Get_RealKey<CapitalDtlViewModel>(pKey);
        //    CapitalDtlViewModel _vm = ServiceLocator.Current.GetInstance<CapitalDtlViewModel>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}

        //public static CapitalTranWithdrawViewModel CapitalTranWithdraw(string pKey) {
        //    string _key = Func.Get_RealKey<CapitalTranWithdrawViewModel>(pKey);
        //    CapitalTranWithdrawViewModel _vm = ServiceLocator.Current.GetInstance<CapitalTranWithdrawViewModel>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}
        public static CreditDtlViewModel CreditDtl(string pKey) {
            string _key = Func.Get_RealKey<CreditDtlViewModel>(pKey);
            CreditDtlViewModel _vm = ServiceLocator.Current.GetInstance<CreditDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CreditDtlPresetViewModel CreditDtlPreset(string pKey) {
            string _key = Func.Get_RealKey<CreditDtlPresetViewModel>(pKey);
            CreditDtlPresetViewModel _vm = ServiceLocator.Current.GetInstance<CreditDtlPresetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditLstViewModel CreditLst(string pKey) {
            string _key = Func.Get_RealKey<CreditLstViewModel>(pKey);
            CreditLstViewModel _vm = ServiceLocator.Current.GetInstance<CreditLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static IOUBonusLstViewModel IOUBonusLst(string pKey) {
            string _key = Func.Get_RealKey<IOUBonusLstViewModel>(pKey);
            IOUBonusLstViewModel _vm = ServiceLocator.Current.GetInstance<IOUBonusLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MarkerDtlViewModel MarkerDtl(string pKey) {
            string _key = Func.Get_RealKey<MarkerDtlViewModel>(pKey);
            MarkerDtlViewModel _vm = ServiceLocator.Current.GetInstance<MarkerDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MarkerDtlV2ViewModel MarkerDtlV2(string pKey) {
            string _key = Func.Get_RealKey<MarkerDtlV2ViewModel>(pKey);
            MarkerDtlV2ViewModel _vm = ServiceLocator.Current.GetInstance<MarkerDtlV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MarkerLstViewModel MarkerLst(string pKey) {
            string _key = Func.Get_RealKey<MarkerLstViewModel>(pKey);
            MarkerLstViewModel _vm = ServiceLocator.Current.GetInstance<MarkerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MarkerReturnDtlViewModel MarkerReturnDtl(string pKey) {
            string _key = Func.Get_RealKey<MarkerReturnDtlViewModel>(pKey);
            MarkerReturnDtlViewModel _vm = ServiceLocator.Current.GetInstance<MarkerReturnDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialMarkerDtlViewModel SpecialMarkerDtl(string pKey) {
            string _key = Func.Get_RealKey<SpecialMarkerDtlViewModel>(pKey);
            SpecialMarkerDtlViewModel _vm = ServiceLocator.Current.GetInstance<SpecialMarkerDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialMarkerLstViewModel SpecialMarkerLst(string pKey) {
            string _key = Func.Get_RealKey<SpecialMarkerLstViewModel>(pKey);
            SpecialMarkerLstViewModel _vm = ServiceLocator.Current.GetInstance<SpecialMarkerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialMarkerReturnViewModel SpecialMarkerReturn(string pKey) {
            string _key = Func.Get_RealKey<SpecialMarkerReturnViewModel>(pKey);
            SpecialMarkerReturnViewModel _vm = ServiceLocator.Current.GetInstance<SpecialMarkerReturnViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static IOUPenaltyStatusViewModel IOUPenaltyStatus(string pKey) {
            string _key = Func.Get_RealKey<IOUPenaltyStatusViewModel>(pKey);
            IOUPenaltyStatusViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltyStatusViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MarkerRoveRefNoLstViewModel MarkerRoveRefNoLst(string pKey) {
            string _key = Func.Get_RealKey<MarkerRoveRefNoLstViewModel>(pKey);
            MarkerRoveRefNoLstViewModel _vm = ServiceLocator.Current.GetInstance<MarkerRoveRefNoLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MarkerDtlV2_DICJViewModel MarkerDtlV2_DICJ(string pKey) {
            string _key = Func.Get_RealKey<MarkerDtlV2_DICJViewModel>(pKey);
            MarkerDtlV2_DICJViewModel _vm = ServiceLocator.Current.GetInstance<MarkerDtlV2_DICJViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Marker.Service.IMarkerRepository>();
            //  Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
            //SimpleIoc.Default.Unregister<Popup.PrintPreviewMarker_AustViewModel>();
            //SimpleIoc.Default.Unregister<Popup.PrintPreviewMarker_GhenLangViewModel>();
            //SimpleIoc.Default.Unregister<Popup.PrintPreviewMarkerViewModel>();
            //SimpleIoc.Default.Unregister<Popup.PrintPreviewPenaltyRtnReceiptViewModel>();
            //SimpleIoc.Default.Unregister<Popup.PrintPreviewSpecialMarkerViewModel>();

            //SimpleIoc.Default.Unregister<CapitalDtlViewModel>();
            //SimpleIoc.Default.Unregister<CapitalTranWithdrawViewModel>();
            SimpleIoc.Default.Unregister<CreditDtlViewModel>();
            SimpleIoc.Default.Unregister<CreditDtlPresetViewModel>();
            SimpleIoc.Default.Unregister<CreditLstViewModel>();
            SimpleIoc.Default.Unregister<IOUBonusLstViewModel>();
            SimpleIoc.Default.Unregister<MarkerDtlViewModel>();
            SimpleIoc.Default.Unregister<MarkerLstViewModel>();
            SimpleIoc.Default.Unregister<MarkerReturnDtlViewModel>();
            SimpleIoc.Default.Unregister<SpecialMarkerDtlViewModel>();
            SimpleIoc.Default.Unregister<SpecialMarkerLstViewModel>();
            SimpleIoc.Default.Unregister<SpecialMarkerReturnViewModel>();
            SimpleIoc.Default.Unregister<IOUPenaltyStatusViewModel>();
            SimpleIoc.Default.Unregister<MarkerDtlV2ViewModel>();
            SimpleIoc.Default.Unregister<MarkerRoveRefNoLstViewModel>();
            SimpleIoc.Default.Unregister<MarkerDtlV2_DICJViewModel>();
        }
    }
}