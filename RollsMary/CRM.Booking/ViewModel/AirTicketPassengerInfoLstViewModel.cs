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

        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AirTicketPassengerInfoLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private DateTime? __arrivalDtKey;
        private DateTime? __arrivalnTakeOffDtKey;
        private DateTime? __debitDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __takeOffDtKey;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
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
        #endregion

        #region PROPERTIES
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel {
                        PageNum = 1
                    };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }


        private ObservableCollection<GetAirTicketPassengerLstResult> __airTicketPassengerData;
        public ObservableCollection<GetAirTicketPassengerLstResult> AirTicketPassengerData {
            get { return __airTicketPassengerData; }
            set { Set(() => AirTicketPassengerData, ref __airTicketPassengerData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private DataList<Option> __flightTypeLst;
        public DataList<Option> FlightTypeLst {
            get { return __flightTypeLst; }
            set { Set(() => FlightTypeLst, ref __flightTypeLst, value); }
        }

        private DataList<Option> __idTypeLst;
        public DataList<Option> IDTypeLst {
            get { return __idTypeLst; }
            set { Set(() => IDTypeLst, ref __idTypeLst, value); }
        }

        private DataList<Option> __departureairportLst;
        public DataList<Option> DepartureAirportLst {
            get { return __departureairportLst; }
            set { Set(() => DepartureAirportLst, ref __departureairportLst, value); }
        }

        private DataList<Option> __arrivalnDepartAirportLst;
        public DataList<Option> ArrivalnDepartAirportLst {
            get { return __arrivalnDepartAirportLst; }
            set { Set(() => ArrivalnDepartAirportLst, ref __arrivalnDepartAirportLst, value); }
        }

        private DataList<Option> __arrivalAirportLst;
        public DataList<Option> ArrivalAirportLst {
            get { return __arrivalAirportLst; }
            set { Set(() => ArrivalAirportLst, ref __arrivalAirportLst, value); }
        }

        private DataList<Option> __classCdLst;
        public DataList<Option> ClassCdLst {
            get { return __classCdLst; }
            set { Set(() => ClassCdLst, ref __classCdLst, value); }
        }

        private DataList<Option> __IsCompAccLst;
        public DataList<Option> IsCompAccLst {
            get { return __IsCompAccLst; }
            set { Set(() => IsCompAccLst, ref __IsCompAccLst, value); }
        }

        // Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editPassengerDetailcmd;
        public ICommand EditPassengerDetailCmd {
            get { return __editPassengerDetailcmd ?? (__editPassengerDetailcmd = new RelayCommand<object>((param) => EditPassengerDetails(param))); }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get { return __deletePassengerInfocmd ?? (__deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerDetails(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public AirTicketPassengerInfoLstViewModel() {
            __repository = new BookingRepository();
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AIRTICKETPASSENGERINFOLST;
            ModuleTitle = "AIRTICKETPASSENGERINFOLST";
            TitleName = Lang.typeAIRTICKETPASSENGERINFOLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAirTicketPassengerLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
            #endregion

            if (string.IsNullOrWhiteSpace(SearchPanelVM.SelectedItem?.Key)) {
                this.IsBusy = true;
                await LoadData();
                this.IsBusy = false;
            }
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside UcPagerVM Property Changed.
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetAirTicketPassengerLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAirTicketPassengerLstResult);
        }

        public async override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }
        #endregion

        #region PRIVATE RUNCTIONS

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList9VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList9VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAirTicketPassengerLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAirTicketPassengerLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                //過濾器中顯示欄位 有的不起作用 不要顯示英文
                SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wArrivalAirportAndCity" || obj.Key == "wDepartureAirportAndCity" || obj.Key == "wFirstDepartureAirportAndCity" ||
                obj.Key == "wLastAirportAndCity" || obj.Key == "wLastCityCd")
                    .Foreach(item => { item.IsEnabled = false; item.IsSelected = false; });

                foreach (Option _item in SearchPanelVM.UcList9VM.ItemList.ToList()) {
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

        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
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
                if (SearchPanelVM.SelectedItem?.Key == "AIRTICKETPASSENGERINFOLST_CURRENTMONTH") {
                    double _tmpDoubleVal, _tmpDoubleVal2;
                    double.TryParse(((DateTime.UtcNow.Day - 1) * -1).ToString(), out _tmpDoubleVal);
                    DateTime _lastDateOfMonth = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1).AddMonths(1).AddDays(-1);
                    double.TryParse((_lastDateOfMonth.Day - DateTime.UtcNow.Day).ToString(), out _tmpDoubleVal2);

                    SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now.AddDays(_tmpDoubleVal);
                    SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now.AddDays(_tmpDoubleVal2);
                }
                if (SearchPanelVM.SelectedItem?.Key == "AIRTICKETPASSENGERINFOLST_TOMORROWSETOFF") {
                    SearchPanelVM.UcDate3VM.wDate = DateTime.Now.AddDays(1);
                }
                __arrivalAirportRidKey = long.Parse(SearchPanelVM.SelectedAutoCompleteTB1?.Key ?? "0");
                __arrivalnDepartAirportRidKey = long.Parse(SearchPanelVM.SelectedAutoCompleteTB3?.Key ?? "0");
                __classCdKey = SearchPanelVM.UcList6VM.Key;
                __cNameKey = SearchPanelVM.wText2;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __departFlightNoKey = SearchPanelVM.wText7;
                __departureAirportRidKey = long.Parse(SearchPanelVM.SelectedAutoCompleteTB2?.Key ?? "0");
                __eNameKey = SearchPanelVM.wText3;
                __englishPinyinKey = SearchPanelVM.wText4;
                __flightTypeKey = SearchPanelVM.UcList1VM.Key;
                __idNoKey = SearchPanelVM.wText5;
                __idTypeKey = SearchPanelVM.UcList2VM.Key;
                __isCompAccKey = char.Parse(SearchPanelVM.UcList7VM.Key);
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                _refNoKey = SearchPanelVM.wText1;

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __debitDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __takeOffDtKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                if (SearchPanelVM.UcDate3VM.wDate != null)
                    __arrivalnTakeOffDtKey = SearchPanelVM.UcDate3VM.wDate.Value.Date;

                if (SearchPanelVM.UcDate4VM.wDate != null)
                    __arrivalDtKey = SearchPanelVM.UcDate4VM.wDate.Value.Date;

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

                SearchPanelVM.UcList8VM.ItemList.Where(obj => obj.IsSelected == true).Foreach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        private void EditPassengerDetails(object pRecord) {
            var result = pRecord as GetAirTicketPassengerLstResult;
            ModelBase _param = new ModelBase() {
                bRowID = result.wPersonRid,
                bData = CreatePassengerInfoDetails(result),
                bFunctionCd = FunctionCd,
                bActionType = ActionType.UPDATE,
                bPageActionType = ViewModelCode.UCPASSENGERINFO,
            };
            CreatePopup(typeof(View.UserControls.UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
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
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRemark = result.wRemark;
            }
            return _ucPassengerInfoModel;
        }

        private void DeletePassengerDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteData(GetAirTicketPassengerLstResult pRecord) {
            GetAirTicketPassengerLstResult result = pRecord;
            // To Update Passenger detail if it is from Passenger Detail List UI.
            var _result = new SetPassengerDetailsResult {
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

            ActionPassengerRt _actionPassengerResult = new ActionPassengerRt();
            _actionPassengerResult.pPassengerDetailsResult = _result;
            _actionPassengerResult.bActionType = ActionType.DELETE.ToString()[0];
            _actionPassengerResult.bMainCompNo = LoginInfo.wCompMainNo;

            try {
                var _rt = new ActionPassengerDetailsRt {
                    pResult = _actionPassengerResult,
                    pBookingType = BookingType.AIRTICKET.ToString(),
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.ActionPassengerDetails(_rt, ActionType.DELETE, _result.wBookingRid));
                if (_rp.msg == "OK")
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                else
                    ShowMessage(DialogType.Error, _rp.msg);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Air Booking Passenger Delete", e.Message));
            } finally {
                this.IsBusy = true;
                await this.LoadData();
                this.IsBusy = false;
            }
        }

        private async Task LoadSearchPanelData() {
            try {
                DataList<Option> _flightTypeLst = null;
                DataList<Option> _idTypeLst = null;
                DataList<Option> _classCdLst = null;
                DataList<Option> _isCompAccLst = null;
                DataList<Option> _airportLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _flightTypeLst = this.LoadFlightType(),
                        () => _idTypeLst = this.LoadIDType(),
                        () => _classCdLst = this.LoadClassCd(),
                        () => _isCompAccLst = this.LoadIsCompAcc(),
                        () => _airportLst = this.LoadAirport(),
                        () => _statusLst = this.LoadStatus());
                });

                FlightTypeLst = _flightTypeLst;
                IDTypeLst = _idTypeLst;
                ClassCdLst = _classCdLst;
                IsCompAccLst = _isCompAccLst;
                ArrivalAirportLst = _airportLst;
                ArrivalnDepartAirportLst = _airportLst;
                DepartureAirportLst = _airportLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private DataList<Option> LoadFlightType() {
            return new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.AirTicketType));
        }

        private DataList<Option> LoadIDType() {
            return new DataList<Option>(Helper.Utils.GetLookupList("ID_TYPE"));
        }

        private DataList<Option> LoadClassCd() {
            return new DataList<Option>(Helper.Utils.GetLookupList("AIR_CLASS"));
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("PASSENGER_STATUS", false);
        }

        private DataList<Option> LoadIsCompAcc() {
            var _isCompAccLst = new DataList<Option> { new Option { Title = string.Empty, Key = " " } };
            if (CRMYesNoOptionLst.Options?.Count > 0) {
                foreach (var item in CRMYesNoOptionLst.Options)
                    _isCompAccLst.Add(item);
            }

            return _isCompAccLst;
        }

        private DataList<Option> LoadAirport() {
            var _rp = __repository.GetAirportList(new GetAirportListForBookingRt() { bIp = LoginInfo.wCurrentIp });
            var _airportLst = new DataList<Option>() { new Option { Title = string.Empty, Key = "0" } };
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus != 'T'))
                    _airportLst.Add(new Option { Title = item.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity.Trim(), Key = item.RowID.ToString() });
            }

            return _airportLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    AirTicketPassengerData = new ObservableCollection<GetAirTicketPassengerLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    AirTicketPassengerData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetAirTicketPassengerLstRp LoadData(int pageNum, int pageSize) {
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
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp,
                pFromDebitDate = __fromDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pDebitDate = __debitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pTakeOffDate = __takeOffDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pArrivalnTakeOffDate = __arrivalnTakeOffDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pArrivalDate = __arrivalDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME)
            };

            return __repository.GetAirTicketPassengerLst(request);
        }

        private GetAirTicketPassengerLstResult[] LoadDataCallback(GetAirTicketPassengerLstRp rp) {
            GetAirTicketPassengerLstResult[] list = null;

            if (rp.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    var _cityLst = Helper.Utils.GetLookupList("CITY", true, false);
                    list = rp.wLst;
                    list.Foreach(x => {
                        x.wDepartureAirportAndCity = x.wDepartureAirport + _cityLst.FirstOrDefault(item => item.Key == x.wDepartAirportCityCd)?.Title;
                        x.wArrivalAirportAndCity = x.wArrivalAirport + _cityLst.FirstOrDefault(item => item.Key == x.wArrivalAirportCityCd)?.Title;
                        x.wFirstDepartureAirportAndCity = x.wFirstDepartureAirport + _cityLst.FirstOrDefault(item => item.Key == x.wFirstDepartAirportCityCd)?.Title;
                        x.wLastAirportAndCity = x.wLastAirport + _cityLst.FirstOrDefault(item => item.Key == x.wLastCityCd)?.Title;
                        x.wRefNoAndSeqNo = x.wRefNo + "-" + x.wSeqNo.Value.ToString("D3");
                    });

                    string _sort = UcPagerVM.SortParam ?? "";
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

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
            }

            return list;
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true,
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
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
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitDt",
                    pControl = SearchControl.Date,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtDebitDate,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 3,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 4,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRefNo",
                    pControl = SearchControl.Text1,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryPassengerRefNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCName",
                    pControl = SearchControl.Text2,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryCName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFlightType",
                    pControl = SearchControl.UcList1,
                    pSeq = 7,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = FlightTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryFlightType,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEName",
                    pControl = SearchControl.Text3,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryEName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEnglishPinyin",
                    pControl = SearchControl.Text4,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryEnglishPinyin
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIDType",
                    pControl = SearchControl.UcList2,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IDTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIDType,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIDNo",
                    pControl = SearchControl.Text5,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryIDNo
                });

            //_spvm.SearchPanelModel.Add(
            //    new SearchPanelModel {
            //        pName = "pDepartureAirportRid",
            //        pControl = SearchControl.UcList3,
            //        pSeq = 12,
            //        pVisibility = true,
            //        pParentPanel = ParentPanel.NormalPanel,
            //        pUcList_ItemList = DepartureAirportLst.ToList(),
            //        pUcList_ItemListName = Lang.txtQueryDepartureAirport,
            //        pUcList_SelectionMode = SelectionMode.Single,
            //        pUcList_ShowType = UcListShowType.ComboBox
            //    });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pDepartureAirportRid",
                   pControl = SearchControl.AutoCompleteTextBox2,
                   pSeq = 12,
                   pVisibility = true,
                   pAutoCompleteProvider = DepartureAirportLst.ToList(),
                   pParentPanel = ParentPanel.NormalPanel,
                   pAutoComplete_Text = Lang.txtQueryDepartureAirport,
               });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTakeOffDt",
                    pControl = SearchControl.Date2,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryTakeOffDt,
                    pDateIsShowDate = true
                });

            //_spvm.SearchPanelModel.Add(
            //    new SearchPanelModel {
            //        pName = "pArrivalnDepartAirportRid",
            //        pControl = SearchControl.UcList4,
            //        pSeq = 14,
            //        pVisibility = true,
            //        pParentPanel = ParentPanel.NormalPanel,
            //        pUcList_ItemList = ArrivalnDepartAirportLst.ToList(),
            //        pUcList_ItemListName = Lang.txtQueryArrivalnDepartAirport,
            //        pUcList_SelectionMode = SelectionMode.Single,
            //        pUcList_ShowType = UcListShowType.ComboBox
            //    });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pName = "pArrivalnDepartAirportRid",
                  pControl = SearchControl.AutoCompleteTextBox3,
                  pSeq = 14,
                  pVisibility = true,
                  pAutoCompleteProvider = ArrivalnDepartAirportLst.ToList(),
                  pParentPanel = ParentPanel.NormalPanel,
                  pAutoComplete_Text = Lang.txtQueryArrivalnDepartAirport,
              });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pArrivalnTakeOffDt",
                    pControl = SearchControl.Date3,
                    pSeq = 17,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtLastTakeOffDt,
                    pDateIsShowDate = true
                });

            //_spvm.SearchPanelModel.Add(
            //    new SearchPanelModel {
            //        pName = "pArrivalAirportRid",
            //        pControl = SearchControl.UcList5,
            //        pSeq = 16,
            //        pVisibility = true,
            //        pParentPanel = ParentPanel.NormalPanel,
            //        pUcList_ItemList = ArrivalAirportLst.ToList(),
            //        pUcList_ItemListName = Lang.txtQueryArrivalAirport,
            //        pUcList_SelectionMode = SelectionMode.Single,
            //        pUcList_ShowType = UcListShowType.ComboBox
            //    });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pArrivalAirportRid",
                    pControl = SearchControl.AutoCompleteTextBox1,
                    pSeq = 16,
                    pVisibility = true,
                    pAutoCompleteProvider = ArrivalAirportLst.ToList(),
                    pParentPanel = ParentPanel.NormalPanel,
                    pAutoComplete_Text = Lang.txtQueryArrivalAirport,
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pArrivalDt",
                    pControl = SearchControl.Date4,
                    pSeq = 15,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryArrivalDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDepartFlightNo",
                    pControl = SearchControl.Text7,
                    pSeq = 18,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryDepartFlightNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pClassCd",
                    pControl = SearchControl.UcList6,
                    pSeq = 19,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ClassCdLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryClassCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsCompAcc",
                    pControl = SearchControl.UcList7,
                    pSeq = 20,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsCompAccLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsCompAcc,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList8,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 21,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList9,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 22,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }
        #endregion
    }
}
