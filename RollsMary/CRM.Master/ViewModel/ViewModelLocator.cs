using CRM.Master.Service;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Master.ViewModel {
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
                SimpleIoc.Default.Register<IMasterRepository, MasterRepository>();
                SimpleIoc.Default.Register<VoucherLstViewModel>();
                SimpleIoc.Default.Register<VoucherDtlViewModel>();
                SimpleIoc.Default.Register<ServiceCounterLstViewModel>();
                SimpleIoc.Default.Register<ServiceCounterDtlViewModel>();
                SimpleIoc.Default.Register<ServiceCounterContactDtlViewModel>();
                SimpleIoc.Default.Register<CRMLookUpLstViewModel>();
                SimpleIoc.Default.Register<CRMLookUpDtlViewModel>();
                SimpleIoc.Default.Register<ExpenseTypeLstViewModel>();
                SimpleIoc.Default.Register<ExpenseTypeDtlViewModel>();
                SimpleIoc.Default.Register<ExpenseSubTypeLstViewModel>();
                SimpleIoc.Default.Register<ExpenseSubtypeDtlViewModel>();
                SimpleIoc.Default.Register<RouteFerryLstViewModel>();
                SimpleIoc.Default.Register<RouteFerryDtlViewModel>();
                SimpleIoc.Default.Register<RouteHeliLstViewModel>();
                SimpleIoc.Default.Register<RouteHeliDtlViewModel>();
                SimpleIoc.Default.Register<DepartmentTeamLstViewModel>();
                SimpleIoc.Default.Register<DepartmentTeamDtlViewModel>();
                SimpleIoc.Default.Register<TravelAgencyLstViewModel>();
                SimpleIoc.Default.Register<TravelAgencyDtlViewModel>();
                SimpleIoc.Default.Register<TicketCollectionPointLstViewModel>();
                SimpleIoc.Default.Register<TicketCollectionPointDtlViewModel>();
                SimpleIoc.Default.Register<PersonLstViewModel>();
                SimpleIoc.Default.Register<PersonDtlViewModel>();
                SimpleIoc.Default.Register<PersonTravelDocLstViewModel>();
                SimpleIoc.Default.Register<PersonTravelDocDtlViewModel>();
                SimpleIoc.Default.Register<RouteTicketLstViewModel>();
                SimpleIoc.Default.Register<RouteTicketDtlViewModel>();
                SimpleIoc.Default.Register<AirportLstViewModel>();
                SimpleIoc.Default.Register<AirportDtlViewModel>();
                SimpleIoc.Default.Register<RelationShipDtlViewModel>();
                SimpleIoc.Default.Register<CasinoCardDtlViewModel>();
                SimpleIoc.Default.Register<PreferenceTypeDtlViewModel>();
                SimpleIoc.Default.Register<HotelSettingLstViewModel>();
                SimpleIoc.Default.Register<HotelSettingDtlViewModel>();
                SimpleIoc.Default.Register<HotelRoomNameSettingLstViewModel>();
                SimpleIoc.Default.Register<HotelRoomNameSettingDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentNameLstViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentNameDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentStrCounterDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentQuantityLstViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentQuantityDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentQtyWithDtlMappingViewModel>();
                SimpleIoc.Default.Register<RoomSellingPriceAndCostLstViewModel>();
                SimpleIoc.Default.Register<RoomSellingPriceAndCostDtlViewModel>();
                SimpleIoc.Default.Register<TaskSheetTypeLstViewModel>();
                SimpleIoc.Default.Register<TaskSheetTypeDtlViewModel>();
                SimpleIoc.Default.Register<ShowTicketLstViewModel>();
                SimpleIoc.Default.Register<ShowTicketDtlViewModel>();
                SimpleIoc.Default.Register<ShowTicketPriceDtlViewModel>();
                SimpleIoc.Default.Register<SpaSettingsLstViewModel>();
                SimpleIoc.Default.Register<SpaSettingsDtlViewModel>();
                SimpleIoc.Default.Register<ShiftLstViewModel>();
                SimpleIoc.Default.Register<ShiftDtlViewModel>();
                SimpleIoc.Default.Register<ShiftHandoverDtlViewModel>();
                SimpleIoc.Default.Register<ShiftHandoverLstViewModel>();
                SimpleIoc.Default.Register<RestaurantSettingLstViewModel>();
                SimpleIoc.Default.Register<RestaurantSettingDtlViewModel>();
                SimpleIoc.Default.Register<EventCodeLstViewModel>();
                SimpleIoc.Default.Register<EventCodeDtlViewModel>();
                SimpleIoc.Default.Register<WorkLogLstViewModel>();
                SimpleIoc.Default.Register<ServiceCounterLogBookLstViewModel>();
                SimpleIoc.Default.Register<ServiceCounterLogBookDtlViewModel>();
                SimpleIoc.Default.Register<ServiceCounterRelativeToLogDtlViewModel>();
                SimpleIoc.Default.Register<TravelPackageTypeLstViewModel>();
                SimpleIoc.Default.Register<TravelPackageTypeDtlViewModel>();
                SimpleIoc.Default.Register<EventDtlViewModel>();
                SimpleIoc.Default.Register<EventLstViewModel>();
                SimpleIoc.Default.Register<ComplaintNotificationSettingViewModel>();
            } else {
                SimpleIoc.Default.Register<IMasterRepository, MasterRepository>();
                SimpleIoc.Default.Register<VoucherLstViewModel>();
                SimpleIoc.Default.Register<VoucherDtlViewModel>();
                SimpleIoc.Default.Register<ServiceCounterLstViewModel>();
                SimpleIoc.Default.Register<ServiceCounterDtlViewModel>();
                SimpleIoc.Default.Register<ServiceCounterContactDtlViewModel>();
                SimpleIoc.Default.Register<CRMLookUpLstViewModel>();
                SimpleIoc.Default.Register<CRMLookUpDtlViewModel>();
                SimpleIoc.Default.Register<ExpenseTypeLstViewModel>();
                SimpleIoc.Default.Register<ExpenseTypeDtlViewModel>();
                SimpleIoc.Default.Register<ExpenseSubTypeLstViewModel>();
                SimpleIoc.Default.Register<ExpenseSubtypeDtlViewModel>();
                SimpleIoc.Default.Register<RouteFerryLstViewModel>();
                SimpleIoc.Default.Register<RouteFerryDtlViewModel>();
                SimpleIoc.Default.Register<RouteHeliLstViewModel>();
                SimpleIoc.Default.Register<RouteHeliDtlViewModel>();
                SimpleIoc.Default.Register<DepartmentTeamLstViewModel>();
                SimpleIoc.Default.Register<DepartmentTeamDtlViewModel>();
                SimpleIoc.Default.Register<TravelAgencyLstViewModel>();
                SimpleIoc.Default.Register<TravelAgencyDtlViewModel>();
                SimpleIoc.Default.Register<TicketCollectionPointLstViewModel>();
                SimpleIoc.Default.Register<TicketCollectionPointDtlViewModel>();
                SimpleIoc.Default.Register<PersonLstViewModel>();
                SimpleIoc.Default.Register<PersonDtlViewModel>();
                SimpleIoc.Default.Register<PersonTravelDocLstViewModel>();
                SimpleIoc.Default.Register<PersonTravelDocDtlViewModel>();
                SimpleIoc.Default.Register<RouteTicketLstViewModel>();
                SimpleIoc.Default.Register<RouteTicketDtlViewModel>();
                SimpleIoc.Default.Register<AirportLstViewModel>();
                SimpleIoc.Default.Register<AirportDtlViewModel>();
                SimpleIoc.Default.Register<RelationShipDtlViewModel>();
                SimpleIoc.Default.Register<CasinoCardDtlViewModel>();
                SimpleIoc.Default.Register<PreferenceTypeDtlViewModel>();
                SimpleIoc.Default.Register<HotelSettingLstViewModel>();
                SimpleIoc.Default.Register<HotelSettingDtlViewModel>();
                SimpleIoc.Default.Register<HotelRoomNameSettingLstViewModel>();
                SimpleIoc.Default.Register<HotelRoomNameSettingDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentNameLstViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentNameDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentStrCounterDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentQuantityLstViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentQuantityDtlViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentQtyWithDtlMappingViewModel>();
                SimpleIoc.Default.Register<RoomSellingPriceAndCostLstViewModel>();
                SimpleIoc.Default.Register<RoomSellingPriceAndCostDtlViewModel>();
                SimpleIoc.Default.Register<TaskSheetTypeLstViewModel>();
                SimpleIoc.Default.Register<TaskSheetTypeDtlViewModel>();
                SimpleIoc.Default.Register<ShowTicketLstViewModel>();
                SimpleIoc.Default.Register<ShowTicketDtlViewModel>();
                SimpleIoc.Default.Register<ShowTicketPriceDtlViewModel>();
                SimpleIoc.Default.Register<SpaSettingsLstViewModel>();
                SimpleIoc.Default.Register<SpaSettingsDtlViewModel>();
                SimpleIoc.Default.Register<ShiftLstViewModel>();
                SimpleIoc.Default.Register<ShiftDtlViewModel>();
                SimpleIoc.Default.Register<ShiftHandoverDtlViewModel>();
                SimpleIoc.Default.Register<ShiftHandoverLstViewModel>();
                SimpleIoc.Default.Register<RestaurantSettingLstViewModel>();
                SimpleIoc.Default.Register<RestaurantSettingDtlViewModel>();
                SimpleIoc.Default.Register<EventCodeLstViewModel>();
                SimpleIoc.Default.Register<EventCodeDtlViewModel>();
                SimpleIoc.Default.Register<WorkLogLstViewModel>();
                SimpleIoc.Default.Register<ServiceCounterLogBookLstViewModel>();
                SimpleIoc.Default.Register<ServiceCounterLogBookDtlViewModel>();
                SimpleIoc.Default.Register<ServiceCounterRelativeToLogDtlViewModel>();
                SimpleIoc.Default.Register<TravelPackageTypeLstViewModel>();
                SimpleIoc.Default.Register<TravelPackageTypeDtlViewModel>();
                SimpleIoc.Default.Register<EventDtlViewModel>();
                SimpleIoc.Default.Register<EventLstViewModel>();
                SimpleIoc.Default.Register<ComplaintNotificationSettingViewModel>();
            }

        }

        #region 消費券記錄管理
        internal static VoucherDtlViewModel VoucherDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<VoucherDtlViewModel>(pKey);
            VoucherDtlViewModel _vm = ServiceLocator.Current.GetInstance<VoucherDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static VoucherLstViewModel VoucherLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<VoucherLstViewModel>(pKey);
            VoucherLstViewModel _vm = ServiceLocator.Current.GetInstance<VoucherLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Service Counter
        internal static ServiceCounterDtlViewModel ServiceCounterDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ServiceCounterDtlViewModel>(pKey);
            ServiceCounterDtlViewModel _vm = ServiceLocator.Current.GetInstance<ServiceCounterDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ServiceCounterLstViewModel ServiceCounterLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ServiceCounterLstViewModel>(pKey);
            ServiceCounterLstViewModel _vm = ServiceLocator.Current.GetInstance<ServiceCounterLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ServiceCounterContactDtlViewModel ServiceCounterContactDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ServiceCounterContactDtlViewModel>(pKey);
            ServiceCounterContactDtlViewModel _vm = ServiceLocator.Current.GetInstance<ServiceCounterContactDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion


        #region HotelRoomPrice

        internal static RoomSellingPriceAndCostLstViewModel RoomSellingPriceAndCostLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomSellingPriceAndCostLstViewModel>(pKey);
            RoomSellingPriceAndCostLstViewModel _vm = ServiceLocator.Current.GetInstance<RoomSellingPriceAndCostLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RoomSellingPriceAndCostDtlViewModel RoomSellingPriceAndCostDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomSellingPriceAndCostDtlViewModel>(pKey);
            RoomSellingPriceAndCostDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoomSellingPriceAndCostDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region 工作日志
        internal static WorkLogLstViewModel WorkLogLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<WorkLogLstViewModel>(pKey);
            var vm = ServiceLocator.Current.GetInstance<WorkLogLstViewModel>(_key);
            vm.TypeKey = _key;
            return vm;
        }
        #endregion

        internal static CRMLookUpLstViewModel CRMLookUpLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<CRMLookUpLstViewModel>(pKey);
            CRMLookUpLstViewModel _vm = ServiceLocator.Current.GetInstance<CRMLookUpLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static CRMLookUpDtlViewModel CRMLookUpDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<CRMLookUpDtlViewModel>(pKey);
            CRMLookUpDtlViewModel _vm = ServiceLocator.Current.GetInstance<CRMLookUpDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static ExpenseTypeLstViewModel ExpenseTypeLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ExpenseTypeLstViewModel>(pKey);
            ExpenseTypeLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpenseTypeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static ExpenseTypeDtlViewModel ExpenseTypeDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ExpenseTypeDtlViewModel>(pKey);
            ExpenseTypeDtlViewModel _vm = ServiceLocator.Current.GetInstance<ExpenseTypeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RouteFerryLstViewModel RouteFerryLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RouteFerryLstViewModel>(pKey);
            RouteFerryLstViewModel _vm = ServiceLocator.Current.GetInstance<RouteFerryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RouteFerryDtlViewModel RouteFerryDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RouteFerryDtlViewModel>(pKey);
            RouteFerryDtlViewModel _vm = ServiceLocator.Current.GetInstance<RouteFerryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RouteHeliLstViewModel RouteHeliLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RouteHeliLstViewModel>(pKey);
            RouteHeliLstViewModel _vm = ServiceLocator.Current.GetInstance<RouteHeliLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RouteHeliDtlViewModel RouteHeliDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RouteHeliDtlViewModel>(pKey);
            RouteHeliDtlViewModel _vm = ServiceLocator.Current.GetInstance<RouteHeliDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static DepartmentTeamLstViewModel DepartmentTeamLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<DepartmentTeamLstViewModel>(pKey);
            DepartmentTeamLstViewModel _vm = ServiceLocator.Current.GetInstance<DepartmentTeamLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static DepartmentTeamDtlViewModel DepartmentTeamDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<DepartmentTeamDtlViewModel>(pKey);
            DepartmentTeamDtlViewModel _vm = ServiceLocator.Current.GetInstance<DepartmentTeamDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TravelAgencyLstViewModel TravelAgencyLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<TravelAgencyLstViewModel>(pKey);
            TravelAgencyLstViewModel _vm = ServiceLocator.Current.GetInstance<TravelAgencyLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TravelAgencyDtlViewModel TravelAgencyDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<TravelAgencyDtlViewModel>(pKey);
            TravelAgencyDtlViewModel _vm = ServiceLocator.Current.GetInstance<TravelAgencyDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TicketCollectionPointLstViewModel TicketCollectionPointLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<TicketCollectionPointLstViewModel>(pKey);
            TicketCollectionPointLstViewModel _vm = ServiceLocator.Current.GetInstance<TicketCollectionPointLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TicketCollectionPointDtlViewModel TicketCollectionPointDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<TicketCollectionPointDtlViewModel>(pKey);
            TicketCollectionPointDtlViewModel _vm = ServiceLocator.Current.GetInstance<TicketCollectionPointDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PersonLstViewModel PersonLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PersonLstViewModel>(pKey);
            PersonLstViewModel _vm = ServiceLocator.Current.GetInstance<PersonLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PersonDtlViewModel PersonDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PersonDtlViewModel>(pKey);
            PersonDtlViewModel _vm = ServiceLocator.Current.GetInstance<PersonDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PersonTravelDocLstViewModel PersonTravelDocLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PersonTravelDocLstViewModel>(pKey);
            PersonTravelDocLstViewModel _vm = ServiceLocator.Current.GetInstance<PersonTravelDocLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PersonTravelDocDtlViewModel PersonTravelDocDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PersonTravelDocDtlViewModel>(pKey);
            PersonTravelDocDtlViewModel _vm = ServiceLocator.Current.GetInstance<PersonTravelDocDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RouteTicketLstViewModel RouteTicketLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RouteTicketLstViewModel>(pKey);
            RouteTicketLstViewModel _vm = ServiceLocator.Current.GetInstance<RouteTicketLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RouteTicketDtlViewModel RouteTicketDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RouteTicketDtlViewModel>(pKey);
            RouteTicketDtlViewModel _vm = ServiceLocator.Current.GetInstance<RouteTicketDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static ExpenseSubTypeLstViewModel ExpenseSubTypeLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ExpenseSubTypeLstViewModel>(pKey);
            ExpenseSubTypeLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpenseSubTypeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static ExpenseSubtypeDtlViewModel ExpenseSubtypeDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ExpenseSubtypeDtlViewModel>(pKey);
            ExpenseSubtypeDtlViewModel _vm = ServiceLocator.Current.GetInstance<ExpenseSubtypeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #region Restaurant Setting

        internal static RestaurantSettingLstViewModel RestaurantSettingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RestaurantSettingLstViewModel>(pKey);
            RestaurantSettingLstViewModel _vm = ServiceLocator.Current.GetInstance<RestaurantSettingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RestaurantSettingDtlViewModel RestaurantSettingDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RestaurantSettingDtlViewModel>(pKey);
            RestaurantSettingDtlViewModel _vm = ServiceLocator.Current.GetInstance<RestaurantSettingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Airport

        internal static AirportLstViewModel AirportLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<AirportLstViewModel>(pKey);
            AirportLstViewModel _vm = ServiceLocator.Current.GetInstance<AirportLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static AirportDtlViewModel AirportDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<AirportDtlViewModel>(pKey);
            AirportDtlViewModel _vm = ServiceLocator.Current.GetInstance<AirportDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region  RelationShip
        internal static RelationShipDtlViewModel RelationShipDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RelationShipDtlViewModel>(pKey);
            RelationShipDtlViewModel _vm = ServiceLocator.Current.GetInstance<RelationShipDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region  CasinoCard
        internal static CasinoCardDtlViewModel CasinoCardDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<CasinoCardDtlViewModel>(pKey);
            CasinoCardDtlViewModel _vm = ServiceLocator.Current.GetInstance<CasinoCardDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Show Tickets
        internal static ShowTicketLstViewModel ShowTicketLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShowTicketLstViewModel>(pKey);
            ShowTicketLstViewModel _vm = ServiceLocator.Current.GetInstance<ShowTicketLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ShowTicketDtlViewModel ShowTicketDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShowTicketDtlViewModel>(pKey);
            ShowTicketDtlViewModel _vm = ServiceLocator.Current.GetInstance<ShowTicketDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ShowTicketPriceDtlViewModel ShowTicketPriceDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShowTicketPriceDtlViewModel>(pKey);
            ShowTicketPriceDtlViewModel _vm = ServiceLocator.Current.GetInstance<ShowTicketPriceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region  PreferenceType
        internal static PreferenceTypeDtlViewModel PreferenceTypeDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PreferenceTypeDtlViewModel>(pKey);
            PreferenceTypeDtlViewModel _vm = ServiceLocator.Current.GetInstance<PreferenceTypeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Hotel

        internal static HotelSettingLstViewModel HotelSettingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelSettingLstViewModel>(pKey);
            HotelSettingLstViewModel _vm = ServiceLocator.Current.GetInstance<HotelSettingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static HotelSettingDtlViewModel HotelSettingDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelSettingDtlViewModel>(pKey);
            HotelSettingDtlViewModel _vm = ServiceLocator.Current.GetInstance<HotelSettingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region HotelRoom

        internal static HotelRoomNameSettingLstViewModel HotelRoomNameSettingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelRoomNameSettingLstViewModel>(pKey);
            HotelRoomNameSettingLstViewModel _vm = ServiceLocator.Current.GetInstance<HotelRoomNameSettingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static HotelRoomNameSettingDtlViewModel HotelRoomNameSettingDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelRoomNameSettingDtlViewModel>(pKey);
            HotelRoomNameSettingDtlViewModel _vm = ServiceLocator.Current.GetInstance<HotelRoomNameSettingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region RoomAllotment

        internal static RoomAllotmentNameLstViewModel RoomAllotmentNameLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentNameLstViewModel>(pKey);
            RoomAllotmentNameLstViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentNameLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RoomAllotmentNameDtlViewModel RoomAllotmentNameDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentNameDtlViewModel>(pKey);
            RoomAllotmentNameDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentNameDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region RoomAllotment With Service Counter
        internal static RoomAllotmentStrCounterDtlViewModel RoomAllotmentStrCounterDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentStrCounterDtlViewModel>(pKey);
            RoomAllotmentStrCounterDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentStrCounterDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region RoomAllotmentQuantity

        internal static RoomAllotmentQuantityLstViewModel RoomAllotmentQuantityLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentQuantityLstViewModel>(pKey);
            RoomAllotmentQuantityLstViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentQuantityLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RoomAllotmentQuantityDtlViewModel RoomAllotmentQuantityDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentQuantityDtlViewModel>(pKey);
            RoomAllotmentQuantityDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentQuantityDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region RoomAllotmentQtyWithDetailMapping

        internal static RoomAllotmentQtyWithDtlMappingViewModel RoomAllotmentQtyWithDtlMappingViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentQtyWithDtlMappingViewModel>(pKey);
            RoomAllotmentQtyWithDtlMappingViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentQtyWithDtlMappingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region TaskSheetType
        internal static TaskSheetTypeLstViewModel TaskSheetTypeLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<TaskSheetTypeLstViewModel>(pKey);
            TaskSheetTypeLstViewModel _vm = ServiceLocator.Current.GetInstance<TaskSheetTypeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TaskSheetTypeDtlViewModel TaskSheetTypeDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<TaskSheetTypeDtlViewModel>(pKey);
            TaskSheetTypeDtlViewModel _vm = ServiceLocator.Current.GetInstance<TaskSheetTypeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion
        #region SpaSettings

        internal static SpaSettingsLstViewModel SpaSettingsLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<SpaSettingsLstViewModel>(pKey);
            SpaSettingsLstViewModel _vm = ServiceLocator.Current.GetInstance<SpaSettingsLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        internal static SpaSettingsDtlViewModel SpaSettingsDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<SpaSettingsDtlViewModel>(pKey);
            SpaSettingsDtlViewModel _vm = ServiceLocator.Current.GetInstance<SpaSettingsDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        #endregion


        #region Shift Setting
        internal static ShiftLstViewModel ShiftLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShiftLstViewModel>(pKey);
            ShiftLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ShiftDtlViewModel ShiftDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShiftDtlViewModel>(pKey);
            ShiftDtlViewModel _vm = ServiceLocator.Current.GetInstance<ShiftDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion
        #region Shift Handover
        internal static ShiftHandoverLstViewModel ShiftHandoverLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShiftHandoverLstViewModel>(pKey);
            ShiftHandoverLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftHandoverLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ShiftHandoverDtlViewModel ShiftHandoverDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ShiftHandoverDtlViewModel>(pKey);
            ShiftHandoverDtlViewModel _vm = ServiceLocator.Current.GetInstance<ShiftHandoverDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Event Code
        internal static EventCodeLstViewModel EventCodeLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<EventCodeLstViewModel>(pKey);
            EventCodeLstViewModel _vm = ServiceLocator.Current.GetInstance<EventCodeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static EventCodeDtlViewModel EventCodeDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<EventCodeDtlViewModel>(pKey);
            EventCodeDtlViewModel _vm = ServiceLocator.Current.GetInstance<EventCodeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region TravelPackageType
        internal static TravelPackageTypeLstViewModel TravelPackageTypeLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<TravelPackageTypeLstViewModel>(pKey);
            TravelPackageTypeLstViewModel _vm = ServiceLocator.Current.GetInstance<TravelPackageTypeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static TravelPackageTypeDtlViewModel TravelPackageTypeDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<TravelPackageTypeDtlViewModel>(pKey);
            TravelPackageTypeDtlViewModel _vm = ServiceLocator.Current.GetInstance<TravelPackageTypeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion


        #region ServiceCounterLog Setting
        internal static ServiceCounterLogBookLstViewModel ServiceCounterLogBookLstViewModelMain(string pkey) {
            string _key = Func.Get_RealKey<ServiceCounterLogBookLstViewModel>(pkey);
            ServiceCounterLogBookLstViewModel _vm = ServiceLocator.Current.GetInstance<ServiceCounterLogBookLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }

        internal static ServiceCounterLogBookDtlViewModel ServiceCounterLogBookDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ServiceCounterLogBookDtlViewModel>(pKey);
            ServiceCounterLogBookDtlViewModel _vm = ServiceLocator.Current.GetInstance<ServiceCounterLogBookDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ServiceCounterRelativeToLogDtlViewModel ServiceCounterRelativeToLogDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<ServiceCounterRelativeToLogDtlViewModel>(pKey);
            ServiceCounterRelativeToLogDtlViewModel _vm = ServiceLocator.Current.GetInstance<ServiceCounterRelativeToLogDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Event
        internal static EventLstViewModel EventLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<EventLstViewModel>(pKey);
            EventLstViewModel _vm = ServiceLocator.Current.GetInstance<EventLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static EventDtlViewModel EventDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<EventDtlViewModel>(pKey);
            EventDtlViewModel _vm = ServiceLocator.Current.GetInstance<EventDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        internal static ComplaintNotificationSettingViewModel ComplaintNotificationSettingViewMain(string pKey) {
            string _key = Func.Get_RealKey<ComplaintNotificationSettingViewModel>(pKey);
            ComplaintNotificationSettingViewModel _vm = ServiceLocator.Current.GetInstance<ComplaintNotificationSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IMasterRepository>();
            SimpleIoc.Default.Unregister<VoucherLstViewModel>();
            SimpleIoc.Default.Unregister<VoucherDtlViewModel>();
            SimpleIoc.Default.Unregister<ServiceCounterLstViewModel>();
            SimpleIoc.Default.Unregister<ServiceCounterDtlViewModel>();
            SimpleIoc.Default.Unregister<ServiceCounterContactDtlViewModel>();
            SimpleIoc.Default.Unregister<CRMLookUpLstViewModel>();
            SimpleIoc.Default.Unregister<CRMLookUpDtlViewModel>();
            SimpleIoc.Default.Unregister<ExpenseTypeLstViewModel>();
            SimpleIoc.Default.Unregister<ExpenseTypeDtlViewModel>();
            SimpleIoc.Default.Unregister<ExpenseSubtypeDtlViewModel>();
            SimpleIoc.Default.Unregister<ExpenseSubTypeLstViewModel>();
            SimpleIoc.Default.Unregister<RouteFerryLstViewModel>();
            SimpleIoc.Default.Unregister<RouteFerryDtlViewModel>();
            SimpleIoc.Default.Unregister<DepartmentTeamLstViewModel>();
            SimpleIoc.Default.Unregister<DepartmentTeamDtlViewModel>();
            SimpleIoc.Default.Unregister<TravelAgencyLstViewModel>();
            SimpleIoc.Default.Unregister<TravelAgencyDtlViewModel>();
            SimpleIoc.Default.Unregister<TicketCollectionPointLstViewModel>();
            SimpleIoc.Default.Unregister<TicketCollectionPointDtlViewModel>();
            SimpleIoc.Default.Unregister<PersonLstViewModel>();
            SimpleIoc.Default.Unregister<PersonDtlViewModel>();
            SimpleIoc.Default.Unregister<PersonTravelDocLstViewModel>();
            SimpleIoc.Default.Unregister<PersonTravelDocDtlViewModel>();
            SimpleIoc.Default.Unregister<RouteTicketLstViewModel>();
            SimpleIoc.Default.Unregister<RouteTicketDtlViewModel>();
            SimpleIoc.Default.Unregister<RouteHeliLstViewModel>();
            SimpleIoc.Default.Unregister<RouteHeliDtlViewModel>();
            SimpleIoc.Default.Unregister<AirportLstViewModel>();
            SimpleIoc.Default.Unregister<AirportDtlViewModel>();
            SimpleIoc.Default.Unregister<RelationShipDtlViewModel>();
            SimpleIoc.Default.Unregister<CasinoCardDtlViewModel>();
            SimpleIoc.Default.Unregister<PreferenceTypeDtlViewModel>();
            SimpleIoc.Default.Unregister<HotelSettingLstViewModel>();
            SimpleIoc.Default.Unregister<HotelSettingDtlViewModel>();
            SimpleIoc.Default.Unregister<HotelRoomNameSettingLstViewModel>();
            SimpleIoc.Default.Unregister<HotelRoomNameSettingDtlViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentNameLstViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentNameDtlViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentStrCounterDtlViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentQuantityLstViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentQuantityDtlViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentQtyWithDtlMappingViewModel>();
            SimpleIoc.Default.Unregister<RoomSellingPriceAndCostLstViewModel>();
            SimpleIoc.Default.Unregister<RoomSellingPriceAndCostDtlViewModel>();
            SimpleIoc.Default.Unregister<TaskSheetTypeLstViewModel>();
            SimpleIoc.Default.Unregister<TaskSheetTypeDtlViewModel>();
            SimpleIoc.Default.Unregister<ShowTicketLstViewModel>();
            SimpleIoc.Default.Unregister<ShowTicketDtlViewModel>();
            SimpleIoc.Default.Unregister<ShowTicketPriceDtlViewModel>();
            SimpleIoc.Default.Unregister<SpaSettingsLstViewModel>();
            SimpleIoc.Default.Unregister<SpaSettingsDtlViewModel>();
            SimpleIoc.Default.Unregister<ShiftLstViewModel>();
            SimpleIoc.Default.Unregister<ShiftDtlViewModel>();
            SimpleIoc.Default.Unregister<ShiftHandoverDtlViewModel>();
            SimpleIoc.Default.Unregister<ShiftHandoverLstViewModel>();
            SimpleIoc.Default.Unregister<RestaurantSettingLstViewModel>();
            SimpleIoc.Default.Unregister<RestaurantSettingDtlViewModel>();
            SimpleIoc.Default.Unregister<EventCodeLstViewModel>();
            SimpleIoc.Default.Unregister<EventCodeDtlViewModel>();
            SimpleIoc.Default.Unregister<ServiceCounterLogBookLstViewModel>();
            SimpleIoc.Default.Unregister<ServiceCounterLogBookDtlViewModel>();
            SimpleIoc.Default.Unregister<ServiceCounterRelativeToLogDtlViewModel>();
            SimpleIoc.Default.Unregister<TravelPackageTypeLstViewModel>();
            SimpleIoc.Default.Unregister<TravelPackageTypeDtlViewModel>();
            SimpleIoc.Default.Unregister<EventDtlViewModel>();
            SimpleIoc.Default.Unregister<EventLstViewModel>();
            SimpleIoc.Default.Unregister<ComplaintNotificationSettingViewModel>();
        }
    }
}
