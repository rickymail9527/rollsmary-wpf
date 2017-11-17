using CRM.Booking.Service;
using CRM.Booking.ViewModel.UserControls;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Booking.ViewModel {
    ///// <summary>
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
                SimpleIoc.Default.Register<IBookingRepository, BookingRepository>();
                SimpleIoc.Default.Register<FerryTicketsAllotmentViewModel>();
                SimpleIoc.Default.Register<FerryTicketsAllotmentDtlViewModel>();
                SimpleIoc.Default.Register<FerryTicketPriceLstViewModel>();
                SimpleIoc.Default.Register<FerryTicketPriceDtlViewModel>();
                SimpleIoc.Default.Register<BookingFerryLstViewModel>();
                SimpleIoc.Default.Register<BookingFerryDtlViewModel>();
                SimpleIoc.Default.Register<BookingFerryTicketsAllotmentViewModel>();
                SimpleIoc.Default.Register<UpdateFerryHelicopterTicketsCostLstViewModel>();
                SimpleIoc.Default.Register<UpdateFerryHelicopterTicketsCostDtlViewModel>();
                SimpleIoc.Default.Register<AirTicketPassengerInfoLstViewModel>();
                SimpleIoc.Default.Register<BookingShowTicketLstViewModel>();
                SimpleIoc.Default.Register<BookingShowTicketInfoDtlViewModel>();
                SimpleIoc.Default.Register<BookingHeliLstViewModel>();
                SimpleIoc.Default.Register<PrivatePlaneTicketBookingLstViewModel>();
                SimpleIoc.Default.Register<BookingAirTicketLstViewModel>();
                SimpleIoc.Default.Register<BookingAirTicketDtlViewModel>();
                SimpleIoc.Default.Register<BookingHeliDtlViewModel>();
                SimpleIoc.Default.Register<BookingPrivatePlaneDtlViewModel>();
                //SimpleIoc.Default.Register<AdditionalExpenesDtlViewModel>();                
                SimpleIoc.Default.Register<HotelAllotmentDailyRecordLstViewModel>();
                SimpleIoc.Default.Register<HotelAllotmentDailyRecordDtlViewModel>();
                SimpleIoc.Default.Register<HotelBookingRequestLstViewModel>();
                SimpleIoc.Default.Register<HotelBookingRequestDtlViewModel>();
                SimpleIoc.Default.Register<HotelBookingRequestAssignViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentDailyRecordLstViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentDailyRecordDtlViewModel>();
                SimpleIoc.Default.Register<HotelBookingDtlViewModel>();
                SimpleIoc.Default.Register<HotelDailyCheckInRecordLstViewModel>();
                SimpleIoc.Default.Register<HotelDailyCheckInRecordDtlViewModel>();
                SimpleIoc.Default.Register<RoomBookingDtlViewModel>();
                SimpleIoc.Default.Register<TravelAgencyInvoiceDtlViewModel>();
                SimpleIoc.Default.Register<TravelAgencyInvoiceLstViewModel>();
                SimpleIoc.Default.Register<ChangeCheckinDateDtlViewModel>();
                SimpleIoc.Default.Register<ChangeCheckInDateLstViewModel>();
                SimpleIoc.Default.Register<AdditionalExpensesLstViewModel>();
                SimpleIoc.Default.Register<AdditionalExpenesInfoDtlViewModel>();
                SimpleIoc.Default.Register<PrivatePlaneAdditionalExpensesDtlViewModel>();
                SimpleIoc.Default.Register<BookingCheckInLstViewModel>();
                SimpleIoc.Default.Register<BookingCheckInDtlViewModel>();
                SimpleIoc.Default.Register<BookingCheckInPassengerLstViewModel>();
                SimpleIoc.Default.Register<HotelBookingLstViewModel>();
                SimpleIoc.Default.Register<RoomBookingLstViewModel>();
                SimpleIoc.Default.Register<BookingTravelPackageLstViewModel>();
                SimpleIoc.Default.Register<BookingRestaurantLstViewModel>();
                SimpleIoc.Default.Register<BookingRestaurantDtlViewModel>();
                SimpleIoc.Default.Register<BookingTravelPackageDtlViewModel>();
                SimpleIoc.Default.Register<BookingVisaApplicationLstViewModel>();
                SimpleIoc.Default.Register<BookingVisaApplicationDtlViewModel>();
                SimpleIoc.Default.Register<TourGuideLstViewModel>();
                SimpleIoc.Default.Register<TourGuideDtlViewModel>();
                SimpleIoc.Default.Register<PickupServiceLstViewModel>();
                SimpleIoc.Default.Register<PickupServiceDtlViewModel>();
                SimpleIoc.Default.Register<LeadingServiceLstViewModel>();
                SimpleIoc.Default.Register<LeadingServiceDtlViewModel>();
                SimpleIoc.Default.Register<UcAirTicketRouteDtlViewModel>();
                SimpleIoc.Default.Register<UcPassengerInfoViewModel>();
                SimpleIoc.Default.Register<PersonTravelDocDtlViewModel>();
                SimpleIoc.Default.Register<UcPassengerInfoLstViewModel>();
                SimpleIoc.Default.Register<CashTransferLstViewModel>();
                SimpleIoc.Default.Register<CashTransferDtlViewModel>();
                SimpleIoc.Default.Register<UcCashTransferViewModel>();
                SimpleIoc.Default.Register<UcRelatedCashTransferViewModel>();
                SimpleIoc.Default.Register<ucAdditionalExpensesDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<IBookingRepository, BookingRepository>();
                SimpleIoc.Default.Register<FerryTicketsAllotmentViewModel>();
                SimpleIoc.Default.Register<FerryTicketsAllotmentDtlViewModel>();
                SimpleIoc.Default.Register<BookingFerryLstViewModel>();
                SimpleIoc.Default.Register<BookingFerryDtlViewModel>();
                SimpleIoc.Default.Register<BookingFerryTicketsAllotmentViewModel>();
                SimpleIoc.Default.Register<FerryTicketPriceLstViewModel>();
                SimpleIoc.Default.Register<FerryTicketPriceDtlViewModel>();
                SimpleIoc.Default.Register<UpdateFerryHelicopterTicketsCostLstViewModel>();
                SimpleIoc.Default.Register<UpdateFerryHelicopterTicketsCostDtlViewModel>();
                SimpleIoc.Default.Register<AirTicketPassengerInfoLstViewModel>();
                SimpleIoc.Default.Register<BookingShowTicketLstViewModel>();
                SimpleIoc.Default.Register<BookingShowTicketInfoDtlViewModel>();
                SimpleIoc.Default.Register<BookingHeliLstViewModel>();
                SimpleIoc.Default.Register<PrivatePlaneTicketBookingLstViewModel>();
                SimpleIoc.Default.Register<BookingAirTicketLstViewModel>();
                SimpleIoc.Default.Register<BookingAirTicketDtlViewModel>();
                SimpleIoc.Default.Register<BookingHeliDtlViewModel>();
                SimpleIoc.Default.Register<BookingPrivatePlaneDtlViewModel>();
                //SimpleIoc.Default.Register<AdditionalExpenesDtlViewModel>();                
                SimpleIoc.Default.Register<HotelAllotmentDailyRecordLstViewModel>();
                SimpleIoc.Default.Register<HotelAllotmentDailyRecordDtlViewModel>();
                SimpleIoc.Default.Register<HotelBookingRequestLstViewModel>();
                SimpleIoc.Default.Register<HotelBookingRequestDtlViewModel>();
                SimpleIoc.Default.Register<HotelBookingRequestAssignViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentDailyRecordLstViewModel>();
                SimpleIoc.Default.Register<RoomAllotmentDailyRecordDtlViewModel>();
                SimpleIoc.Default.Register<HotelBookingDtlViewModel>();
                SimpleIoc.Default.Register<HotelDailyCheckInRecordLstViewModel>();
                SimpleIoc.Default.Register<HotelDailyCheckInRecordDtlViewModel>();
                SimpleIoc.Default.Register<RoomBookingDtlViewModel>();
                SimpleIoc.Default.Register<TravelAgencyInvoiceDtlViewModel>();
                SimpleIoc.Default.Register<TravelAgencyInvoiceLstViewModel>();
                SimpleIoc.Default.Register<ChangeCheckinDateDtlViewModel>();
                SimpleIoc.Default.Register<ChangeCheckInDateLstViewModel>();
                SimpleIoc.Default.Register<AdditionalExpensesLstViewModel>();
                SimpleIoc.Default.Register<AdditionalExpenesInfoDtlViewModel>();
                SimpleIoc.Default.Register<PrivatePlaneAdditionalExpensesDtlViewModel>();
                SimpleIoc.Default.Register<BookingCheckInLstViewModel>();
                SimpleIoc.Default.Register<BookingCheckInDtlViewModel>();
                SimpleIoc.Default.Register<BookingCheckInPassengerLstViewModel>();
                SimpleIoc.Default.Register<HotelBookingLstViewModel>();
                SimpleIoc.Default.Register<RoomBookingLstViewModel>();
                SimpleIoc.Default.Register<BookingTravelPackageLstViewModel>();
                SimpleIoc.Default.Register<BookingRestaurantLstViewModel>();
                SimpleIoc.Default.Register<BookingRestaurantDtlViewModel>();
                SimpleIoc.Default.Register<BookingTravelPackageDtlViewModel>();
                SimpleIoc.Default.Register<BookingVisaApplicationLstViewModel>();
                SimpleIoc.Default.Register<BookingVisaApplicationDtlViewModel>();
                SimpleIoc.Default.Register<TourGuideLstViewModel>();
                SimpleIoc.Default.Register<TourGuideDtlViewModel>();
                SimpleIoc.Default.Register<PickupServiceLstViewModel>();
                SimpleIoc.Default.Register<PickupServiceDtlViewModel>();
                SimpleIoc.Default.Register<LeadingServiceLstViewModel>();
                SimpleIoc.Default.Register<LeadingServiceDtlViewModel>();
                SimpleIoc.Default.Register<UcAirTicketRouteDtlViewModel>();
                SimpleIoc.Default.Register<UcPassengerInfoViewModel>();
                SimpleIoc.Default.Register<PersonTravelDocDtlViewModel>();
                SimpleIoc.Default.Register<UcPassengerInfoLstViewModel>();
                SimpleIoc.Default.Register<CashTransferLstViewModel>();
                SimpleIoc.Default.Register<CashTransferDtlViewModel>();
                SimpleIoc.Default.Register<UcCashTransferViewModel>();
                SimpleIoc.Default.Register<UcRelatedCashTransferViewModel>();
                SimpleIoc.Default.Register<ucAdditionalExpensesDtlViewModel>();
            }

        }

        #region AllotmentsofFerryRecord
        internal static FerryTicketsAllotmentViewModel FerryTicketsAllotmentViewMain(string pKey) {
            string _key = Func.Get_RealKey<FerryTicketsAllotmentViewModel>(pKey);
            FerryTicketsAllotmentViewModel _vm = ServiceLocator.Current.GetInstance<FerryTicketsAllotmentViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static FerryTicketsAllotmentDtlViewModel FerryTicketsAllotmentDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<FerryTicketsAllotmentDtlViewModel>(pKey);
            FerryTicketsAllotmentDtlViewModel _vm = ServiceLocator.Current.GetInstance<FerryTicketsAllotmentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region BookingFerry
        internal static BookingFerryLstViewModel BookingFerryLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingFerryLstViewModel>(pKey);
            BookingFerryLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingFerryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static BookingFerryDtlViewModel BookingFerryDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingFerryDtlViewModel>(pKey);
            BookingFerryDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingFerryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static BookingFerryTicketsAllotmentViewModel BookingFerryTicketsAllotmentViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingFerryTicketsAllotmentViewModel>(pKey);
            BookingFerryTicketsAllotmentViewModel _vm = ServiceLocator.Current.GetInstance<BookingFerryTicketsAllotmentViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Booking Heli

        internal static BookingHeliDtlViewModel BookingHeliDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingHeliDtlViewModel>(pKey);
            BookingHeliDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingHeliDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Restaurant

        internal static BookingRestaurantLstViewModel BookingRestaurantLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingRestaurantLstViewModel>(pKey);
            BookingRestaurantLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingRestaurantLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static BookingRestaurantDtlViewModel BookingRestaurantDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingRestaurantDtlViewModel>(pKey);
            BookingRestaurantDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingRestaurantDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Booking Private Plane

        internal static BookingCheckInLstViewModel BookingCheckInLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingCheckInLstViewModel>(pKey);
            BookingCheckInLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingCheckInLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static BookingCheckInDtlViewModel BookingCheckInDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingCheckInDtlViewModel>(pKey);
            BookingCheckInDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingCheckInDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static BookingPrivatePlaneDtlViewModel BookingPrivatePlaneDtlViewModel(string pKey) {
            string _key = Func.Get_RealKey<BookingPrivatePlaneDtlViewModel>(pKey);
            BookingPrivatePlaneDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingPrivatePlaneDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PrivatePlaneAdditionalExpensesDtlViewModel PrivatePlaneAdditionalExpensesDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PrivatePlaneAdditionalExpensesDtlViewModel>(pKey);
            PrivatePlaneAdditionalExpensesDtlViewModel _vm = ServiceLocator.Current.GetInstance<PrivatePlaneAdditionalExpensesDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region TicketPricing
        internal static FerryTicketPriceLstViewModel FerryTicketPriceLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<FerryTicketPriceLstViewModel>(pKey);
            FerryTicketPriceLstViewModel _vm = ServiceLocator.Current.GetInstance<FerryTicketPriceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static FerryTicketPriceDtlViewModel FerryTicketPriceDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<FerryTicketPriceDtlViewModel>(pKey);
            FerryTicketPriceDtlViewModel _vm = ServiceLocator.Current.GetInstance<FerryTicketPriceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region UpdateFerryHelicopterTicketsCost
        internal static UpdateFerryHelicopterTicketsCostLstViewModel UpdateFerryHelicopterTicketsCostLstViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<UpdateFerryHelicopterTicketsCostLstViewModel>(pKey);
            UpdateFerryHelicopterTicketsCostLstViewModel _vm = ServiceLocator.Current.GetInstance<UpdateFerryHelicopterTicketsCostLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static UpdateFerryHelicopterTicketsCostDtlViewModel UpdateFerryHelicopterTicketsCostDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<UpdateFerryHelicopterTicketsCostDtlViewModel>(pKey);
            UpdateFerryHelicopterTicketsCostDtlViewModel _vm = ServiceLocator.Current.GetInstance<UpdateFerryHelicopterTicketsCostDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region AirTicketPassengerInfo
        internal static AirTicketPassengerInfoLstViewModel AirTicketPassengerInfoLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<AirTicketPassengerInfoLstViewModel>(pKey);
            AirTicketPassengerInfoLstViewModel _vm = ServiceLocator.Current.GetInstance<AirTicketPassengerInfoLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion


        #region BookingShowTicketLst

        internal static BookingShowTicketLstViewModel BookingShowTicketInfoLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingShowTicketLstViewModel>(pKey);
            BookingShowTicketLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingShowTicketLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region BookingShowTicketInfo

        internal static BookingShowTicketInfoDtlViewModel BookingShowTicketInfoDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingShowTicketInfoDtlViewModel>(pKey);
            BookingShowTicketInfoDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingShowTicketInfoDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion      


        #region BookingHeli
        internal static BookingHeliLstViewModel BookingHeliLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingHeliLstViewModel>(pKey);
            BookingHeliLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingHeliLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion
        #region BookingPrivatePlane
        internal static PrivatePlaneTicketBookingLstViewModel PrivatePlaneTicketBookingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PrivatePlaneTicketBookingLstViewModel>(pKey);
            PrivatePlaneTicketBookingLstViewModel _vm = ServiceLocator.Current.GetInstance<PrivatePlaneTicketBookingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Additional Expenses
        //internal static AdditionalExpenesDtlViewModel AdditionalExpensesDtlViewMain(string pKey) {
        //    string _key = Func.Get_RealKey<AdditionalExpenesDtlViewModel>(pKey);
        //    AdditionalExpenesDtlViewModel _vm = ServiceLocator.Current.GetInstance<AdditionalExpenesDtlViewModel>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}        

        internal static AdditionalExpensesLstViewModel AdditionalExpensesLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<AdditionalExpensesLstViewModel>(pKey);
            AdditionalExpensesLstViewModel _vm = ServiceLocator.Current.GetInstance<AdditionalExpensesLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static AdditionalExpenesInfoDtlViewModel AdditionalExpensesInfoDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<AdditionalExpenesInfoDtlViewModel>(pKey);
            AdditionalExpenesInfoDtlViewModel _vm = ServiceLocator.Current.GetInstance<AdditionalExpenesInfoDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static ucAdditionalExpensesDtlViewModel ucAdditionalExpensesDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ucAdditionalExpensesDtlViewModel>(pKey);
            ucAdditionalExpensesDtlViewModel _vm = ServiceLocator.Current.GetInstance<ucAdditionalExpensesDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region BookingAirTicket
        internal static BookingAirTicketLstViewModel BookingAirTicketLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingAirTicketLstViewModel>(pKey);
            BookingAirTicketLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingAirTicketLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static BookingAirTicketDtlViewModel BookingAirTicketDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingAirTicketDtlViewModel>(pKey);
            BookingAirTicketDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingAirTicketDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Travel Package
        internal static BookingTravelPackageLstViewModel BookingTravelPackageLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingTravelPackageLstViewModel>(pKey);
            BookingTravelPackageLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingTravelPackageLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region BookingVisaApplication

        internal static BookingVisaApplicationDtlViewModel BookingVisaApplicationDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingVisaApplicationDtlViewModel>(pKey);
            BookingVisaApplicationDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingVisaApplicationDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static BookingVisaApplicationLstViewModel BookingVisaApplicationLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingVisaApplicationLstViewModel>(pKey);
            BookingVisaApplicationLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingVisaApplicationLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion      

        #region Hotel Request
        internal static HotelBookingRequestLstViewModel HotelBookingRequestLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelBookingRequestLstViewModel>(pKey);
            HotelBookingRequestLstViewModel _vm = ServiceLocator.Current.GetInstance<HotelBookingRequestLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static HotelBookingRequestDtlViewModel HotelBookingRequestDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelBookingRequestDtlViewModel>(pKey);
            HotelBookingRequestDtlViewModel _vm = ServiceLocator.Current.GetInstance<HotelBookingRequestDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static HotelBookingRequestAssignViewModel HotelBookingRequestAssignViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelBookingRequestAssignViewModel>(pKey);
            HotelBookingRequestAssignViewModel _vm = ServiceLocator.Current.GetInstance<HotelBookingRequestAssignViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        #endregion

        #region HotelAllotmentDailyRecord

        internal static HotelAllotmentDailyRecordLstViewModel HotelAllotmentDailyRecordLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelAllotmentDailyRecordLstViewModel>(pKey);
            HotelAllotmentDailyRecordLstViewModel _vm = ServiceLocator.Current.GetInstance<HotelAllotmentDailyRecordLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static HotelAllotmentDailyRecordDtlViewModel HotelAllotmentDailyRecordDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelAllotmentDailyRecordDtlViewModel>(pKey);
            HotelAllotmentDailyRecordDtlViewModel _vm = ServiceLocator.Current.GetInstance<HotelAllotmentDailyRecordDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region RoomAllotmentDailyRecord
        internal static RoomAllotmentDailyRecordLstViewModel RoomAllotmentDailyRecordLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentDailyRecordLstViewModel>(pKey);
            RoomAllotmentDailyRecordLstViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentDailyRecordLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RoomAllotmentDailyRecordDtlViewModel RoomAllotmentDailyRecordDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomAllotmentDailyRecordDtlViewModel>(pKey);
            RoomAllotmentDailyRecordDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoomAllotmentDailyRecordDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Hotel Booking      
        internal static HotelBookingDtlViewModel HotelBookingDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelBookingDtlViewModel>(pKey);
            HotelBookingDtlViewModel _vm = ServiceLocator.Current.GetInstance<HotelBookingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static HotelBookingLstViewModel HotelBookingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelBookingLstViewModel>(pKey);
            HotelBookingLstViewModel _vm = ServiceLocator.Current.GetInstance<HotelBookingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Room Booking      

        internal static RoomBookingLstViewModel RoomBookingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomBookingLstViewModel>(pKey);
            RoomBookingLstViewModel _vm = ServiceLocator.Current.GetInstance<RoomBookingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static RoomBookingDtlViewModel RoomBookingDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoomBookingDtlViewModel>(pKey);
            RoomBookingDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoomBookingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region HotelDailyCheckInRecord
        internal static HotelDailyCheckInRecordLstViewModel HotelDailyCheckInRecordLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<HotelDailyCheckInRecordLstViewModel>(pKey);
            HotelDailyCheckInRecordLstViewModel _vm = ServiceLocator.Current.GetInstance<HotelDailyCheckInRecordLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static HotelDailyCheckInRecordDtlViewModel HotelDailyCheckInRecordDtlViewModelMain(string pKey) {
            string _key = Func.Get_RealKey<HotelDailyCheckInRecordDtlViewModel>(pKey);
            HotelDailyCheckInRecordDtlViewModel _vm = ServiceLocator.Current.GetInstance<HotelDailyCheckInRecordDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region CRMChangeCheckinDate
        internal static ChangeCheckinDateDtlViewModel ChangeCheckinDateDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ChangeCheckinDateDtlViewModel>(pKey);
            ChangeCheckinDateDtlViewModel _vm = ServiceLocator.Current.GetInstance<ChangeCheckinDateDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static ChangeCheckInDateLstViewModel ChangeCheckInDateLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ChangeCheckInDateLstViewModel>(pKey);
            ChangeCheckInDateLstViewModel _vm = ServiceLocator.Current.GetInstance<ChangeCheckInDateLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Travel Agency Invoice 

        internal static TravelAgencyInvoiceDtlViewModel TravelAgencyInvoiceDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<TravelAgencyInvoiceDtlViewModel>(pKey);
            TravelAgencyInvoiceDtlViewModel _vm = ServiceLocator.Current.GetInstance<TravelAgencyInvoiceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TravelAgencyInvoiceLstViewModel TravelAgencyInvoiceLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<TravelAgencyInvoiceLstViewModel>(pKey);
            TravelAgencyInvoiceLstViewModel _vm = ServiceLocator.Current.GetInstance<TravelAgencyInvoiceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        #endregion

        #region Check In Service
        internal static BookingCheckInPassengerLstViewModel BookingCheckInPassengerLstView(string pKey) {
            string _key = Func.Get_RealKey<BookingCheckInPassengerLstViewModel>(pKey);
            BookingCheckInPassengerLstViewModel _vm = ServiceLocator.Current.GetInstance<BookingCheckInPassengerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion




        #region TravelPackage
        internal static BookingTravelPackageDtlViewModel BookingTravelPackageDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<BookingTravelPackageDtlViewModel>(pKey);
            BookingTravelPackageDtlViewModel _vm = ServiceLocator.Current.GetInstance<BookingTravelPackageDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Tour Guide
        internal static TourGuideLstViewModel TourGuideLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<TourGuideLstViewModel>(pKey);
            TourGuideLstViewModel _vm = ServiceLocator.Current.GetInstance<TourGuideLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static TourGuideDtlViewModel TourGuideDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<TourGuideDtlViewModel>(pKey);
            TourGuideDtlViewModel _vm = ServiceLocator.Current.GetInstance<TourGuideDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Pick-Up Service
        internal static PickupServiceLstViewModel PickupServiceLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PickupServiceLstViewModel>(pKey);
            PickupServiceLstViewModel _vm = ServiceLocator.Current.GetInstance<PickupServiceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PickupServiceDtlViewModel PickupServiceDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PickupServiceDtlViewModel>(pKey);
            PickupServiceDtlViewModel _vm = ServiceLocator.Current.GetInstance<PickupServiceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Leading Service

        internal static LeadingServiceLstViewModel LeadingServiceLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<LeadingServiceLstViewModel>(pKey);
            LeadingServiceLstViewModel _vm = ServiceLocator.Current.GetInstance<LeadingServiceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static LeadingServiceDtlViewModel LeadingServiceDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<LeadingServiceDtlViewModel>(pKey);
            LeadingServiceDtlViewModel _vm = ServiceLocator.Current.GetInstance<LeadingServiceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Passenger Info

        internal static UcPassengerInfoViewModel UcPassengerInfoViewMain(string pKey) {
            string _key = Func.Get_RealKey<UcPassengerInfoViewModel>(pKey);
            UcPassengerInfoViewModel _vm = ServiceLocator.Current.GetInstance<UcPassengerInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static UcPassengerInfoLstViewModel UcPassengerInfoLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<UcPassengerInfoLstViewModel>(pKey);
            UcPassengerInfoLstViewModel _vm = ServiceLocator.Current.GetInstance<UcPassengerInfoLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Air Ticket Routes
        internal static UcAirTicketRouteDtlViewModel UcAirTicketRouteDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<UcAirTicketRouteDtlViewModel>(pKey);
            object dsfsd = ServiceLocator.Current.GetInstance<UcAirTicketRouteDtlViewModel>(_key);
            UcAirTicketRouteDtlViewModel _vm = ServiceLocator.Current.GetInstance<UcAirTicketRouteDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        internal static PersonTravelDocDtlViewModel PersonTravelDocDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PersonTravelDocDtlViewModel>(pKey);
            PersonTravelDocDtlViewModel _vm = ServiceLocator.Current.GetInstance<PersonTravelDocDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #region Cash Transfer
        internal static CashTransferLstViewModel CashTransferLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<CashTransferLstViewModel>(pKey);
            CashTransferLstViewModel _vm = ServiceLocator.Current.GetInstance<CashTransferLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static CashTransferDtlViewModel CashTransferDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<CashTransferDtlViewModel>(pKey);
            CashTransferDtlViewModel _vm = ServiceLocator.Current.GetInstance<CashTransferDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static UcCashTransferViewModel UcCashTransferViewMain(string pKey) {
            string _key = Func.Get_RealKey<UcCashTransferViewModel>(pKey);
            UcCashTransferViewModel _vm = ServiceLocator.Current.GetInstance<UcCashTransferViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static UcRelatedCashTransferViewModel UcRelatedCashTransferViewMain(string pKey) {
            string _key = Func.Get_RealKey<UcRelatedCashTransferViewModel>(pKey);
            UcRelatedCashTransferViewModel _vm = ServiceLocator.Current.GetInstance<UcRelatedCashTransferViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion


        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IBookingRepository>();
            SimpleIoc.Default.Unregister<FerryTicketsAllotmentViewModel>();
            SimpleIoc.Default.Unregister<FerryTicketsAllotmentDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingFerryLstViewModel>();
            SimpleIoc.Default.Unregister<BookingFerryDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingFerryTicketsAllotmentViewModel>();
            SimpleIoc.Default.Unregister<FerryTicketPriceLstViewModel>();
            SimpleIoc.Default.Unregister<FerryTicketPriceDtlViewModel>();
            SimpleIoc.Default.Unregister<UpdateFerryHelicopterTicketsCostLstViewModel>();
            SimpleIoc.Default.Unregister<UpdateFerryHelicopterTicketsCostDtlViewModel>();
            SimpleIoc.Default.Unregister<AirTicketPassengerInfoLstViewModel>();
            SimpleIoc.Default.Unregister<BookingHeliLstViewModel>();
            SimpleIoc.Default.Unregister<PrivatePlaneTicketBookingLstViewModel>();
            SimpleIoc.Default.Unregister<BookingAirTicketLstViewModel>();
            SimpleIoc.Default.Unregister<BookingAirTicketDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingHeliDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingPrivatePlaneDtlViewModel>();
            //SimpleIoc.Default.Unregister<AdditionalExpenesDtlViewModel>();            
            SimpleIoc.Default.Unregister<HotelAllotmentDailyRecordLstViewModel>();
            SimpleIoc.Default.Unregister<HotelAllotmentDailyRecordDtlViewModel>();
            SimpleIoc.Default.Unregister<PrivatePlaneAdditionalExpensesDtlViewModel>();
            SimpleIoc.Default.Unregister<HotelBookingRequestLstViewModel>();
            SimpleIoc.Default.Unregister<HotelBookingRequestDtlViewModel>();
            SimpleIoc.Default.Unregister<HotelBookingRequestAssignViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentDailyRecordLstViewModel>();
            SimpleIoc.Default.Unregister<RoomAllotmentDailyRecordDtlViewModel>();
            SimpleIoc.Default.Unregister<HotelBookingDtlViewModel>();
            SimpleIoc.Default.Unregister<HotelDailyCheckInRecordLstViewModel>();
            SimpleIoc.Default.Unregister<RoomBookingDtlViewModel>();
            SimpleIoc.Default.Unregister<TravelAgencyInvoiceDtlViewModel>();
            SimpleIoc.Default.Unregister<TravelAgencyInvoiceLstViewModel>();
            SimpleIoc.Default.Unregister<ChangeCheckinDateDtlViewModel>();
            SimpleIoc.Default.Unregister<ChangeCheckInDateLstViewModel>();
            SimpleIoc.Default.Unregister<AdditionalExpensesLstViewModel>();
            SimpleIoc.Default.Unregister<AdditionalExpenesInfoDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingCheckInLstViewModel>();
            SimpleIoc.Default.Unregister<BookingCheckInDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingCheckInPassengerLstViewModel>();
            SimpleIoc.Default.Unregister<HotelBookingLstViewModel>();
            SimpleIoc.Default.Unregister<RoomBookingLstViewModel>();
            SimpleIoc.Default.Unregister<BookingTravelPackageLstViewModel>();
            SimpleIoc.Default.Unregister<BookingRestaurantLstViewModel>();
            SimpleIoc.Default.Unregister<BookingRestaurantDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingTravelPackageDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingShowTicketInfoDtlViewModel>();
            SimpleIoc.Default.Unregister<BookingVisaApplicationLstViewModel>();
            SimpleIoc.Default.Unregister<BookingVisaApplicationDtlViewModel>();
            SimpleIoc.Default.Unregister<TourGuideLstViewModel>();
            SimpleIoc.Default.Unregister<TourGuideDtlViewModel>();
            SimpleIoc.Default.Unregister<PickupServiceLstViewModel>();
            SimpleIoc.Default.Unregister<PickupServiceDtlViewModel>();
            SimpleIoc.Default.Unregister<LeadingServiceLstViewModel>();
            SimpleIoc.Default.Unregister<LeadingServiceDtlViewModel>();
            SimpleIoc.Default.Unregister<UcAirTicketRouteDtlViewModel>();
            SimpleIoc.Default.Unregister<UcPassengerInfoViewModel>();
            SimpleIoc.Default.Unregister<PersonTravelDocDtlViewModel>();
            SimpleIoc.Default.Unregister<UcPassengerInfoLstViewModel>();
            SimpleIoc.Default.Unregister<CashTransferLstViewModel>();
            SimpleIoc.Default.Unregister<CashTransferDtlViewModel>();
            SimpleIoc.Default.Unregister<UcCashTransferViewModel>();
            SimpleIoc.Default.Unregister<UcRelatedCashTransferViewModel>();
            SimpleIoc.Default.Unregister<ucAdditionalExpensesDtlViewModel>();
        }
    }
}