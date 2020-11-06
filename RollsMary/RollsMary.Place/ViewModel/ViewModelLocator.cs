/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Place.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>

  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Place.ViewModel.PopUp;
using RollsMary.Place.ViewModel.UserControls;
using RollsMary.Share.Global;

namespace RollsMary.Place.ViewModel {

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
                //Add design data later
                SimpleIoc.Default.Register<Service.IPlaceRepository, Service.PlaceRepository>();
                SimpleIoc.Default.Register<LookupCustomerViewModel>();
                SimpleIoc.Default.Register<PlaceCheckoutViewModel>();
                SimpleIoc.Default.Register<PlaceCustDtlViewModel>();
                SimpleIoc.Default.Register<PlaceIOUViewModel>();
                SimpleIoc.Default.Register<PlaceRemarkViewModel>();
                SimpleIoc.Default.Register<PlaceShiftCutViewModel>();
                SimpleIoc.Default.Register<PlaceViewModel>();
                SimpleIoc.Default.Register<TableTranDtlViewModel>();
                SimpleIoc.Default.Register<TableTranLstViewModel>();
                SimpleIoc.Default.Register<PlaceFloorPlanViewModel>();
                SimpleIoc.Default.Register<TableTranViewModel>();
                SimpleIoc.Default.Register<FinanceAppsCageViewModel>();
                SimpleIoc.Default.Register<OperatingApprovalViewModel>();
                SimpleIoc.Default.Register<PlaceNotifyApprovalViewModel>();
                SimpleIoc.Default.Register<FollowStaffViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranDtlViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranRatioLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranRatioDtlViewModel>();
                SimpleIoc.Default.Register<MDContactNotesViewModel>();
                SimpleIoc.Default.Register<CustWinLossTableStaffLstViewModel>();
                SimpleIoc.Default.Register<PopUpCustomerTravelMeetUpViewModel>();
                SimpleIoc.Default.Register<PlaceCustDtlViewModelV2>();
                SimpleIoc.Default.Register<PopUpCustomerAddTravelModel>();
                SimpleIoc.Default.Register<PlaceManagementViewModel>();
                SimpleIoc.Default.Register<PlaceV2ViewModel>();
                SimpleIoc.Default.Register<UcCaptialRollDtlViewModel>();
                SimpleIoc.Default.Register<PitCefViewModel>();
                SimpleIoc.Default.Register<CefPitRegisterViewModel>();
                SimpleIoc.Default.Register<PitSupportCefViewModel>();
                SimpleIoc.Default.Register<EditRouteMachineBettingViewModel>();
                SimpleIoc.Default.Register<EditRouteMachineBettingDtlViewModel>();
                SimpleIoc.Default.Register<CefTableFollowManagementViewModel>();
                SimpleIoc.Default.Register<PopUpGroupContactCefViewModel>();
                SimpleIoc.Default.Register<FoodCategorySettingCefViewModel>();
                SimpleIoc.Default.Register<PitInfoManagementCefViewModel>();
            } else {
                SimpleIoc.Default.Register<Service.IPlaceRepository, Service.PlaceRepository>();
                SimpleIoc.Default.Register<LookupCustomerViewModel>();
                SimpleIoc.Default.Register<PlaceCheckoutViewModel>();
                SimpleIoc.Default.Register<PlaceCustDtlViewModel>();
                SimpleIoc.Default.Register<PlaceIOUViewModel>();
                SimpleIoc.Default.Register<PlaceRemarkViewModel>();
                SimpleIoc.Default.Register<PlaceShiftCutViewModel>();
                SimpleIoc.Default.Register<PlaceViewModel>();
                SimpleIoc.Default.Register<TableTranDtlViewModel>();
                SimpleIoc.Default.Register<TableTranLstViewModel>();
                SimpleIoc.Default.Register<PlaceFloorPlanViewModel>();
                SimpleIoc.Default.Register<TableTranViewModel>();
                SimpleIoc.Default.Register<FinanceAppsCageViewModel>();
                SimpleIoc.Default.Register<OperatingApprovalViewModel>();
                SimpleIoc.Default.Register<PlaceNotifyApprovalViewModel>();
                SimpleIoc.Default.Register<FollowStaffViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranDtlViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranRatioLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossTranRatioDtlViewModel>();
                SimpleIoc.Default.Register<MDContactNotesViewModel>();
                SimpleIoc.Default.Register<CustWinLossTableStaffLstViewModel>();
                SimpleIoc.Default.Register<PopUpCustomerTravelMeetUpViewModel>();
                SimpleIoc.Default.Register<PlaceCustDtlViewModelV2>();
                SimpleIoc.Default.Register<PopUpCustomerAddTravelModel>();
                SimpleIoc.Default.Register<PlaceManagementViewModel>();
                SimpleIoc.Default.Register<PlaceV2ViewModel>();
                SimpleIoc.Default.Register<UcCaptialRollDtlViewModel>();
                SimpleIoc.Default.Register<PitCefViewModel>();
                SimpleIoc.Default.Register<CefPitRegisterViewModel>();
                SimpleIoc.Default.Register<PitSupportCefViewModel>();
                SimpleIoc.Default.Register<EditRouteMachineBettingViewModel>();
                SimpleIoc.Default.Register<EditRouteMachineBettingDtlViewModel>();
                SimpleIoc.Default.Register<CefTableFollowManagementViewModel>();
                SimpleIoc.Default.Register<PopUpGroupContactCefViewModel>();
                SimpleIoc.Default.Register<FoodCategorySettingCefViewModel>();
                SimpleIoc.Default.Register<PitInfoManagementCefViewModel>();
            }
        }

        public static LookupCustomerViewModel LookupCustomer(string pKey) {
            string _key = Func.Get_RealKey<LookupCustomerViewModel>(pKey);
            LookupCustomerViewModel _vm = ServiceLocator.Current.GetInstance<LookupCustomerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PlaceCheckoutViewModel PlaceCheckout(string pKey) {
            string _key = Func.Get_RealKey<PlaceCheckoutViewModel>(pKey);
            PlaceCheckoutViewModel _vm = ServiceLocator.Current.GetInstance<PlaceCheckoutViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PlaceCustDtlViewModel PlaceCustDtl(string pKey) {
            string _key = Func.Get_RealKey<PlaceCustDtlViewModel>(pKey);
            PlaceCustDtlViewModel _vm = ServiceLocator.Current.GetInstance<PlaceCustDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PlaceIOUViewModel PlaceIOU(string pKey) {
            string _key = Func.Get_RealKey<PlaceIOUViewModel>(pKey);
            PlaceIOUViewModel _vm = ServiceLocator.Current.GetInstance<PlaceIOUViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PlaceRemarkViewModel PlaceRemark(string pKey) {
            string _key = Func.Get_RealKey<PlaceRemarkViewModel>(pKey);
            PlaceRemarkViewModel _vm = ServiceLocator.Current.GetInstance<PlaceRemarkViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PlaceFloorPlanViewModel PlaceFloorPlan(string pKey) {
            string _key = Func.Get_RealKey<PlaceFloorPlanViewModel>(pKey);
            PlaceFloorPlanViewModel _vm = ServiceLocator.Current.GetInstance<PlaceFloorPlanViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PlaceShiftCutViewModel PlaceShiftCut(string pKey) {
            string _key = Func.Get_RealKey<PlaceShiftCutViewModel>(pKey);
            PlaceShiftCutViewModel _vm = ServiceLocator.Current.GetInstance<PlaceShiftCutViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PlaceViewModel Place(string pKey) {
            //string _key = Func.Get_RealKey<PlaceViewModel>(pKey);
            string _key = Func.Get_OrgTypeKey(typeof(PlaceViewModel));
            PlaceViewModel _vm = ServiceLocator.Current.GetInstance<PlaceViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TableTranDtlViewModel TableTranDtl(string pKey) {
            string _key = Func.Get_RealKey<TableTranDtlViewModel>(pKey);
            TableTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<TableTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TableTranLstViewModel TableTranLst(string pKey) {
            string _key = Func.Get_RealKey<TableTranLstViewModel>(pKey);
            TableTranLstViewModel _vm = ServiceLocator.Current.GetInstance<TableTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TableTranViewModel TableTran(string pKey) {
            string _key = Func.Get_RealKey<TableTranViewModel>(pKey);
            TableTranViewModel _vm = ServiceLocator.Current.GetInstance<TableTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static FinanceAppsCageViewModel FinanceAppsCage(string pKey) {
            string _key = Func.Get_RealKey<FinanceAppsCageViewModel>(pKey);
            FinanceAppsCageViewModel _vm = ServiceLocator.Current.GetInstance<FinanceAppsCageViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OperatingApprovalViewModel OperatingApproval(string pKey) {
            string _key = Func.Get_RealKey<OperatingApprovalViewModel>(pKey);
            OperatingApprovalViewModel _vm = ServiceLocator.Current.GetInstance<OperatingApprovalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PlaceNotifyApprovalViewModel PlaceNotifyApproval(string pKey) {
            string _key = Func.Get_RealKey<PlaceNotifyApprovalViewModel>(pKey);
            PlaceNotifyApprovalViewModel _vm = ServiceLocator.Current.GetInstance<PlaceNotifyApprovalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static FollowStaffViewModel FollowStaff(string pKey) {
            string _key = Func.Get_RealKey<FollowStaffViewModel>(pKey);
            FollowStaffViewModel _vm = ServiceLocator.Current.GetInstance<FollowStaffViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompWinLossTranLstViewModel CompWinLossTranLst(string pKey) {
            string _key = Func.Get_RealKey<CompWinLossTranLstViewModel>(pKey);
            CompWinLossTranLstViewModel _vm = ServiceLocator.Current.GetInstance<CompWinLossTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompWinLossTranDtlViewModel CompWinLossTranDtl(string pKey) {
            string _key = Func.Get_RealKey<CompWinLossTranDtlViewModel>(pKey);
            CompWinLossTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<CompWinLossTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ShiftUserLstViewModel ShiftUserLst(string pKey) {
            string _key = Func.Get_RealKey<ShiftUserLstViewModel>(pKey);
            ShiftUserLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftUserLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompWinLossTranRatioLstViewModel CompWinLossTranRatioLst(string pKey) {
            string _key = Func.Get_RealKey<CompWinLossTranRatioLstViewModel>(pKey);
            CompWinLossTranRatioLstViewModel _vm = ServiceLocator.Current.GetInstance<CompWinLossTranRatioLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompWinLossTranRatioDtlViewModel CompWinLossTranRatioDtl(string pKey) {
            string _key = Func.Get_RealKey<CompWinLossTranRatioDtlViewModel>(pKey);
            CompWinLossTranRatioDtlViewModel _vm = ServiceLocator.Current.GetInstance<CompWinLossTranRatioDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MDContactNotesViewModel MDContactNotes(string pKey) {
            string _key = Func.Get_RealKey<MDContactNotesViewModel>(pKey);
            MDContactNotesViewModel _vm = ServiceLocator.Current.GetInstance<MDContactNotesViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustWinLossTableStaffLstViewModel CustWinLossTableStaffLst(string pKey) {
            string _key = Func.Get_RealKey<CustWinLossTableStaffLstViewModel>(pKey);
            CustWinLossTableStaffLstViewModel _vm = ServiceLocator.Current.GetInstance<CustWinLossTableStaffLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopUpCustomerTravelMeetUpViewModel PopUpCustomerTravelMeetUp(string pKey) {
            string _key = Func.Get_RealKey<PopUpCustomerTravelMeetUpViewModel>(pKey);
            PopUpCustomerTravelMeetUpViewModel _vm = ServiceLocator.Current.GetInstance<PopUpCustomerTravelMeetUpViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PlaceManagementViewModel PlaceManagement(string pKey) {
            string _key = Func.Get_RealKey<PlaceManagementViewModel>(pKey);
            PlaceManagementViewModel _vm = ServiceLocator.Current.GetInstance<PlaceManagementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PlaceV2ViewModel PlaceV2(string pKey) {
            string _key = Func.Get_RealKey<PlaceV2ViewModel>(pKey);
            PlaceV2ViewModel _vm = ServiceLocator.Current.GetInstance<PlaceV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopUpCustomerAddTravelModel PopUpCustomerAddTravel(string pKey) {
            string _key = Func.Get_RealKey<PopUpCustomerAddTravelModel>(pKey);
            PopUpCustomerAddTravelModel _vm = ServiceLocator.Current.GetInstance<PopUpCustomerAddTravelModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UcCaptialRollDtlViewModel UcCaptialRollDtl(string pKey) {
            string _key = Func.Get_RealKey<UcCaptialRollDtlViewModel>(pKey);
            UcCaptialRollDtlViewModel _vm = ServiceLocator.Current.GetInstance<UcCaptialRollDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PlaceCustDtlViewModelV2 PlaceCustDtlV2(string pKey) {
            string _key = Func.Get_RealKey<PlaceCustDtlViewModelV2>(pKey);
            PlaceCustDtlViewModelV2 _vm = ServiceLocator.Current.GetInstance<PlaceCustDtlViewModelV2>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PitCefViewModel PitCef(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(PitCefViewModel));
            PitCefViewModel _vm = ServiceLocator.Current.GetInstance<PitCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CefPitRegisterViewModel CefPitRegister(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(CefPitRegisterViewModel));
            CefPitRegisterViewModel _vm = ServiceLocator.Current.GetInstance<CefPitRegisterViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CefTableFollowManagementViewModel CefTableFollowManagement(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(CefTableFollowManagementViewModel));
            CefTableFollowManagementViewModel _vm = ServiceLocator.Current.GetInstance<CefTableFollowManagementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PitSupportCefViewModel CefPitSupport(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(PitSupportCefViewModel));
            PitSupportCefViewModel _vm = ServiceLocator.Current.GetInstance<PitSupportCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static EditRouteMachineBettingViewModel EditRouteMachineBetting(string pKey) {
            string _key = Func.Get_RealKey<EditRouteMachineBettingViewModel>(pKey);
            EditRouteMachineBettingViewModel _vm = ServiceLocator.Current.GetInstance<EditRouteMachineBettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static EditRouteMachineBettingDtlViewModel EditRouteMachineBettingDtl(string pKey) {
            string _key = Func.Get_RealKey<EditRouteMachineBettingDtlViewModel>(pKey);
            EditRouteMachineBettingDtlViewModel _vm = ServiceLocator.Current.GetInstance<EditRouteMachineBettingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopUpGroupContactCefViewModel PopUpGroupContact(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(PopUpGroupContactCefViewModel));
            PopUpGroupContactCefViewModel _vm = ServiceLocator.Current.GetInstance<PopUpGroupContactCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static FoodCategorySettingCefViewModel FoodCategorySettingCef(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(FoodCategorySettingCefViewModel));
            FoodCategorySettingCefViewModel _vm = ServiceLocator.Current.GetInstance<FoodCategorySettingCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        
        public static PitInfoManagementCefViewModel PitInfoManagementCef(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(PitInfoManagementCefViewModel));
            PitInfoManagementCefViewModel _vm = ServiceLocator.Current.GetInstance<PitInfoManagementCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IPlaceRepository>();
            SimpleIoc.Default.Unregister<LookupCustomerViewModel>();
            SimpleIoc.Default.Unregister<PlaceCheckoutViewModel>();
            SimpleIoc.Default.Unregister<PlaceCustDtlViewModel>();
            SimpleIoc.Default.Unregister<PlaceIOUViewModel>();
            SimpleIoc.Default.Unregister<PlaceRemarkViewModel>();
            SimpleIoc.Default.Unregister<PlaceShiftCutViewModel>();
            SimpleIoc.Default.Unregister<PlaceViewModel>();
            SimpleIoc.Default.Unregister<TableTranDtlViewModel>();
            SimpleIoc.Default.Unregister<TableTranLstViewModel>();
            SimpleIoc.Default.Unregister<TableTranViewModel>();
            SimpleIoc.Default.Unregister<FinanceAppsCageViewModel>();
            SimpleIoc.Default.Unregister<OperatingApprovalViewModel>();
            SimpleIoc.Default.Unregister<PlaceNotifyApprovalViewModel>();
            SimpleIoc.Default.Unregister<FollowStaffViewModel>();
            SimpleIoc.Default.Unregister<CompWinLossTranLstViewModel>();
            SimpleIoc.Default.Unregister<CompWinLossTranDtlViewModel>();
            SimpleIoc.Default.Unregister<ShiftUserLstViewModel>();
            SimpleIoc.Default.Unregister<CompWinLossTranRatioLstViewModel>();
            SimpleIoc.Default.Unregister<CompWinLossTranRatioDtlViewModel>();
            SimpleIoc.Default.Unregister<MDContactNotesViewModel>();
            SimpleIoc.Default.Unregister<CustWinLossTableStaffLstViewModel>();
            SimpleIoc.Default.Unregister<PopUpCustomerTravelMeetUpViewModel>();
            SimpleIoc.Default.Unregister<PlaceCustDtlViewModelV2>();
            SimpleIoc.Default.Unregister<PopUpCustomerAddTravelModel>();
            SimpleIoc.Default.Unregister<PlaceManagementViewModel>();
            SimpleIoc.Default.Unregister<PlaceV2ViewModel>();
            SimpleIoc.Default.Unregister<UcCaptialRollDtlViewModel>();
            SimpleIoc.Default.Unregister<EditRouteMachineBettingViewModel>();
            SimpleIoc.Default.Unregister<EditRouteMachineBettingDtlViewModel>();
            //SimpleIoc.Default.Unregister<PitCefViewModel>();
            SimpleIoc.Default.Unregister<CefPitRegisterViewModel>();
            SimpleIoc.Default.Unregister<PitSupportCefViewModel>();
            SimpleIoc.Default.Unregister<CefTableFollowManagementViewModel>();
            SimpleIoc.Default.Unregister<PopUpGroupContactCefViewModel>();
            SimpleIoc.Default.Unregister<FoodCategorySettingCefViewModel>();
            SimpleIoc.Default.Unregister<PitInfoManagementCefViewModel>();
        }
    }
}