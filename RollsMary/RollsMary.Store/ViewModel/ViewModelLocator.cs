/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Store.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;
using RollsMary.Store.ViewModel.Popup;

namespace RollsMary.Store.ViewModel {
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

            SimpleIoc.Default.Register<Service.IStoreRepository, Service.StoreRepository>();

            SimpleIoc.Default.Register<PrintPreviewCapitalTranBReceiptViewModel>();
            SimpleIoc.Default.Register<PrintPreviewCapitalTranViewModel>();
            SimpleIoc.Default.Register<PrintPreviewChipTran_JYHViewModel>();
            SimpleIoc.Default.Register<PrintPreviewChipTranCardViewModel>();
            SimpleIoc.Default.Register<PrintPreviewChipTranReceiptViewModel>();
            SimpleIoc.Default.Register<PrintPreviewChipTranViewModel>();
            SimpleIoc.Default.Register<CapitalTranBLstViewModel>();
            SimpleIoc.Default.Register<CapitalTranDtlViewModel>();
            SimpleIoc.Default.Register<CapitalTranIOURefLstViewModel>();
            SimpleIoc.Default.Register<CapitalTranLstViewModel>();
            SimpleIoc.Default.Register<ChipTranDtlViewModel>();
            SimpleIoc.Default.Register<ChipTranLstViewModel>();
            SimpleIoc.Default.Register<FinancialCentreViewModel>();
            SimpleIoc.Default.Register<FinancialCentreViewModel_DICJ>();
            SimpleIoc.Default.Register<FinancialCentreViewModel_Inactive>();
            SimpleIoc.Default.Register<MthInterWorkLstViewModel>();
            SimpleIoc.Default.Register<ChipTranWithdrawViewModel>();
            SimpleIoc.Default.Register<ChipTranConvertViewModel>();
            SimpleIoc.Default.Register<ChipTranDiscountChipExchangeViewModel>();
            SimpleIoc.Default.Register<ChipTranCurrExchangeViewModel>();
            SimpleIoc.Default.Register<GroupMarkerInfoViewModel>();
            SimpleIoc.Default.Register<ChipTranLst_DICJViewModel>();
            SimpleIoc.Default.Register<AgentProfileHoldChipTranLstViewModel>();
            SimpleIoc.Default.Register<PopupMessageConfirmCashOutViewModel>();
            SimpleIoc.Default.Register<ChipTranMTBChipExchangeViewModel>();
        }
        public static PrintPreviewCapitalTranBReceiptViewModel PrintPreviewCapitalTranBReceipt(string pKey) {
            string _key = Func.Get_RealKey<PrintPreviewCapitalTranBReceiptViewModel>(pKey);
            PrintPreviewCapitalTranBReceiptViewModel _vm = ServiceLocator.Current.GetInstance<PrintPreviewCapitalTranBReceiptViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PrintPreviewCapitalTranViewModel PrintPreviewCapitalTran(string pKey) {
            string _key = Func.Get_RealKey<PrintPreviewCapitalTranViewModel>(pKey);
            PrintPreviewCapitalTranViewModel _vm = ServiceLocator.Current.GetInstance<PrintPreviewCapitalTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PrintPreviewChipTran_JYHViewModel PrintPreviewChipTran_JYH(string pKey) {
            string _key = Func.Get_RealKey<PrintPreviewChipTran_JYHViewModel>(pKey);
            PrintPreviewChipTran_JYHViewModel _vm = ServiceLocator.Current.GetInstance<PrintPreviewChipTran_JYHViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PrintPreviewChipTranCardViewModel PrintPreviewChipTranCard(string pKey) {
            string _key = Func.Get_RealKey<PrintPreviewChipTranCardViewModel>(pKey);
            PrintPreviewChipTranCardViewModel _vm = ServiceLocator.Current.GetInstance<PrintPreviewChipTranCardViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PrintPreviewChipTranReceiptViewModel PrintPreviewChipTranReceipt(string pKey) {
            string _key = Func.Get_RealKey<PrintPreviewChipTranReceiptViewModel>(pKey);
            PrintPreviewChipTranReceiptViewModel _vm = ServiceLocator.Current.GetInstance<PrintPreviewChipTranReceiptViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PrintPreviewChipTranViewModel PrintPreviewChipTran(string pKey) {
            string _key = Func.Get_RealKey<PrintPreviewChipTranViewModel>(pKey);
            PrintPreviewChipTranViewModel _vm = ServiceLocator.Current.GetInstance<PrintPreviewChipTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CapitalTranBLstViewModel CapitalTranBLst(string pKey) {
            string _key = Func.Get_RealKey<CapitalTranBLstViewModel>(pKey);
            CapitalTranBLstViewModel _vm = ServiceLocator.Current.GetInstance<CapitalTranBLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CapitalTranDtlViewModel CapitalTranDtl(string pKey) {
            string _key = Func.Get_RealKey<CapitalTranDtlViewModel>(pKey);
            CapitalTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<CapitalTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CapitalTranIOURefLstViewModel CapitalTranIOURefLst(string pKey) {
            string _key = Func.Get_RealKey<CapitalTranIOURefLstViewModel>(pKey);
            CapitalTranIOURefLstViewModel _vm = ServiceLocator.Current.GetInstance<CapitalTranIOURefLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CapitalTranLstViewModel CapitalTranLst(string pKey) {
            string _key = Func.Get_RealKey<CapitalTranLstViewModel>(pKey);
            CapitalTranLstViewModel _vm = ServiceLocator.Current.GetInstance<CapitalTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranDtlViewModel ChipTranDtl(string pKey) {
            string _key = Func.Get_RealKey<ChipTranDtlViewModel>(pKey);
            ChipTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranLstViewModel ChipTranLst(string pKey) {
            string _key = Func.Get_RealKey<ChipTranLstViewModel>(pKey);
            ChipTranLstViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static FinancialCentreViewModel FinancialCentre(string pKey) {
            string _key = Func.Get_RealKey<FinancialCentreViewModel>(pKey);
            FinancialCentreViewModel _vm = ServiceLocator.Current.GetInstance<FinancialCentreViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static FinancialCentreViewModel_DICJ FinancialCentre_DICJ(string pKey) {
            string _key = Func.Get_RealKey<FinancialCentreViewModel_DICJ>(pKey);
            FinancialCentreViewModel_DICJ _vm = ServiceLocator.Current.GetInstance<FinancialCentreViewModel_DICJ>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static FinancialCentreViewModel_Inactive FinancialCentre_Inactive(string pKey) {
            string _key = Func.Get_RealKey<FinancialCentreViewModel_Inactive>(pKey);
            FinancialCentreViewModel_Inactive _vm = ServiceLocator.Current.GetInstance<FinancialCentreViewModel_Inactive>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MthInterWorkLstViewModel MthInterWorkLst(string pKey) {
            string _key = Func.Get_RealKey<MthInterWorkLstViewModel>(pKey);
            MthInterWorkLstViewModel _vm = ServiceLocator.Current.GetInstance<MthInterWorkLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranWithdrawViewModel ChipTranWithdraw(string pKey) {
            string _key = Func.Get_RealKey<ChipTranWithdrawViewModel>(pKey);
            ChipTranWithdrawViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranWithdrawViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranConvertViewModel ChipTranConvert(string pKey) {
            string _key = Func.Get_RealKey<ChipTranConvertViewModel>(pKey);
            ChipTranConvertViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranConvertViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranDiscountChipExchangeViewModel ChipTranDiscountChipExchange(string pKey) {
            string _key = Func.Get_RealKey<ChipTranDiscountChipExchangeViewModel>(pKey);
            ChipTranDiscountChipExchangeViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranDiscountChipExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranCurrExchangeViewModel ChipTranCurrExchange(string pKey) {
            string _key = Func.Get_RealKey<ChipTranCurrExchangeViewModel>(pKey);
            ChipTranCurrExchangeViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranCurrExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static GroupMarkerInfoViewModel GroupMarkerInfo(string pKey) {
            string _key = Func.Get_RealKey<GroupMarkerInfoViewModel>(pKey);
            GroupMarkerInfoViewModel _vm = ServiceLocator.Current.GetInstance<GroupMarkerInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranLst_DICJViewModel ChipTranLst_DICJ(string pKey) {
            string _key = Func.Get_RealKey<ChipTranLst_DICJViewModel>(pKey);
            ChipTranLst_DICJViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranLst_DICJViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentProfileHoldChipTranLstViewModel AgentProfileHoldChipTranLst(string pKey) {
            string _key = Func.Get_RealKey<AgentProfileHoldChipTranLstViewModel>(pKey);
            AgentProfileHoldChipTranLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentProfileHoldChipTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }

        public static PopupMessageConfirmCashOutViewModel PopupMessageConfirmCashOut(string pKey) {
            string _key = Func.Get_RealKey<PopupMessageConfirmCashOutViewModel>(pKey);
            PopupMessageConfirmCashOutViewModel _vm = ServiceLocator.Current.GetInstance<PopupMessageConfirmCashOutViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }
        public static ChipTranMTBChipExchangeViewModel ChipTranMTBChipExchange(string pKey) {
            string _key = Func.Get_RealKey<ChipTranMTBChipExchangeViewModel>(pKey);
            ChipTranMTBChipExchangeViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranMTBChipExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }


        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IStoreRepository>();
            SimpleIoc.Default.Unregister<PrintPreviewCapitalTranBReceiptViewModel>();
            SimpleIoc.Default.Unregister<PrintPreviewCapitalTranViewModel>();
            SimpleIoc.Default.Unregister<PrintPreviewChipTran_JYHViewModel>();
            SimpleIoc.Default.Unregister<PrintPreviewChipTranCardViewModel>();
            SimpleIoc.Default.Unregister<PrintPreviewChipTranReceiptViewModel>();
            SimpleIoc.Default.Unregister<PrintPreviewChipTranViewModel>();
            SimpleIoc.Default.Unregister<CapitalTranBLstViewModel>();
            SimpleIoc.Default.Unregister<CapitalTranDtlViewModel>();
            SimpleIoc.Default.Unregister<CapitalTranIOURefLstViewModel>();
            SimpleIoc.Default.Unregister<CapitalTranLstViewModel>();
            SimpleIoc.Default.Unregister<ChipTranDtlViewModel>();
            SimpleIoc.Default.Unregister<ChipTranLstViewModel>();
            SimpleIoc.Default.Unregister<FinancialCentreViewModel>();
            SimpleIoc.Default.Unregister<FinancialCentreViewModel_DICJ>();
            SimpleIoc.Default.Unregister<FinancialCentreViewModel_Inactive>();
            SimpleIoc.Default.Unregister<MthInterWorkLstViewModel>();
            SimpleIoc.Default.Unregister<ChipTranWithdrawViewModel>();
            SimpleIoc.Default.Unregister<ChipTranConvertViewModel>();
            SimpleIoc.Default.Unregister<ChipTranDiscountChipExchangeViewModel>();
            SimpleIoc.Default.Unregister<ChipTranCurrExchangeViewModel>();
            SimpleIoc.Default.Unregister<GroupMarkerInfoViewModel>();
            SimpleIoc.Default.Unregister<ChipTranLst_DICJViewModel>();
            SimpleIoc.Default.Unregister<AgentProfileHoldChipTranLstViewModel>();
            SimpleIoc.Default.Unregister<PopupMessageConfirmCashOutViewModel>();
            SimpleIoc.Default.Unregister<ChipTranMTBChipExchangeViewModel>();
        }
    }
}
