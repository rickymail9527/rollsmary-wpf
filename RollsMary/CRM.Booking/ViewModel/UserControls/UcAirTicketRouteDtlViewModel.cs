using CRM.Booking.Model;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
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
            /***************** ﹚璶 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAirTicketRouteDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        private bool __first = true;
        private ObservableCollection<UcAirTicketRouteModel> _oldValue = new ObservableCollection<UcAirTicketRouteModel>();

        // 靜態機場，只讀一次
        //public static ObservableCollection<Option> AllAirportLst { get; set; }

        #region Properties
        private bool __isCheckWaiting = false;
        public bool IsCheckWaiting {
            get { return __isCheckWaiting; }
            set { Set(() => IsCheckWaiting, ref __isCheckWaiting, value); }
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
            set {
                if (__airRouteLst != null)
                    __airRouteLst.CollectionChanged -= AirRouteLst_CollectionChanged;

                if (value != null) {
                    value.CollectionChanged -= AirRouteLst_CollectionChanged;
                    value.CollectionChanged += AirRouteLst_CollectionChanged;
                }

                Set(() => AirRouteLst, ref __airRouteLst, value);
            }
        }

        private void AirRouteLst_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (AirRouteLst.Count(item => item.IsDestination) == 0) {
                var _route = AirRouteLst.Where(item => item.wIsReturn != 'Y').OrderBy(item => item.wLine).LastOrDefault();
                if (_route != null)
                    _route.IsDestination = true;
            }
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

        public void SetDestination(UcAirTicketRouteModel route) {
            this.AirRouteLst?.Where(item => item != route).Foreach(item => item.IsDestination = false);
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
            // _airTicketRouteModel.wLine = AirRouteLst.Count + 1; // 這種方法會有問題，如果有4程，把第3和刪掉，然後再加一程，那麼會有程是wLine=4
            _airTicketRouteModel.wLine = (AirRouteLst.Max(item => (int?)item.wLine) ?? 0) + 1;
            _airTicketRouteModel.wIsReturn = 'N';
            _airTicketRouteModel.wStatus = 'A';
            _airTicketRouteModel.wIsWaiting = 'N';
            _airTicketRouteModel.wTakeOffDt = DateTime.Now;
            _airTicketRouteModel.wArrivalDt = DateTime.Now;
            _airTicketRouteModel.wType = BookingType.AIRTICKET.ToString();
            _airTicketRouteModel.IsVisibleDeleteBtn = AirRouteLst.Count > 1;
            _airTicketRouteModel.IsEnableReturnBtn = AirRouteLst.Count >= 1;
            _airTicketRouteModel.IsWtAndExpiryDtVisible = false;
            _airTicketRouteModel.IsDestination = true;
            AirRouteLst.Add(_airTicketRouteModel);

            this.SetDestination(_airTicketRouteModel);
        }

        private void DeleteFlightDetails(object pRecord) {
            AirRouteLst.Remove(pRecord as UcAirTicketRouteModel);
        }

        private void Checked(object pRecord) {
            IsCheckWaiting = !IsCheckWaiting;
        }
        #region LOAD DROPDOWN
        private async void LoadDropDownData() {
            ObservableCollection<Option> _airportLst = null;
            ObservableCollection<Option> _flightType = null;
            ObservableCollection<Option> _airLines = null;
            ObservableCollection<Option> _airClass = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _airportLst = CRM.Share.Global.OptionLst.AirportLst.Get(false),
                    () => _flightType = CRM.Share.Global.OptionLst.LookupLst.Get(CRMConstant.FlightType),
                    () => _airLines = CRM.Share.Global.OptionLst.LookupLst.Get("AIRLINES"),
                    () => _airClass = CRM.Share.Global.OptionLst.LookupLst.Get("AIR_CLASS"));
            });

            AirportLst = _airportLst;
            FlightTypeList = _flightType;
            AirlineLst = _airLines;
            TravelClassLst = _airClass;
        }
        #endregion
    }
}