using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.UserControls {
    public class UcAirTicketRouteDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__airRouteLst != null) {
                __airRouteLst = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAirTicketRouteDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        private IBookingRepository __bookingRepository;
        private ObservableCollection<UcAirTicketRouteModel> _oldValue = new ObservableCollection<UcAirTicketRouteModel>();
        public UcAirTicketRouteDtlViewModel() {
            __bookingRepository = new BookingRepository();
            LoadDropDownData();
        }

        public override void Preload() {
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BOOKINGAIRTICKETROUTEDTL;
            base.Set_ViewModel();
        }

        #region Properties
        private ObservableCollection<Option> __flightTypeList;
        public ObservableCollection<Option> FlightTypeList {
            get { return __flightTypeList; }
            set {
                Set(() => FlightTypeList, ref __flightTypeList, value);
            }
        }

        private ObservableCollection<UcAirTicketRouteModel> __airRouteLst;
        public ObservableCollection<UcAirTicketRouteModel> AirRouteLst {
            get { return __airRouteLst; }
            set {
                Set(() => AirRouteLst, ref __airRouteLst, value);
            }
        }

        private bool _isCheckWaiting = false;
        public bool IsCheckWaiting {
            get { return _isCheckWaiting; }
            set {
                Set(() => IsCheckWaiting, ref _isCheckWaiting, value);
            }
        }
        private bool __isVisibileAddFlightBtn;
        public bool IsVisibileAddFlightBtn {
            get { return __isVisibileAddFlightBtn; }
            set {
                Set(() => IsVisibileAddFlightBtn, ref __isVisibileAddFlightBtn, value);
            }
        }

        private bool __isEnableAirRoute = true;
        public bool IsEnableAirRoute {
            get { return __isEnableAirRoute; }
            set {
                Set(() => IsEnableAirRoute, ref __isEnableAirRoute, value);
            }
        }

        private bool __isEnableAirTravelClass = true;
        public bool IsEnableAirTravelClass {
            get { return __isEnableAirTravelClass; ; }
            set {
                Set(() => IsEnableAirTravelClass, ref __isEnableAirTravelClass, value);
            }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return this.__airportLst; }
            set {
                Set(() => AirportLst, ref __airportLst, value);
            }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return this.__travelClassLst; }
            set {
                Set(() => TravelClassLst, ref __travelClassLst, value);
            }
        }

        private ObservableCollection<Option> __airlineLst;
        public ObservableCollection<Option> AirlineLst {
            get { return this.__airlineLst; }
            set {
                Set(() => AirlineLst, ref __airlineLst, value);
            }
        }

        #endregion

        private ICommand __addFlightCmd;
        public ICommand AddFlightCmd {
            get {
                if (__addFlightCmd == null) {
                    __addFlightCmd = new RelayCommand(() => AddFlightDetails());
                }
                return __addFlightCmd;
            }
        }
        private void AddFlightDetails() {
            UcAirTicketRouteModel _airTicketRouteModel = new UcAirTicketRouteModel();
            _airTicketRouteModel.wLine = AirRouteLst.Count + 1;
            _airTicketRouteModel.wIsReturn = 'N';
            _airTicketRouteModel.wStatus = 'A';
            _airTicketRouteModel.wIsWaiting = 'N';
            _airTicketRouteModel.wTakeOffDt = RollsMary.Share.Utils.Now;
            _airTicketRouteModel.wArrivalDt = RollsMary.Share.Utils.Now;
            _airTicketRouteModel.wType = BookingType.AIRTICKET.ToString();
            _airTicketRouteModel.IsVisibleDeleteBtn = AirRouteLst.Count > 1;
            _airTicketRouteModel.IsEnableReturnBtn = AirRouteLst.Count >= 1;
            _airTicketRouteModel.IsWtAndExpiryDtVisible = false;
            AirRouteLst.Add(_airTicketRouteModel);
        }

        private ICommand __deleteFlightCmd;
        public ICommand DeleteFlightCmd {
            get {
                if (__deleteFlightCmd == null) {
                    __deleteFlightCmd = new RelayCommand<object>((param) => DeleteFlightDetails(param));
                }
                return __deleteFlightCmd;
            }
        }
        private void DeleteFlightDetails(object pRecord) {
            AirRouteLst.Remove(pRecord as UcAirTicketRouteModel);
        }

        #region Load drop downs
        private void LoadAirportList() {
            GetAirportListForBookingRp _u = __bookingRepository.GetAirportList(new GetAirportListForBookingRt());
            __airportLst = new ObservableCollection<Option>();
            __airportLst.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetAirportListForBookingResult result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                    __airportLst.Add(new Option { Title = result.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? result.wCName : result.wEName) + ", " + result.wCity, Key = result.RowID.ToString() });
            }
            AirportLst = __airportLst;
        }

        private void LoadDropDownData() {
            if (FlightTypeList == null)
                FlightTypeList = Helper.Utils.GetLookupList(CRMConstant.FlightType);
            if (AirlineLst == null)
                AirlineLst = Helper.Utils.GetLookupList("AIRLINES");
            if (TravelClassLst == null)
                TravelClassLst = Helper.Utils.GetLookupList("AIR_CLASS");
            if (AirportLst == null)
                LoadAirportList();
        }
        #endregion
        #region 

        private ICommand __changeDepartureAirportCmd;
        public ICommand ChangeDepartureAirportCmd {
            get {
                if (__changeDepartureAirportCmd == null) {

                    __changeDepartureAirportCmd = new RelayCommand(() => AddFlight());
                }
                return __changeDepartureAirportCmd;
            }
        }
        private ICommand __changeArrivalAirportCmd;
        public ICommand ChangeArrivalAirportCmd {
            get {
                if (__changeArrivalAirportCmd == null) {

                    __changeArrivalAirportCmd = new RelayCommand(() => AddFlight());
                }
                return __changeArrivalAirportCmd;
            }
        }
        private bool __first = true;
        private void AddFlight() {
            if (AirRouteLst.Count == 2) {

                if (__first) {
                    if (AirRouteLst[0].SelectedDepartureAirport != null && AirRouteLst[1].SelectedArrivalAirport == null)
                        AirRouteLst[1].SelectedArrivalAirport = AirRouteLst[0].SelectedDepartureAirport;

                    if (AirRouteLst[0].SelectedArrivalAirport != null && AirRouteLst[1].SelectedDepartureAirport == null)
                        AirRouteLst[1].SelectedDepartureAirport = AirRouteLst[0].SelectedArrivalAirport;

                    if (AirRouteLst[1].SelectedArrivalAirport != null && AirRouteLst[1].SelectedDepartureAirport != null)
                        __first = false;
                }

                List<UcAirTicketRouteModel> _ucAirTicketRouteModelList = new List<UcAirTicketRouteModel>();
                foreach (var item in AirRouteLst) {
                    _ucAirTicketRouteModelList.Add(item);
                }
                if (AirRouteLst[0].SelectedDepartureAirport != null && AirRouteLst[1].SelectedDepartureAirport != null
                    && AirRouteLst[0].SelectedArrivalAirport != null && AirRouteLst[1].SelectedArrivalAirport != null) {
                    if (AirRouteLst != null)
                        AirRouteLst.Clear();
                    AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(_ucAirTicketRouteModelList);
                }
            }
        }
        #endregion

        #region isWaiting Checked
        private ICommand _CheckedCommand;
        public ICommand CheckedCommand {
            get {
                if (_CheckedCommand == null) {

                    _CheckedCommand = new RelayCommand<object>((param) => Checked(param));
                }
                return _CheckedCommand;
            }
        }

        private void Checked(object pRecord) {
            IsCheckWaiting = !IsCheckWaiting;
        }
        #endregion
    }
}