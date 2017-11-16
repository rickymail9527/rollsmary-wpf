using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    class TravelAgencyInvoiceDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= __UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelAgencyInvoiceDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private List<Option> __bedTypeLst;

        private string _wStatusName;
        public string wStatusName {
            get { return _wStatusName; }
            set {
                Set(() => wStatusName, ref _wStatusName, value);
                RaisePropertyChanged("wStatusName");
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                RaisePropertyChanged("IsActive");
            }
        }

        private bool __isHotelLinkVisible;
        public bool IsHotelLinkVisible {
            get { return __isHotelLinkVisible; }
            set {
                Set(() => IsHotelLinkVisible, ref __isHotelLinkVisible, value);
                RaisePropertyChanged("IsHotelLinkVisible");
            }
        }
        private ICommand __openHotelBooking;
        public ICommand OpenHotelBooking {
            get {
                if (__openHotelBooking == null) {
                    __openHotelBooking = new RelayCommand(() => OpenHotelBookingPage());
                }
                return __openHotelBooking;
            }
        }


        private string _agentCodeIn;
        public string AgentCodeIn {
            get { return _agentCodeIn; }
            set {
                Set(() => AgentCodeIn, ref _agentCodeIn, value);
                RaisePropertyChanged("AgentCodeIn");
            }
        }

        private long _travelAgencyRid;
        public long TravelAgencyRid {
            get { return _travelAgencyRid; }
            set {
                Set(() => TravelAgencyRid, ref _travelAgencyRid, value);
                RaisePropertyChanged("TravelAgencyRid");
            }
        }

        private string _bedType;
        public string BedType {
            get { return _bedType; }
            set {
                Set(() => BedType, ref _bedType, value);
                RaisePropertyChanged("BedType");
            }
        }

        private string _numberOfRoom;
        public string NumberOfRoom {
            get { return _numberOfRoom; }
            set {
                Set(() => NumberOfRoom, ref _numberOfRoom, value);
                RaisePropertyChanged("NumberOfRoom");
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += __ucUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private DateTime? __StartDate;
        public DateTime? StartDate {
            get { return this.__StartDate; }
            set {
                Set(() => StartDate, ref __StartDate, value);
                if (StartDate <= EndDate && StartDate != null && EndDate != null) {
                    TravelAgencyInvoiceResult.wDayOfStay = (int)((DateTime)EndDate - (DateTime)StartDate).TotalDays;
                } else {
                    TravelAgencyInvoiceResult.wDayOfStay = 0;
                }
                if (EndDate == null || EndDate < StartDate) {
                    EndDate = StartDate;
                }
            }
        }

        private DateTime? __EndDate;
        public DateTime? EndDate {
            get { return this.__EndDate; }
            set {
                Set(() => EndDate, ref __EndDate, value);
                if (StartDate <= EndDate && StartDate != null && EndDate != null) {
                    TravelAgencyInvoiceResult.wDayOfStay = (int)((DateTime)EndDate - (DateTime)StartDate).TotalDays;
                } else {
                    TravelAgencyInvoiceResult.wDayOfStay = 0;
                }
            }
        }

        private string __hotelText;
        public string HotelText {
            get {
                return __hotelText;
            }
            set {
                Set(() => HotelText, ref __hotelText, value);
                RaisePropertyChanged("HotelText");
            }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get {
                return __selectedHotel;
            }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                if (TravelAgencyInvoiceResult != null) { TravelAgencyInvoiceResult.wHotelRid = value != null ? Convert.ToInt64(value.Key) : 0; }
            }
        }

        #endregion private properties

        #region Constructor

        public TravelAgencyInvoiceDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        private GetTravelAgencyInvoiceResult __travelAgencyInvoiceResult;
        public GetTravelAgencyInvoiceResult TravelAgencyInvoiceResult {
            get { return __travelAgencyInvoiceResult; }
            set {
                Set(() => TravelAgencyInvoiceResult, ref __travelAgencyInvoiceResult, value);
                RaisePropertyChanged("TravelAgencyInvoiceResult");
            }
        }

        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL;
            ModuleTitle = ViewModelCode.TRAVELAGENCYINVOICEDTL;
            TitleName = Lang.typeTRAVELAGENCYINVOICEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            //Set_CommandEnable(CommandLst.PrintCommand, false); //2017.08.09默認要有權限比較合適，不然控制權限的邏輯會有問題
            IsActive = true;
            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadTravelAgency()));

            LoadStatus();
            LoadBedTypeList();
            TravelAgencyInvoiceResult = (GetTravelAgencyInvoiceResult)ParamIn.bData;
            NumberOfRoom = TravelAgencyInvoiceResult.wNumberOfRoom.ToString();
            UcAgentVM.IncludeTerminate = "Y";
            UcAgentVM.wAgentCodeIn = TravelAgencyInvoiceResult.wAgentCode;
            UcAgentVM.IncludeTerminate = string.Empty;
            if (NumberOfRoom.Equals("-1"))
                NumberOfRoom = null;

            _taskList.Add(Task.Factory.StartNew(() => LoadAccountLst(TravelAgencyInvoiceResult.wAgentCode)));
            _taskList.Add(Task.Factory.StartNew(() => LoadHotelDropDown()));

            wStatusName = StatusLst.Where(obj => obj.Key == TravelAgencyInvoiceResult.wStatus.ToString()).Select(obj => obj.Title).FirstOrDefault();
            UcUpdatedbyVM.wUpdByCName = TravelAgencyInvoiceResult.wUpdByName;
            UcUpdatedbyVM.wUpdDt = TravelAgencyInvoiceResult.wUpdDt;
            UcUpdatedbyVM.wCreateDate = TravelAgencyInvoiceResult.wCrtDt;
            UcUpdatedbyVM.wCreatedByCName = TravelAgencyInvoiceResult.wCrtByName;
            UcUpdatedbyVM.IsShow = true;
            AgentCodeIn = TravelAgencyInvoiceResult.wAgentCode;
            TravelAgencyRid = TravelAgencyInvoiceResult.wTravelAgencyRid;
            BedType = TravelAgencyInvoiceResult.wBedType;

            if (ParamIn.bActionType == ActionType.INSERT) {
                Set_CommandEnable(CommandLst.PrintCommand, false);
                TravelAgencyInvoiceResult.wStatus = 'A';
                wStatusName = StatusLst.Where(obj => obj.Key == TravelAgencyInvoiceResult.wStatus.ToString()).Select(obj => obj.Title).FirstOrDefault();
                if (TravelAgencyInvoiceResult != null && TravelAgencyInvoiceResult.wStartDate != null)
                    StartDate = TravelAgencyInvoiceResult.wStartDate;
                if (TravelAgencyInvoiceResult != null && TravelAgencyInvoiceResult.wEndDate != null)
                    EndDate = TravelAgencyInvoiceResult.wEndDate;
                UcUpdatedbyVM.IsShow = false;
            } else {
                StartDate = TravelAgencyInvoiceResult.wStartDate;
                if (StartDate.Equals(DateTime.MinValue))
                    StartDate = null;
                EndDate = TravelAgencyInvoiceResult.wEndDate;
                if (EndDate.Equals(DateTime.MinValue))
                    EndDate = null;
                //Set_CommandEnable(CommandLst.PrintCommand, true);
                if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("TravelAgencyListView")) {
                    IsHotelLinkVisible = true;
                }
            }
            if (TravelAgencyInvoiceResult.wStatus.Equals('T')) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.PrintCommand, false);
                IsActive = false;
            }
            KeepOldValues();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(TravelAgencyInvoiceResult.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(TravelAgencyInvoiceResult.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            Task.WaitAll(_taskList.ToArray());
            IsInitState = false;
            base.Preload();
        }

        #region Load drop down

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
                this.HotelSupplier = new Provider.HotelTravelAgencySuggestionProvider(value?.Select(hotelsupplier => new Option { Key = hotelsupplier.Key, Title = hotelsupplier.Title }).ToList());
            }
        }

        private Provider.HotelTravelAgencySuggestionProvider __hotelSupplier;
        public Provider.HotelTravelAgencySuggestionProvider HotelSupplier {
            get { return this.__hotelSupplier; }
            set {
                Set(() => HotelSupplier, ref __hotelSupplier, value);
            }
        }

        private void LoadHotelDropDown() {
            ObservableCollection<Option> _hotelLst = new ObservableCollection<Option>();
            GetHotelListRt _rt = new GetHotelListRt() {
                pIsLoadBaseHotel = '0',
                bLangCd = LoginInfo.wUsrSysLang,
                pBookingRid = TravelAgencyInvoiceResult.wBookingRid,
                bPageNum = 1,
                bPageSize = 999
            };
            GetHotelListRp _u = __repository.GetHotelList(_rt);
            _hotelLst.Add(new Option { Title = string.Empty, Key = "-1" });
            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                foreach (GetHotelListResult item in _u.wLst) {
                    _hotelLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
                HotelLst = _hotelLst;
                if (HotelLst != null && HotelLst.Count > 0 && TravelAgencyInvoiceResult != null && TravelAgencyInvoiceResult.wHotelRid > 0) {
                    SelectedHotel = HotelLst.Where(obj => obj.Key == TravelAgencyInvoiceResult.wHotelRid.ToString()).FirstOrDefault();
                }
            }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        private void LoadStatus() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            foreach (Option result in RollsMary.Share.Global.OptionLst.CRMStatusOptionLst.Options)
                statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
            StatusLst = statusList;
        }

        public List<Option> BedTypeLst {
            get { return this.__bedTypeLst; }
            set {
                Set(() => BedTypeLst, ref __bedTypeLst, value);
                RaisePropertyChanged("BedTypeLst");
            }
        }
        private void LoadBedTypeList() {
            BedTypeLst = Helper.Utils.GetLookupList("BED_TYPE").ToList();
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                RaisePropertyChanged("TravelAgencyLst");
            }
        }
        private void LoadTravelAgency() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = "-1" });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(l => l.wIsHotel == 'Y').ToList())
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            TravelAgencyLst = travelAgencyList;
        }

        private ObservableCollection<Option> __accountLst;
        public ObservableCollection<Option> AccountLst {
            get { return this.__accountLst; }
            set {
                Set(() => AccountLst, ref __accountLst, value);
                RaisePropertyChanged("AccountLst");
            }
        }
        private void LoadAccountLst(string pAgentCodein) {
            if (!string.IsNullOrEmpty(pAgentCodein) && pAgentCodein.Trim() != "") {
                ObservableCollection<Option> agentList = new ObservableCollection<Option>();
                agentList.Add(new Option { Title = string.Empty, Key = " " });
                var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = pAgentCodein, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    foreach (var item in response.wLst)
                        agentList.Add(new Option { Title = item.wCName, Key = item.wAgentCodeIn.ToString() });
                }
                AccountLst = agentList;
            }
        }

        #endregion

        #region Save Command
        public override bool Before_SaveCommand() {
            TravelAgencyInvoiceResult.wEndDate = (DateTime)(EndDate == null ? DateTime.MinValue : EndDate);
            TravelAgencyInvoiceResult.wStartDate = (DateTime)(StartDate == null ? DateTime.MinValue : StartDate);
            TravelAgencyInvoiceResult.wNumberOfRoom = string.IsNullOrEmpty(NumberOfRoom) ? -1 : Convert.ToInt32(NumberOfRoom);
            if (!string.IsNullOrEmpty(HotelText)) {
                if (HotelLst != null && HotelLst.Count > 0) {
                    if (HotelLst.Where(obj => obj.Title.ToString() == HotelText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgHotelNameError));
                        return false;
                    }
                }
            }
            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            try {
                IsBusy = true;
                List<SetTravelAgencyInvoiceResult> list = new List<SetTravelAgencyInvoiceResult>();
                list.Add(
                     new SetTravelAgencyInvoiceResult {
                         RowID = TravelAgencyInvoiceResult.RowID,
                         wHotelBookingRid = TravelAgencyInvoiceResult.wHotelBookingRid < 1 ? -1 : TravelAgencyInvoiceResult.wHotelBookingRid,
                         wBedType = string.IsNullOrEmpty(BedType) ? string.Empty : BedType,
                         wInvoiceNo = TravelAgencyInvoiceResult.wInvoiceNo,
                         wTravelAgencyRid = TravelAgencyRid < 1 ? -1 : TravelAgencyRid,
                         wStatus = 'A',
                         wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(),
                         wCrtDt = DateTime.Now,
                         wUpdDt = DateTime.Now,
                         //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(),
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wPersonName = string.IsNullOrEmpty(TravelAgencyInvoiceResult.wPersonName) ? string.Empty : TravelAgencyInvoiceResult.wPersonName,
                         wHotelRid = TravelAgencyInvoiceResult.wHotelRid < 1 ? -1 : TravelAgencyInvoiceResult.wHotelRid,
                         wStartDate = TravelAgencyInvoiceResult.wStartDate == null ? DateTime.MinValue : TravelAgencyInvoiceResult.wStartDate,
                         wEndDate = TravelAgencyInvoiceResult.wEndDate == null ? DateTime.MinValue : TravelAgencyInvoiceResult.wEndDate,
                         wDayOfStay = TravelAgencyInvoiceResult.wDayOfStay,
                         wNumberOfRoom = TravelAgencyInvoiceResult.wNumberOfRoom,
                         wRemark = string.IsNullOrEmpty(TravelAgencyInvoiceResult.wRemark) ? string.Empty : TravelAgencyInvoiceResult.wRemark,
                         wAgentCode = string.IsNullOrEmpty(AgentCodeIn) ? string.Empty : AgentCodeIn,
                     });

                if (ParamIn.bActionType == ActionType.INSERT)
                    list.ForEach(x => x.wInvoiceNo = TravelAgencyInvoiceResult.wRefNo);

                SetTravelAgencyInvoiceRt rt = new SetTravelAgencyInvoiceRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetTravelAgencyInvoiceRp _rp = await Task.Factory.StartNew(() => __repository.SetTravelAgencyInvoice(rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    ParamIn.bActionType = ActionType.UPDATE;
                    Set_ViewModel();
                    //Set_CommandEnable(CommandLst.PrintCommand, true);
                    TravelAgencyInvoiceResult.RowID = _rp.wTravelAgencyRid;
                    LoadTravelAgencyInvoice();
                    KeepOldValues();
                    ShowMessage(DialogType.Information, string.Format("{0}- {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, Lang.Msg_SaveSuccess));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Run_PrintCommand() {
            LoadTravelAgencyInvoice();
            ExportTravelInvoice(TravelAgencyInvoiceResult);
        }

        private GetTravelAgencyInvoiceResult LoadTravelAgencyInvoice() {
            GetTravelAgencyInvoiceResult _travelAgencyInvoiceResult = null;
            GetTravelAgencyInvoiceRt _rt = new GetTravelAgencyInvoiceRt() {
                pTravelAgencyInvoiceRid = TravelAgencyInvoiceResult.RowID,
                pStatus = ' ',
                bLangCd = LoginInfo.wUsrSysLang,
                pHotelBookingRid = 0,
                bPageNum = 1,
                bPageSize = 999,
                pHotelRid = -1,
                pTravelAgencyInvoiceRefNo = "",
                pAgentCodeIn = ""

            };
            GetTravelAgencyInvoiceRp _rep = __repository.GetTravelAgencyInvoice(_rt);
            if (_rep.msg.Equals("OK") && _rep.wLst.Count() > 0) {
                _travelAgencyInvoiceResult = _rep.wLst.FirstOrDefault();
            }
            if (_travelAgencyInvoiceResult != null)
                TravelAgencyInvoiceResult = _travelAgencyInvoiceResult;
            return TravelAgencyInvoiceResult;
        }


        #endregion

        #region Close Command
        private GetTravelAgencyInvoiceResult __travelAgencyInvoiceOldData { get; set; }

        public override bool Before_CloseCommand() {
            if (!IsDirty && CompareChanges())
                IsDirty = true;
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        private void KeepOldValues() {
            __travelAgencyInvoiceOldData = (GetTravelAgencyInvoiceResult)RollsMary.Share.Utils.CloneObject(TravelAgencyInvoiceResult);
            __travelAgencyInvoiceOldData.wBedType = BedType;
            __travelAgencyInvoiceOldData.wTravelAgencyRid = TravelAgencyRid;
            __travelAgencyInvoiceOldData.wAgentCode = AgentCodeIn;
            IsDirty = false;
        }

        private bool CompareChanges() {
            int number = 0;
            if (__travelAgencyInvoiceOldData.wBedType != BedType)
                return true;
            else if (__travelAgencyInvoiceOldData.wTravelAgencyRid != TravelAgencyRid)
                return true;
            else if (__travelAgencyInvoiceOldData.wAgentCode != AgentCodeIn)
                return true;
            else if (int.TryParse(NumberOfRoom, out number) && __travelAgencyInvoiceOldData.wNumberOfRoom != number)
                return true;
            else if (__travelAgencyInvoiceOldData.wDayOfStay != TravelAgencyInvoiceResult.wDayOfStay)
                return true;
            else if (__travelAgencyInvoiceOldData.wHotelRid != TravelAgencyInvoiceResult.wHotelRid)
                return true;
            else if (__travelAgencyInvoiceOldData.wPersonName != TravelAgencyInvoiceResult.wPersonName)
                return true;
            else if (__travelAgencyInvoiceOldData.wRemark != TravelAgencyInvoiceResult.wRemark)
                return true;
            return false;
        }

        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetTravelAgencyInvoiceResult result = __travelAgencyInvoiceOldData;
                List<SetTravelAgencyInvoiceResult> list = new List<SetTravelAgencyInvoiceResult>();
                list.Add(
                     new SetTravelAgencyInvoiceResult {
                         RowID = result.RowID,
                         wStatus = 'T',
                         wUpdDt = DateTime.Now,
                         //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(),
                         wUpdBy = base.UpdateUserRid ?? 0,
                     });

                SetTravelAgencyInvoiceRt rt = new SetTravelAgencyInvoiceRt();
                rt.pLst = list.ToArray();
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetTravelAgencyInvoiceRp _rp = __repository.SetTravelAgencyInvoice(rt, ActionType.DELETE);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ActionType.DELETE, Lang.global_msgOperateSettleDeleted));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ex.Message));
            }
        }
        #endregion

        #region Export Excel

        private void ExportTravelInvoice(GetTravelAgencyInvoiceResult _getTravelAgencyInvoiceResult) {
            Dictionary<string, string> dataItems = new Dictionary<string, string>();
            dataItems.Add("致：[Supplier]", Lang.txtToSomeOne + "：" + _getTravelAgencyInvoiceResult.wTravelAgencyName);
            dataItems.Add("[invoice no]", _getTravelAgencyInvoiceResult.wInvoiceNo);
            dataItems.Add("[Guest Name]", _getTravelAgencyInvoiceResult.wPersonName);
            dataItems.Add("[Hotel]", _getTravelAgencyInvoiceResult.HotelName);
            dataItems.Add("[check in date]", StartDate != null ? ((DateTime)StartDate).ToShortDateString() : string.Empty);
            dataItems.Add("[Room QTY]", $"{NumberOfRoom}{Lang.txtRoomQuatity}{(StartDate == null || EndDate == null || EndDate < StartDate ? "0" : EndDate.Value.Subtract(StartDate.Value).TotalDays.ToString("f0"))}{Lang.txtNigth}");
            dataItems.Add("[account Number]", _getTravelAgencyInvoiceResult.wAgentCode_Display);
            dataItems.Add("[Room Type]", _getTravelAgencyInvoiceResult.wBedTypeName);
            dataItems.Add("[Check out date]", EndDate != null ? ((DateTime)EndDate).ToShortDateString() : string.Empty);
            dataItems.Add("[Remark]", _getTravelAgencyInvoiceResult.wRemark);
            dataItems.Add("[Authority Name]", _getTravelAgencyInvoiceResult.wCrtByName);

            DataTable dt = new DataTable();
            dt.Columns.Add("number");
            dt.Columns.Add("number1");
            dt.Columns.Add("number2");
            dt.Columns.Add("number3");

            DataRow dr = dt.NewRow();

            CRM.Share.Helper.ExportExcel excel = new Share.Helper.ExportExcel();
            excel.ExportToExcel(System.IO.Path.Combine(PathUtils.CurrentPath(), @"Templates\TravelAgencyInvoiceTemplate.xlsx"), dataItems, true, 2, 12, GetInvoiceTable(), _getTravelAgencyInvoiceResult.wInvoiceNo);
        }

        public DataTable GetInvoiceTable() {
            // Here we create a DataTable with four columns.
            DataTable table = new DataTable();
            table.Columns.Add("Weight", typeof(int));
            table.Columns.Add("Name", typeof(string));
            table.Columns.Add("Breed", typeof(string));
            table.Columns.Add("Date", typeof(DateTime));

            //// Here we add five DataRows.
            //table.Rows.Add(57, "Koko", "Shar Pei",
            //    DateTime.Now);
            //table.Rows.Add(130, "Fido", "Bullmastiff",
            //    DateTime.Now);
            //table.Rows.Add(92, "Alex", "Anatolian Shepherd Dog",
            //    DateTime.Now);
            //table.Rows.Add(25, "Charles", "Cavalier King Charles Spaniel",
            //    DateTime.Now);
            //table.Rows.Add(7, "Candy", "Yorkshire Terrier",
            //    DateTime.Now);
            return table;
        }

        #endregion

        #region UcAgent  control
        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.PropertyChanged += __UcAgentVM_PropertyChanged;
                    __UcAgentVM.wAgentCodeText = Lang.wAccountRequest;
                    __UcAgentVM.IsShowAgentRemark = false;
                }
                return __UcAgentVM;
            }
        }

        private void __UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAgentViewModel" + "_" + e.PropertyName);
        }
        #endregion

        #region Private Methods

        private void OpenHotelBookingPage() {

            GetHotelBookingRequestResult hotelRequestResult = new GetHotelBookingRequestResult();
            hotelRequestResult.wBookingRowID = TravelAgencyInvoiceResult.wBookingRid;
            hotelRequestResult.wNumberOfRoom = TravelAgencyInvoiceResult.wQuantity;
            hotelRequestResult.wStatus = TravelAgencyInvoiceResult.wHotelRequestStatus;
            ParamIn.bRowID = TravelAgencyInvoiceResult.wHotelRequestRid;
            ModelBase _param = new ModelBase() { bRowID = ParamIn.bRowID, bData = hotelRequestResult, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTASSIGN };
            CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.UPDATE);
        }

        #endregion

    }
}