/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Operate.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Operate.Model;
using RollsMary.Operate.ViewModel.Popup;
using RollsMary.Share.Global;

namespace RollsMary.Operate.ViewModel {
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
                SimpleIoc.Default.Register<OpTranLogEnquiryViewModel>();
                SimpleIoc.Default.Register<OperateCompLstViewModel>();
                SimpleIoc.Default.Register<OperateCompDtlViewModel>();
                SimpleIoc.Default.Register<OperateCompShareDtlViewModel>();
                SimpleIoc.Default.Register<OperateCompCreditViewModel>();
                SimpleIoc.Default.Register<OperateCompCreditDtlViewModel>();
                SimpleIoc.Default.Register<OperateTranSMSLstViewModel>();
                SimpleIoc.Default.Register<OperateTranLstViewModel>();
                SimpleIoc.Default.Register<OperateTranDtlViewModel>();
                SimpleIoc.Default.Register<PopupOperateSettleViewModel>();
                SimpleIoc.Default.Register<PopupOpSmsDemoViewModel>();
                SimpleIoc.Default.Register<PopupOperateSettleViewModel>();
                SimpleIoc.Default.Register<PopupOperateSettleViewModel>();
                SimpleIoc.Default.Register<PopupOperateCompShareLstViewModel>();
                SimpleIoc.Default.Register<PopupRouteLstViewModel>();
                SimpleIoc.Default.Register<PopupByOperateItemViewModel>();
                SimpleIoc.Default.Register<OperateSMSEnquiryViewModel>();
                SimpleIoc.Default.Register<OperatingPlaceApprovalViewModel>();
                SimpleIoc.Default.Register<FollowStaffViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<PopupOperateFaceProcessViewModel>();
                SimpleIoc.Default.Register<PopupOperateSectionRatioViewModel>();
                SimpleIoc.Default.Register<OperateTranCustEnquiryViewModel>();
                SimpleIoc.Default.Register<OperateLocationGrpLstViewModel>();
                SimpleIoc.Default.Register<OperateLocationGrpDtlViewModel>();
                SimpleIoc.Default.Register<OperateGameSiteDtlViewModel>();
                SimpleIoc.Default.Register<OperateCustomerLstViewModel>();
                SimpleIoc.Default.Register<OperateCustomerDtlViewModel>();
                SimpleIoc.Default.Register<PopupOperateDtlSMSResendViewModel>();
                SimpleIoc.Default.Register<OperateSMSResendViewModel>();
                SimpleIoc.Default.Register<PopupOperateSMSPreviewViewModel>();
                SimpleIoc.Default.Register<PopupOperateTableHisViewModel>();
                SimpleIoc.Default.Register<OperateFollowViewModel>();
                SimpleIoc.Default.Register<PopupOperateTranFollowDtlViewModel>();
                SimpleIoc.Default.Register<PopupLocationMovementViewModel>();
                SimpleIoc.Default.Register<PopupFollowStaffViewModel>();
                SimpleIoc.Default.Register<PopupOperateTranFollowMovementViewModel>();
                SimpleIoc.Default.Register<PopupSearchUsrViewModel>();
                SimpleIoc.Default.Register<OperateFollowShiftLstViewModel>();
                SimpleIoc.Default.Register<OperateFollowShiftDtlViewModel>();
                SimpleIoc.Default.Register<OperateMasterFollowShiftLstViewModel>();
                SimpleIoc.Default.Register<OperateMasterFollowShiftDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<IDataService, DataService>();
                SimpleIoc.Default.Register<OpTranLogEnquiryViewModel>();
                SimpleIoc.Default.Register<OperateCompLstViewModel>();
                SimpleIoc.Default.Register<OperateCompDtlViewModel>();
                SimpleIoc.Default.Register<OperateCompShareDtlViewModel>();
                SimpleIoc.Default.Register<OperateCompCreditViewModel>();
                SimpleIoc.Default.Register<OperateCompCreditDtlViewModel>();
                SimpleIoc.Default.Register<OperateTranSMSLstViewModel>();
                SimpleIoc.Default.Register<OperateTranLstViewModel>();
                SimpleIoc.Default.Register<OperateTranDtlViewModel>();
                SimpleIoc.Default.Register<PopupOperateSettleViewModel>();
                SimpleIoc.Default.Register<PopupOpSmsDemoViewModel>();
                SimpleIoc.Default.Register<PopupOperateCompShareLstViewModel>();
                SimpleIoc.Default.Register<PopupRouteLstViewModel>();
                SimpleIoc.Default.Register<PopupByOperateItemViewModel>();
                SimpleIoc.Default.Register<OperateSMSEnquiryViewModel>();
                SimpleIoc.Default.Register<OperatingPlaceApprovalViewModel>();
                SimpleIoc.Default.Register<FollowStaffViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<PopupOperateFaceProcessViewModel>();
                SimpleIoc.Default.Register<PopupOperateSectionRatioViewModel>();
                SimpleIoc.Default.Register<OperateTranCustEnquiryViewModel>();
                SimpleIoc.Default.Register<OperateLocationGrpLstViewModel>();
                SimpleIoc.Default.Register<OperateLocationGrpDtlViewModel>();
                SimpleIoc.Default.Register<OperateGameSiteDtlViewModel>();
                SimpleIoc.Default.Register<OperateCustomerLstViewModel>();
                SimpleIoc.Default.Register<OperateCustomerDtlViewModel>();
                SimpleIoc.Default.Register<PopupOperateDtlSMSResendViewModel>();
                SimpleIoc.Default.Register<OperateSMSResendViewModel>();
                SimpleIoc.Default.Register<PopupOperateSMSPreviewViewModel>();
                SimpleIoc.Default.Register<PopupOperateTableHisViewModel>();
                SimpleIoc.Default.Register<OperateFollowViewModel>();
                SimpleIoc.Default.Register<PopupOperateTranFollowDtlViewModel>();
                SimpleIoc.Default.Register<PopupLocationMovementViewModel>();
                SimpleIoc.Default.Register<PopupFollowStaffViewModel>();
                SimpleIoc.Default.Register<PopupOperateTranFollowMovementViewModel>();
                SimpleIoc.Default.Register<PopupSearchUsrViewModel>();
                SimpleIoc.Default.Register<OperateFollowShiftLstViewModel>();
                SimpleIoc.Default.Register<OperateFollowShiftDtlViewModel>();
                SimpleIoc.Default.Register<OperateMasterFollowShiftLstViewModel>();
                SimpleIoc.Default.Register<OperateMasterFollowShiftDtlViewModel>();
            }
        }
        public static OpTranLogEnquiryViewModel OpTranLogEnquiry(string pKey) {
            string _key = Func.Get_RealKey<OpTranLogEnquiryViewModel>(pKey);
            OpTranLogEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<OpTranLogEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateCompLstViewModel OperateCompLst(string pKey) {
            string _key = Func.Get_RealKey<OperateCompLstViewModel>(pKey);
            OperateCompLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateCompLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateLocationGrpLstViewModel OperateLocationGrpLst(string pKey) {
            string _key = Func.Get_RealKey<OperateLocationGrpLstViewModel>(pKey);
            OperateLocationGrpLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateLocationGrpLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static OperateCompDtlViewModel OperateCompDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateCompDtlViewModel>(pKey);
            OperateCompDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateCompDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateCompShareDtlViewModel OperateCompShareDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateCompShareDtlViewModel>(pKey);
            OperateCompShareDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateCompShareDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateCompCreditViewModel OperateCompCredit(string pKey) {
            string _key = Func.Get_RealKey<OperateCompCreditViewModel>(pKey);
            OperateCompCreditViewModel _vm = ServiceLocator.Current.GetInstance<OperateCompCreditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateCompCreditDtlViewModel OperateCompCreditDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateCompCreditDtlViewModel>(pKey);
            OperateCompCreditDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateCompCreditDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateTranSMSLstViewModel OperateTranSMSLst(string pKey) {
            string _key = Func.Get_RealKey<OperateTranSMSLstViewModel>(pKey);
            OperateTranSMSLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateTranSMSLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateTranLstViewModel OperateTranLst(string pKey) {
            string _key = Func.Get_RealKey<OperateTranLstViewModel>(pKey);
            OperateTranLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateTranDtlViewModel OperateTranDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateTranDtlViewModel>(pKey);
            OperateTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateSMSEnquiryViewModel OperateSMSEnquiry(string pKey) {
            string _key = Func.Get_RealKey<OperateSMSEnquiryViewModel>(pKey);
            OperateSMSEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<OperateSMSEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupOperateSettleViewModel PopupOperateSettle(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateSettleViewModel>(pKey);
            PopupOperateSettleViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateSettleViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupOpSmsDemoViewModel PopupOpSmsDemo(string pKey) {
            string _key = Func.Get_RealKey<PopupOpSmsDemoViewModel>(pKey);
            PopupOpSmsDemoViewModel _vm = ServiceLocator.Current.GetInstance<PopupOpSmsDemoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupOperateCompShareLstViewModel PopupOperateCompShareLst(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateCompShareLstViewModel>(pKey);
            PopupOperateCompShareLstViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateCompShareLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupRouteLstViewModel PopupRouteLst(string pKey) {
            string _key = Func.Get_RealKey<PopupRouteLstViewModel>(pKey);
            PopupRouteLstViewModel _vm = ServiceLocator.Current.GetInstance<PopupRouteLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupByOperateItemViewModel PopupByOperateItem(string pKey) {
            string _key = Func.Get_RealKey<PopupByOperateItemViewModel>(pKey);
            PopupByOperateItemViewModel _vm = ServiceLocator.Current.GetInstance<PopupByOperateItemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperatingPlaceApprovalViewModel OperatingPlaceApproval(string pKey) {
            string _key = Func.Get_RealKey<OperatingPlaceApprovalViewModel>(pKey);
            OperatingPlaceApprovalViewModel _vm = ServiceLocator.Current.GetInstance<OperatingPlaceApprovalViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }
        public static FollowStaffViewModel FollowStaff(string pKey) {
            string _key = Func.Get_RealKey<FollowStaffViewModel>(pKey);
            FollowStaffViewModel _vm = ServiceLocator.Current.GetInstance<FollowStaffViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }
        public static ShiftUserLstViewModel ShiftUserLst(string pKey) {
            string _key = Func.Get_RealKey<ShiftUserLstViewModel>(pKey);
            ShiftUserLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftUserLstViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static PopupOperateFaceProcessViewModel PopupOperateFaceProcess(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateFaceProcessViewModel>(pKey);
            PopupOperateFaceProcessViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateFaceProcessViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static PopupOperateSectionRatioViewModel PopupOperateSectionRatio(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateSectionRatioViewModel>(pKey);
            PopupOperateSectionRatioViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateSectionRatioViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }
        public static OperateTranCustEnquiryViewModel OperateTranCustEnquiry(string pKey) {
            string _key = Func.Get_RealKey<OperateTranCustEnquiryViewModel>(pKey);
            OperateTranCustEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<OperateTranCustEnquiryViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }
        public static OperateLocationGrpDtlViewModel OperateLocationGrpDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateLocationGrpDtlViewModel>(pKey);
            OperateLocationGrpDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateLocationGrpDtlViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static OperateGameSiteDtlViewModel OperateGameSiteDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateGameSiteDtlViewModel>(pKey);
            OperateGameSiteDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateGameSiteDtlViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static OperateCustomerLstViewModel OperateCustomerLst(string pKey) {
            string _key = Func.Get_RealKey<OperateCustomerLstViewModel>(pKey);
            OperateCustomerLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateCustomerLstViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static OperateCustomerDtlViewModel OperateCustomerDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateCustomerDtlViewModel>(pKey);
            OperateCustomerDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateCustomerDtlViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static PopupOperateDtlSMSResendViewModel PopupOperateDtlSMSResend(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateDtlSMSResendViewModel>(pKey);
            PopupOperateDtlSMSResendViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateDtlSMSResendViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static OperateSMSResendViewModel OperateSMSResend(string pKey) {
            string _key = Func.Get_RealKey<OperateSMSResendViewModel>(pKey);
            OperateSMSResendViewModel _vm = ServiceLocator.Current.GetInstance<OperateSMSResendViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static PopupOperateSMSPreviewViewModel PopupOperateSMSPreview(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateSMSPreviewViewModel>(pKey);
            PopupOperateSMSPreviewViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateSMSPreviewViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static PopupOperateTableHisViewModel PopupOperateTableHis(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateTableHisViewModel>(pKey);
            PopupOperateTableHisViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateTableHisViewModel>(_key);
            _vm.TypeKey = _key;

            return _vm;
        }

        public static OperateFollowViewModel OperateFollow(string pKey) {
            string _key = Func.Get_RealKey<OperateFollowViewModel>(pKey);
            OperateFollowViewModel _vm = ServiceLocator.Current.GetInstance<OperateFollowViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupOperateTranFollowDtlViewModel PopupOperateTranFollowDtl(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateTranFollowDtlViewModel>(pKey);
            PopupOperateTranFollowDtlViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateTranFollowDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PopupLocationMovementViewModel PopupLocationMovement(string pKey) {
            string _key = Func.Get_RealKey<PopupLocationMovementViewModel>(pKey);
            PopupLocationMovementViewModel _vm = ServiceLocator.Current.GetInstance<PopupLocationMovementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PopupFollowStaffViewModel PopupFollowStaff(string pKey) {
            string _key = Func.Get_RealKey<PopupFollowStaffViewModel>(pKey);
            PopupFollowStaffViewModel _vm = ServiceLocator.Current.GetInstance<PopupFollowStaffViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PopupOperateTranFollowMovementViewModel PopupOperateTranFollowMovement(string pKey) {
            string _key = Func.Get_RealKey<PopupOperateTranFollowMovementViewModel>(pKey);
            PopupOperateTranFollowMovementViewModel _vm = ServiceLocator.Current.GetInstance<PopupOperateTranFollowMovementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupSearchUsrViewModel PopupSearchUsr(string pKey) {
            string _key = Func.Get_RealKey<PopupSearchUsrViewModel>(pKey);
            PopupSearchUsrViewModel _vm = ServiceLocator.Current.GetInstance<PopupSearchUsrViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static OperateFollowShiftLstViewModel OperateFollowShiftLst(string pKey) {
            string _key = Func.Get_RealKey<OperateFollowShiftLstViewModel>(pKey);
            OperateFollowShiftLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateFollowShiftLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperateFollowShiftDtlViewModel OperateFollowShiftDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateFollowShiftDtlViewModel>(pKey);
            OperateFollowShiftDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateFollowShiftDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static OperateMasterFollowShiftLstViewModel OperateMasterFollowShiftLst(string pKey) {
            string _key = Func.Get_RealKey<OperateMasterFollowShiftLstViewModel>(pKey);
            OperateMasterFollowShiftLstViewModel _vm = ServiceLocator.Current.GetInstance<OperateMasterFollowShiftLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static OperateMasterFollowShiftDtlViewModel OperateMasterFollowShiftDtl(string pKey) {
            string _key = Func.Get_RealKey<OperateMasterFollowShiftDtlViewModel>(pKey);
            OperateMasterFollowShiftDtlViewModel _vm = ServiceLocator.Current.GetInstance<OperateMasterFollowShiftDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<OpTranLogEnquiryViewModel>();
            SimpleIoc.Default.Unregister<OperateCompLstViewModel>();
            SimpleIoc.Default.Unregister<OperateCompDtlViewModel>();
            SimpleIoc.Default.Unregister<OperateCompShareDtlViewModel>();
            SimpleIoc.Default.Unregister<OperateCompCreditViewModel>();
            SimpleIoc.Default.Unregister<OperateCompCreditDtlViewModel>();
            SimpleIoc.Default.Unregister<OperateTranSMSLstViewModel>();
            SimpleIoc.Default.Unregister<OperateTranLstViewModel>();
            SimpleIoc.Default.Unregister<OperateTranDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateSettleViewModel>();
            SimpleIoc.Default.Unregister<PopupOpSmsDemoViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateCompShareLstViewModel>();
            SimpleIoc.Default.Unregister<PopupRouteLstViewModel>();
            SimpleIoc.Default.Unregister<PopupByOperateItemViewModel>();
            SimpleIoc.Default.Unregister<OperateSMSEnquiryViewModel>();
            SimpleIoc.Default.Unregister<OperatingPlaceApprovalViewModel>();
            SimpleIoc.Default.Unregister<FollowStaffViewModel>();
            SimpleIoc.Default.Unregister<ShiftUserLstViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateFaceProcessViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateSectionRatioViewModel>();
            SimpleIoc.Default.Unregister<OperateTranCustEnquiryViewModel>();
            SimpleIoc.Default.Unregister<OperateLocationGrpDtlViewModel>();
            SimpleIoc.Default.Unregister<OperateGameSiteDtlViewModel>();
            SimpleIoc.Default.Unregister<OperateCustomerLstViewModel>();
            SimpleIoc.Default.Unregister<OperateCustomerDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateDtlSMSResendViewModel>();
            SimpleIoc.Default.Unregister<OperateSMSResendViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateSMSPreviewViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateTableHisViewModel>();
            SimpleIoc.Default.Unregister<OperateFollowViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateTranFollowDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupLocationMovementViewModel>();
            SimpleIoc.Default.Unregister<PopupFollowStaffViewModel>();
            SimpleIoc.Default.Unregister<PopupOperateTranFollowMovementViewModel>();
            SimpleIoc.Default.Unregister<PopupSearchUsrViewModel>();
            SimpleIoc.Default.Unregister<OperateFollowShiftLstViewModel>();
            SimpleIoc.Default.Unregister<OperateFollowShiftDtlViewModel>();
            SimpleIoc.Default.Unregister<OperateMasterFollowShiftLstViewModel>();
            SimpleIoc.Default.Unregister<OperateMasterFollowShiftDtlViewModel>();
        }
    }
}