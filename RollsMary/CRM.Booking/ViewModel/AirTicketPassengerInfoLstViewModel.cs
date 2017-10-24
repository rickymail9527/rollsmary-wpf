using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    class AirTicketPassengerInfoLstViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AirTicketPassengerInfoLstViewModel>(TypeKey);
            /**************************************************************/
        }
        private DateTime? __arrivalDtKey;
        private DateTime? __arrivalnTakeOffDtKey;
        private DateTime? __debitDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __takeOffDtKey;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __bookingRepository;
        private int? __seqNoKey = 0;
        private char? __isCompAccKey = ' ';
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __arrivalAirportRidKey = 0;
        private long? __arrivalnDepartAirportRidKey = 0;
        private long? __departureAirportRidKey = 0;
        private string __classCdKey = string.Empty;
        private string __cNameKey = string.Empty;
        private string __debitAgentCodeInKey = string.Empty;
        private string __departFlightNoKey = string.Empty;
        private string __eNameKey = string.Empty;
        private string __englishPinyinKey = string.Empty;
        private string __flightTypeKey = string.Empty;
        private string __idNoKey = string.Empty;
        private string __idTypeKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;

        public AirTicketPassengerInfoLstViewModel() {
            __bookingRepository = new BookingRepository();
        }

        #region Properties

        private ObservableCollection<GetAirTicketPassengerLstResult> __airTicketPassengerData;
        public ObservableCollection<GetAirTicketPassengerLstResult> AirTicketPassengerData {
            get { return __airTicketPassengerData; }
            set { Set(() => AirTicketPassengerData, ref __airTicketPassengerData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private DataList<Option> __flightTypeLst;
        public DataList<Option> FlightTypeLst {
            get { return __flightTypeLst; }
            set {
                Set(() => FlightTypeLst, ref __flightTypeLst, value);
            }
        }

        private DataList<Option> __idTypeLst;
        public DataList<Option> IDTypeLst {
            get { return __idTypeLst; }
            set {
                Set(() => IDTypeLst, ref __idTypeLst, value);
            }
        }

        private DataList<Option> __departureairportLst;
        public DataList<Option> DepartureAirportLst {
            get { return __departureairportLst; }
            set {
                Set(() => DepartureAirportLst, ref __departureairportLst, value);
            }
        }

        private DataList<Option> __arrivalnDepartAirportLst;
        public DataList<Option> ArrivalnDepartAirportLst {
            get { return __arrivalnDepartAirportLst; }
            set {
                Set(() => ArrivalnDepartAirportLst, ref __arrivalnDepartAirportLst, value);
            }
        }

        private DataList<Option> __arrivalAirportLst;
        public DataList<Option> ArrivalAirportLst {
            get { return __arrivalAirportLst; }
            set {
                Set(() => ArrivalAirportLst, ref __arrivalAirportLst, value);
            }
        }

        private DataList<Option> __classCdLst;
        public DataList<Option> ClassCdLst {
            get { return __classCdLst; }
            set {
                Set(() => ClassCdLst, ref __classCdLst, value);
            }
        }

        private DataList<Option> __IsCompAccLst;
        public DataList<Option> IsCompAccLst {
            get { return __IsCompAccLst; }
            set {
                Set(() => IsCompAccLst, ref __IsCompAccLst, value);
            }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion

        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AIRTICKETPASSENGERINFOLST;
            ModuleTitle = "AIRTICKETPASSENGERINFOLST";
            TitleName = Lang.typeAIRTICKETPASSENGERINFOLST_Core;
            base.Set_ViewModel();

        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList9VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList9VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAirTicketPassengerLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadData();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAirTicketPassengerLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            __ucPagerVM.PageNum = 1;
            //LoadData(); This command is run inside UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetAirTicketPassengerLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region Grid command

        private ICommand __editPassengerDetailcmd;
        public ICommand EditPassengerDetailCmd {
            get {
                if (__editPassengerDetailcmd == null) {
                    __editPassengerDetailcmd = new RelayCommand<object>((param) => EditPassengerDetails(param));
                }
                return __editPassengerDetailcmd;
            }
        }

        private void EditPassengerDetails(object pRecord) {
            GetAirTicketPassengerLstResult result = pRecord as GetAirTicketPassengerLstResult;
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            _param.bData = CreatePassengerInfoDetails(result);
            CreatePopup(typeof(View.UserControls.UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get {
                if (__deletePassengerInfocmd == null) {
                    __deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerDetails(param));
                }
                return __deletePassengerInfocmd;
            }
        }

        private void DeletePassengerDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetAirTicketPassengerLstResult pRecord) {
            GetAirTicketPassengerLstResult result = pRecord;
            // To Update Passenger detail if it is from Passenger Detail List UI.
            SetPassengerDetailsResult _result = new SetPassengerDetailsResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wCheckInServiceBookingRid = result.wCheckInServiceBookingRid,
                wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid,
                wAirTicketBookingRid = result.wAirTicketBookingRid,
                wClientTicketNo = result.wClientTicketNo,
                wAirlineId = result.wAirlineId,
                wDepartFlightNo = result.wDepartFlightNo,
                wTakeOffDt = result.wTakeOffDtInDetail,
                wDestination = result.wDestination,
                wPrivatePlaneBookingId = result.wPrivatePlaneBookingId,
                wClientBookingId = result.wClientBookingId,
                wRequesterAcc = result.wRequesterAcc,
                wPersonRid = result.wPersonRid,
                wPersonTravelDocRid = result.wPersonTravelDocRid,
                wRemark = result.wRemark,
                wStatus = result.wStatus,
                wPassengerBookingStatus = (result.wPassengerBookingStatus == "C" || result.wPassengerBookingStatus == "RF") ? "RF" : "CL",
                wCrtBy = result.wCrtBy,
                wCrtDt = result.wCrtDt,
                wPassengerSeqNo = result.wSeqNo,
                wUpdDt = result.wUpdDt,
                //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(),
                wUpdBy = base.UpdateUserRid ?? 0,
                wType = result.wType,
                wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth,
                wIsWaiting = result.wIsWaiting,
                wRefRid = result.wRefRid,
                wRoomBookingRid = -1,
                wCasinoCardRid = -1,
                wCancelBy = LoginInfo.wUserRid,
                wCancelDebitDt = result.wCancelDebitDt,
                wCancelReasonCd = result.wCancelReasonCd,
                wCancelDt = result.wCancelDt,
                wOtherReason = string.Empty
            };

            ActionPassengerResult _actionPassengerResult = new ActionPassengerResult();
            _actionPassengerResult.pPassengerDetailsResult = _result;
            ActionPassengerDetailsRt _rt = new ActionPassengerDetailsRt();
            _rt.pResult = _actionPassengerResult;
            _rt.pResult = _actionPassengerResult;
            _rt.pBookingType = BookingType.AIRTICKET.ToString();
            _actionPassengerResult.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
            _actionPassengerResult.bMainCompNo = LoginInfo.wCompMainNo;
            ActionPassengerDetailsRp _rp = __bookingRepository.ActionPassengerDetails(_rt, ActionType.DELETE, _result.wBookingRid);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, _rp.msg);
            } else
                ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
            LoadData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAirTicketPassengerLstResult);
        }
        #endregion

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetAirTicketPassengerLstResult result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            if (result != null) {
                _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", result.wRefNo, ((int)result.wSeqNo).ToString("D3"));
                //Open Passenger Info Page from booking page to update data
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = result.RowID;
                _ucPassengerInfoModel.wDebitDt = result.wDebitDt;
                _ucPassengerInfoModel.wExpDt = result.wExpDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAccount = result.wAgentCodeIn;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAgentCode_Display = result.wAgentCode_Display;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocNo = result.wIDNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination = result.wDestination;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount = result.wChangeOrderCount;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = result.wStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason = result.wOtherReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                if (result.wTakeOffDt != null)
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDtInDetail;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination = result.wDestination;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wType = result.wType;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = result.wSeqNo;
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(result.wAgentCodeIn);
                _ucPassengerInfoModel.ReqAgentCode = result.wAgentCodeIn;
                _ucPassengerInfoModel.BookingType = BookingType.AIRTICKET;
                _ucPassengerInfoModel.BookingRid = result.wBookingRid;
                _ucPassengerInfoModel.IsPassengerType = true;
                _ucPassengerInfoModel.Currency = result.wCurrCode;
                _ucPassengerInfoModel.BookingFlightTypeName = result.wFlightType;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wExpiryDt = result.wPassengerExpiryDate;
                _ucPassengerInfoModel.BookingStatus = result.wBookingStatus;
                _ucPassengerInfoModel.BookingClientStatus = result.wPassengerBookingStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount = result.wAmount;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCost = result.wCost;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wIsWaiting = result.wIsWaiting;
                _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", result.wRefNo, ((int)result.wSeqNo).ToString("D3"));
            }
            return _ucPassengerInfoModel;
        }

        #endregion

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                AirTicketPassengerData = new ObservableCollection<GetAirTicketPassengerLstResult>(list);
                __ucPagerVM.RecordCount = AirTicketPassengerData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (AirTicketPassengerData != null)
                    AirTicketPassengerData.Clear();

                __ucPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private void LoadStatus() {
            StatusLst = Helper.Utils.GetLookupList("PASSENGER_STATUS", false);
        }

        private void LoadFlightType() {
            try {
                FlightTypeLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.AirTicketType));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadIDType() {
            try {
                IDTypeLst = new DataList<Option>(Helper.Utils.GetLookupList("ID_TYPE"));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadAirport() {

            DataList<Option> _airportLst = new DataList<Option>();
            _airportLst.Add(new Option { Title = string.Empty, Key = "0" });
            try {
                GetAirportListForBookingRp _u = __bookingRepository.GetAirportList(new GetAirportListForBookingRt());

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetAirportListForBookingResult _result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                        _airportLst.Add(new Option { Title = _result.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _result.wCName : _result.wEName) + ", " + _result.wCity.Trim(), Key = _result.RowID.ToString() });
                }

                ArrivalAirportLst = _airportLst;
                ArrivalnDepartAirportLst = _airportLst;
                DepartureAirportLst = _airportLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadClassCd() {
            try {
                ClassCdLst = new DataList<Option>(Helper.Utils.GetLookupList("AIR_CLASS"));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadIsCompAcc() {
            try {
                DataList<Option> _isCompAccLst = new DataList<Option>();
                _isCompAccLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _isCompAccLst.Add(_result);
                }

                IsCompAccLst = _isCompAccLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void GetFilterResult(bool pIsInit) {
            string _refNoKey;
            int _seqNoKey;

            _refNoKey = null;
            _seqNoKey = 0;
            __arrivalAirportRidKey = null;
            __arrivalDtKey = null;
            __arrivalnDepartAirportRidKey = null;
            __arrivalnTakeOffDtKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __classCdKey = null;
            __cNameKey = null;
            __debitAgentCodeInKey = null;
            __debitDtKey = null;
            __departFlightNoKey = null;
            __departureAirportRidKey = null;
            __eNameKey = null;
            __englishPinyinKey = null;
            __flightTypeKey = null;
            __fromDebitDtKey = null;
            __idNoKey = null;
            __idTypeKey = null;
            __isCompAccKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __seqNoKey = null;
            __takeOffDtKey = null;
            __toDebitDtKey = null;

            if (!pIsInit) {
                __arrivalAirportRidKey = long.Parse(__spvm.UcList5VM.Key);
                __arrivalnDepartAirportRidKey = long.Parse(__spvm.UcList4VM.Key);
                __classCdKey = __spvm.UcList6VM.Key;
                __cNameKey = __spvm.wText2;
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __departFlightNoKey = __spvm.wText7;
                __departureAirportRidKey = long.Parse(__spvm.UcList3VM.Key);
                __eNameKey = __spvm.wText3;
                __englishPinyinKey = __spvm.wText4;
                __flightTypeKey = __spvm.UcList1VM.Key;
                __idNoKey = __spvm.wText5;
                __idTypeKey = __spvm.UcList2VM.Key;
                __isCompAccKey = char.Parse(__spvm.UcList7VM.Key);
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                _refNoKey = __spvm.wText1;

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateVM.wDate != null)
                    __debitDtKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __takeOffDtKey = __spvm.UcDate2VM.wDate.Value.Date;

                if (__spvm.UcDate3VM.wDate != null)
                    __arrivalnTakeOffDtKey = __spvm.UcDate3VM.wDate.Value.Date;

                if (__spvm.UcDate4VM.wDate != null)
                    __arrivalDtKey = __spvm.UcDate4VM.wDate.Value.Date;

                if (_refNoKey != null && _refNoKey != "" && _refNoKey.IndexOf('-') > 0) {
                    __refNoKey = _refNoKey.Substring(0, _refNoKey.IndexOf('-'));
                    if (int.TryParse(_refNoKey.Substring(_refNoKey.IndexOf('-') + 1), out _seqNoKey))
                        __seqNoKey = _seqNoKey;
                    else
                        __seqNoKey = 0;
                } else {
                    __refNoKey = "";
                    __seqNoKey = 0;
                }

                __spvm.UcList8VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        private async Task<GetAirTicketPassengerLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetAirTicketPassengerLstRt() {
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitDt = __debitDtKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pRefNo = __refNoKey,
                pSeqNo = __seqNoKey,
                pFlightType = __flightTypeKey,
                pCName = __cNameKey,
                pEName = __eNameKey,
                pEnglishPinyin = __englishPinyinKey,
                pIDType = __idTypeKey,
                pIDNo = __idNoKey,
                pDepartureAirportRid = __departureAirportRidKey,
                pTakeOffDt = __takeOffDtKey,
                pArrivalnDepartAirportRid = __arrivalnDepartAirportRidKey,
                pArrivalnTakeOffDt = __arrivalnTakeOffDtKey,
                pArrivalAirportRid = __arrivalAirportRidKey,
                pArrivalDt = __arrivalDtKey,
                pDepartFlightNo = __departFlightNoKey,
                pClassCd = __classCdKey,
                pIsCompAcc = __isCompAccKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bPageSize = pageSize,
                bPageNum = pageNum,
                bLangCd = LoginInfo.wUsrSysLang
            };

            try {
                var response = await __bookingRepository.GetAirTicketPassengerLstAsync(request);

                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;
                        ObservableCollection<Option> _cityLst = Helper.Utils.GetLookupList("CITY", true, false);
                        list.Foreach(x => {
                            x.wDepartureAirportAndCity = x.wDepartureAirport + _cityLst.Where(m => m.Key == x.wDepartAirportCityCd).Select(s => s.Title).FirstOrDefault();
                            x.wArrivalAirportAndCity = x.wArrivalAirport + _cityLst.Where(m => m.Key == x.wArrivalAirportCityCd).Select(s => s.Title).FirstOrDefault();
                            x.wFirstDepartureAirportAndCity = x.wFirstDepartureAirport + _cityLst.Where(m => m.Key == x.wFirstDepartAirportCityCd).Select(s => s.Title).FirstOrDefault();
                            x.wLastAirportAndCity = x.wLastAirport + _cityLst.Where(m => m.Key == x.wLastCityCd).Select(s => s.Title).FirstOrDefault();
                            x.wRefNoAndSeqNo = x.wRefNo + "-" + x.wSeqNo.Value.ToString("D3");
                        });

                        string _sort = __ucPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCName_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wCName|") == 0) {//wCName
                                list = list.OrderBy(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wGender_DESC|") == 0) {//wGender
                                list = list.OrderByDescending(s => s.wGender).ToArray();
                            } else if (_sort.IndexOf("|wGender|") == 0) {//wCName
                                list = list.OrderBy(s => s.wGender).ToArray();
                            } else if (_sort.IndexOf("|wChangeOrderCount|") == 0) {
                                list = list.OrderBy(s => s.wChangeOrderCount).ToArray();
                            } else if (_sort.IndexOf("|wChangeOrderCount_DESC|") == 0) { //wIsWaiting
                                list = list.OrderByDescending(s => s.wChangeOrderCount).ToArray();
                            } else if (_sort.IndexOf("|wPassengerBookingStatus_DESC|") == 0) { //wStatus
                                list = list.OrderByDescending(s => s.wPassengerBookingStatus).ToArray();
                            } else if (_sort.IndexOf("|wPassengerBookingStatus|") == 0) {
                                list = list.OrderBy(s => s.wPassengerBookingStatus).ToArray();
                            } else if (_sort.IndexOf("|wPrice_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wPrice|") == 0) {
                                list = list.OrderBy(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate|") == 0) {
                                list = list.OrderBy(s => s.wCrtDt).ToArray();
                            }
                        }

                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        #region Custom Query
        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAirTicketPassengerLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList9VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList9VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList9VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList9VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList9VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        #region Search panel
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadFlightType();
                    LoadIDType();
                    LoadAirport();
                    LoadClassCd();
                    LoadIsCompAcc();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromDebitDt",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 1,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryDebitDt,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    //pDebitDt, label is same as pFromDebitDt & pToDebitDts' one
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitDt",
                            pControl = SearchControl.Date,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtDebitDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 3,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode2,
                            pSeq = 4,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRefNo",
                            pControl = SearchControl.Text1,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryPassengerRefNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCName",
                            pControl = SearchControl.Text2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryCName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFlightType",
                            pControl = SearchControl.UcList1,
                            pSeq = 7,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FlightTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryFlightType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEName",
                            pControl = SearchControl.Text3,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryEName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEnglishPinyin",
                            pControl = SearchControl.Text4,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryEnglishPinyin
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIDType",
                            pControl = SearchControl.UcList2,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IDTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIDType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIDNo",
                            pControl = SearchControl.Text5,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryIDNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDepartureAirportRid",
                            pControl = SearchControl.UcList3,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = DepartureAirportLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDepartureAirport,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTakeOffDt",
                            pControl = SearchControl.Date2,
                            pSeq = 13,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryTakeOffDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pArrivalnDepartAirportRid",
                            pControl = SearchControl.UcList4,
                            pSeq = 14,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ArrivalnDepartAirportLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryArrivalnDepartAirport,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pArrivalnTakeOffDt",
                            pControl = SearchControl.Date3,
                            pSeq = 15,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryArrivalnTakeOffDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pArrivalAirportRid",
                            pControl = SearchControl.UcList5,
                            pSeq = 16,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ArrivalAirportLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryArrivalAirport,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pArrivalDt",
                            pControl = SearchControl.Date4,
                            pSeq = 17,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryArrivalDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDepartFlightNo",
                            pControl = SearchControl.Text7,
                            pSeq = 18,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryDepartFlightNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pClassCd",
                            pControl = SearchControl.UcList6,
                            pSeq = 19,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ClassCdLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryClassCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsCompAcc",
                            pControl = SearchControl.UcList7,
                            pSeq = 20,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsCompAccLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsCompAcc,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pBookingStatusXML",
                            pControl = SearchControl.UcList8,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 21,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList9,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 22,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                    __spvm.UcAgentCodeVM2.IsPopup = false;
                    __spvm.UcAgentCodeVM2.IsShowAgentRemark = false;
                }
                return __spvm;
            }
        }
        #endregion

        #region Uc pager
        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        #endregion

    }
}
