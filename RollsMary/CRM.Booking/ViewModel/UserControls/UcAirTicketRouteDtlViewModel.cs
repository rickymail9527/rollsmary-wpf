using CRM.Booking.Model;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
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
            /***************** ¤@©w­n¥[ ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAirTicketRouteDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        private bool __first = true;
        private ObservableCollection<UcAirTicketRouteModel> _oldValue = new ObservableCollection<UcAirTicketRouteModel>();

        // ìo‘B™Cˆö£¬Ö»×xÒ»´Î
        //public static ObservableCollection<Option> AllAirportLst { get; set; }

        #region Properties
        private bool _isCheckWaiting = false;
        public bool IsCheckWaiting {
            get { return _isCheckWaiting; }
            set { Set(() => IsCheckWaiting, ref _isCheckWaiting, value); }
        }
        private bool __isVisibileAddFlightBtn;
        public bool IsVisibileAddFlightBtn {
            get { return __isVisibileAddFlightBtn; }
            set { Set(() => IsVisibileAddFlightBtn, ref __isVisibileAddFlightBtn, value); }
        }

        private bool __isEnableAirRoute = true;
        public bool IsEnableAirRoute {
            get { return __isEnableAirRoute; }
            set { Set(() => IsEnableAirRoute, ref __isEnableAirRoute, value); }
        }

        private bool __isEnableAirTravelClass = true;
        public bool IsEnableAirTravelClass {
            get { return __isEnableAirTravelClass; ; }
            set { Set(() => IsEnableAirTravelClass, ref __isEnableAirTravelClass, value); }
        }

        private ObservableCollection<Option> __flightTypeList;
        public ObservableCollection<Option> FlightTypeList {
            get { return __flightTypeList; }
            set { Set(() => FlightTypeList, ref __flightTypeList, value); }
        }

        private ObservableCollection<UcAirTicketRouteModel> __airRouteLst;
        public ObservableCollection<UcAirTicketRouteModel> AirRouteLst {
            get { return __airRouteLst; }
            set { Set(() => AirRouteLst, ref __airRouteLst, value); }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set { Set(() => AirportLst, ref __airportLst, value); }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return this.__travelClassLst; }
            set { Set(() => TravelClassLst, ref __travelClassLst, value); }
        }

        private ObservableCollection<Option> __airlineLst;
        public ObservableCollection<Option> AirlineLst {
            get { return this.__airlineLst; }
            set { Set(() => AirlineLst, ref __airlineLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addFlightCmd;
        public ICommand AddFlightCmd {
            get { return __addFlightCmd ?? (__addFlightCmd = new RelayCommand(() => AddFlightDetails())); }
        }

        private ICommand __deleteFlightCmd;
        public ICommand DeleteFlightCmd {
            get { return __deleteFlightCmd ?? (__deleteFlightCmd = new RelayCommand<object>((param) => DeleteFlightDetails(param))); }
        }

        private ICommand __changeDepartureAirportCmd;
        public ICommand ChangeDepartureAirportCmd {
            get { return __changeDepartureAirportCmd ?? (__changeDepartureAirportCmd = new RelayCommand(() => AddFlight())); }
        }

        private ICommand __changeArrivalAirportCmd;
        public ICommand ChangeArrivalAirportCmd {
            get { return __changeArrivalAirportCmd ?? (__changeArrivalAirportCmd = new RelayCommand(() => AddFlight())); }
        }

        private ICommand __checkedCommand;
        public ICommand CheckedCommand {
            get { return __checkedCommand ?? (__checkedCommand = new RelayCommand<object>((param) => Checked(param))); }
        }
        #endregion

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BOOKINGAIRTICKETROUTEDTL;

            this.LoadDropDownData();
        }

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

        private void DeleteFlightDetails(object pRecord) {
            AirRouteLst.Remove(pRecord as UcAirTicketRouteModel);
        }

        private void Checked(object pRecord) {
            IsCheckWaiting = !IsCheckWaiting;
        }
        #region LOAD DROPDOWN
        private async void LoadDropDownData() {
            ObservableCollection<Option> _flightType = null;
            ObservableCollection<Option> _airLines = null;
            ObservableCollection<Option> _airClass = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _flightType = Helper.Utils.GetLookupList(CRMConstant.FlightType),
                    () => _airLines = Helper.Utils.GetLookupList("AIRLINES"),
                    () => _airClass = Helper.Utils.GetLookupList("AIR_CLASS"));
            });

            FlightTypeList = _flightType;
            AirlineLst = _airLines;
            TravelClassLst = _airClass;
        }
        #endregion
    }
}