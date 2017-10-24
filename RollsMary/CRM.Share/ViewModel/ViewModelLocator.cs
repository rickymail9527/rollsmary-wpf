using CRM.Share.Service;
using CRM.Share.ViewModel.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Share.ViewModel {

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
                SimpleIoc.Default.Register<IShareRepository, ShareRepository>();
                SimpleIoc.Default.Register<eVoucherLstViewModel>();
                SimpleIoc.Default.Register<ucAdditionalExpensesDtlViewModel>();
                SimpleIoc.Default.Register<UcTaskSheetLstViewModel>();
                SimpleIoc.Default.Register<TaskSheetDtlViewModel>();
                SimpleIoc.Default.Register<PopupUploadFileViewModel>();
                SimpleIoc.Default.Register<PopupTaskSheetViewModel>();
                SimpleIoc.Default.Register<PopupCRMSMSPreviewViewModel>();
                SimpleIoc.Default.Register<UnqualifiedLstViewModel>();
                SimpleIoc.Default.Register<UnqualifiedDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<IShareRepository, ShareRepository>();
                SimpleIoc.Default.Register<eVoucherLstViewModel>();
                SimpleIoc.Default.Register<ucAdditionalExpensesDtlViewModel>();
                SimpleIoc.Default.Register<UcTaskSheetLstViewModel>();
                SimpleIoc.Default.Register<TaskSheetDtlViewModel>();
                SimpleIoc.Default.Register<PopupUploadFileViewModel>();
                SimpleIoc.Default.Register<PopupTaskSheetViewModel>();
                SimpleIoc.Default.Register<PopupCRMSMSPreviewViewModel>();
                SimpleIoc.Default.Register<UnqualifiedLstViewModel>();
                SimpleIoc.Default.Register<UnqualifiedDtlViewModel>();
            }
        }

        #region Voucher List

        internal static eVoucherLstViewModel eVoucherLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<eVoucherLstViewModel>(pKey);
            eVoucherLstViewModel _vm = ServiceLocator.Current.GetInstance<eVoucherLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion Voucher List

        #region ucAdditionalExpensesDtlView

        internal static ucAdditionalExpensesDtlViewModel ucAdditionalExpensesDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ucAdditionalExpensesDtlViewModel>(pKey);
            ucAdditionalExpensesDtlViewModel _vm = ServiceLocator.Current.GetInstance<ucAdditionalExpensesDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion ucAdditionalExpensesDtlView

        #region UC Task Sheet

        internal static UcTaskSheetLstViewModel UcTaskSheetLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<UcTaskSheetLstViewModel>(pKey);
            UcTaskSheetLstViewModel _vm = ServiceLocator.Current.GetInstance<UcTaskSheetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TaskSheetDtlViewModel TaskSheetDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<TaskSheetDtlViewModel>(pKey);
            TaskSheetDtlViewModel _vm = ServiceLocator.Current.GetInstance<TaskSheetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PopupTaskSheetViewModel PopupTaskSheetViewMain(string pKey) {
            string _key = Func.Get_RealKey<PopupTaskSheetViewModel>(pKey);
            PopupTaskSheetViewModel _vm = ServiceLocator.Current.GetInstance<PopupTaskSheetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PopupCRMSMSPreviewViewModel PopupCRMSMSPreviewViewMain(string pKey) {
            string _key = Func.Get_RealKey<PopupCRMSMSPreviewViewModel>(pKey);
            PopupCRMSMSPreviewViewModel _vm = ServiceLocator.Current.GetInstance<PopupCRMSMSPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion UC Task Sheet

        #region Document

        public static Popup.PopupUploadFileViewModel PopupUploadFile(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupUploadFileViewModel>(pKey);
            Popup.PopupUploadFileViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupUploadFileViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion Document

        #region 不達標管理

        internal static UnqualifiedLstViewModel UnqualifiedLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<UnqualifiedLstViewModel>(pKey);
            UnqualifiedLstViewModel _vm = ServiceLocator.Current.GetInstance<UnqualifiedLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static UnqualifiedDtlViewModel UnqualifiedDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<UnqualifiedDtlViewModel>(pKey);
            UnqualifiedDtlViewModel _vm = ServiceLocator.Current.GetInstance<UnqualifiedDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion 不達標管理

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IShareRepository>();
            SimpleIoc.Default.Unregister<ucAdditionalExpensesDtlViewModel>();
            SimpleIoc.Default.Unregister<eVoucherLstViewModel>();
            SimpleIoc.Default.Unregister<UcTaskSheetLstViewModel>();
            SimpleIoc.Default.Unregister<TaskSheetDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupUploadFileViewModel>();
            SimpleIoc.Default.Unregister<PopupTaskSheetViewModel>();
            SimpleIoc.Default.Unregister<PopupCRMSMSPreviewViewModel>();
            SimpleIoc.Default.Unregister<UnqualifiedLstViewModel>();
        }
    }
}