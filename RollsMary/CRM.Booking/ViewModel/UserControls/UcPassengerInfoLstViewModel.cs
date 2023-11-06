using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class UcPassengerInfoLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPassengerInfoLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region FIELD
        private IBookingRepository __repository;
        private string __passengerType;
        private string __statusKey = string.Empty;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };

                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private bool __isHeliPassenger;
        public bool IsHeliPassenger {
            get { return __isHeliPassenger; }
            set { Set(() => IsHeliPassenger, ref __isHeliPassenger, value); }
        }

        private bool __isPrivatePlanePassenger;
        public bool IsPrivatePlanePassenger {
            get { return __isPrivatePlanePassenger; }
            set { Set(() => IsPrivatePlanePassenger, ref __isPrivatePlanePassenger, value); }
        }

        private bool __isVisaPassenger;
        public bool IsVisaPassenger {
            get { return __isVisaPassenger; }
            set { Set(() => IsVisaPassenger, ref __isVisaPassenger, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<GetPassengerDetailListByType_BookingResult> __passengerInfoLstResultData;
        public ObservableCollection<GetPassengerDetailListByType_BookingResult> PassengerInfoLstResultData {
            get { return __passengerInfoLstResultData; }
            set { Set(() => PassengerInfoLstResultData, ref __passengerInfoLstResultData, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editPassengerInfoCmd;
        public ICommand EditPassengerInfoCmd {
            get { return __editPassengerInfoCmd ?? (__editPassengerInfoCmd = new RelayCommand<object>((param) => EditPassengerInfo(param))); }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get { return __deletePassengerInfocmd ?? (__deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerDetails(param))); }
        }
        public RelayCommand ShowClientColumnCommand { get; private set; }

        private bool __VisClientColumn = false;

        public bool VisClientColumn {
            get { return __VisClientColumn; }
            set { Set(() => VisClientColumn, ref __VisClientColumn, value); }
        }

        public RelayCommand ShowDocNoColumnCommand { get; private set; }

        private bool __VisDocNoColumn = false;

        public bool VisDocNoColumn {
            get { return __VisDocNoColumn; }
            set { Set(() => VisDocNoColumn, ref __VisDocNoColumn, value); }
        }

        #endregion

        #region CONSTRUCTOR
        public UcPassengerInfoLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            ShowClientColumnCommand = new RelayCommand(OnShowClientColumnCommand);
            ShowDocNoColumnCommand = new RelayCommand(OnShowDocNoColumnCommand);
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGHELIPASSENGERINFOLST;
            ModuleTitle = "BOOKINGHELIPASSENGERINFOLST";
            TitleName = Lang.typeHELICOPTERPASSENGERINFODTL_Core;

            base.Set_ViewModel();
        }

        private void SetViewModelForPrivatePlane() {
            FunctionCd = ViewModelCode.PRIVATEPLANEPASSENGERLIST;
            ModuleTitle = "BOOKINGPRIVATEPLANEPASSENGERINFOLST";
            TitleName = Lang.typePRIVATEPLANEPASSENGERINFODTL_Core;

            __passengerType = "PP";
            IsHeliPassenger = false;
            IsVisaPassenger = false;
            IsPrivatePlanePassenger = true;
        }

        private void SetViewModelForHeli() {
            FunctionCd = ViewModelCode.BOOKINGHELIPASSENGERINFOLST;
            ModuleTitle = "BOOKINGHELIPASSENGERINFOLST";
            TitleName = Lang.typeHELICOPTERPASSENGERINFODTL_Core;

            __passengerType = "HELI";
            IsHeliPassenger = true;
            IsPrivatePlanePassenger = false;
            IsVisaPassenger = false;
        }

        private void SetViewModelForVisa() {
            FunctionCd = ViewModelCode.VISAAPPLICATIONPASSENGERLIST;
            ModuleTitle = "BOOKINGVISAAPPLICATIONPASSENGERLIST";
            TitleName = Lang.typeVISAAPPLICATIONPASSENGERLIST_Core;

            __passengerType = "VISA";
            IsPrivatePlanePassenger = false;
            IsHeliPassenger = false;
            IsVisaPassenger = true;
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            if (ParamIn?.bFunctionCd == ViewModelCode.PRIVATEPLANEPASSENGERLIST)
                SetViewModelForPrivatePlane();
            else if (ParamIn?.bFunctionCd == ViewModelCode.BOOKINGHELIPASSENGERINFOLST)
                SetViewModelForHeli();
            else if (ParamIn?.bFunctionCd == ViewModelCode.VISAAPPLICATIONPASSENGERLIST)
                SetViewModelForVisa();

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            __statusKey = SearchPanelVM.UcList1VM.Key == " " ? null : SearchPanelVM.UcList1VM.Key;
            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetPassengerDetailListByType_BookingResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && (pFunctionCd == ViewModelCode.PRIVATEPLANEPASSENGERLIST|| pFunctionCd == ViewModelCode.VISAAPPLICATIONPASSENGERLIST || pFunctionCd == ViewModelCode.BOOKINGHELIPASSENGERINFOLST)) {
                if (pParam.bType == "ShowClientColumn") {
                    VisClientColumn = true;
                    return;
                }

                if (pParam.bType == "ShowDocNoColumn") {
                    VisDocNoColumn = true;
                    return;
                }

            } else if (pParam.bData is GetPassengerDetailListByType_BookingResult) {
                OnDeleteData(pParam.bData as GetPassengerDetailListByType_BookingResult);
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
        #endregion

        #region ASYNC CALL
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => System.Threading.Thread.Sleep(500),
                        () => _statusLst = this.LoadStatus());
                });

                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            if (ParamIn?.bFunctionCd == ViewModelCode.VISAAPPLICATIONPASSENGERLIST) {
                return Helper.Utils.GetLookupList("VISA_PASSENGER_STATUS");
            } else {
                return Helper.Utils.GetLookupList("HELICOPTER_TICKET_STATUS");
            }
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    PassengerInfoLstResultData = new ObservableCollection<GetPassengerDetailListByType_BookingResult>(list);
                    UcPagerVM.RecordCount = PassengerInfoLstResultData.FirstOrDefault().wRecordCount ?? 0;

                    SearchPanelVM?.ShowShortSearchPanel();
                } else {
                    PassengerInfoLstResultData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetPassengerDetailListByTypeRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetPassengerDetailListByTypeRt {
                pType = __passengerType,
                pStatus = string.IsNullOrEmpty(__statusKey) ? "" : __statusKey,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPassengerDetailListByType(_rt);
        }

        private GetPassengerDetailListByType_BookingResult[] LoadDataCallback(GetPassengerDetailListByTypeRp _rp) {
            GetPassengerDetailListByType_BookingResult[] list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region Function
        private async void EditPassengerInfo(object pRecord) {
            GetPassengerDetailListByType_BookingResult result = pRecord as GetPassengerDetailListByType_BookingResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;

            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = await GetPassengerData(result);
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void DeletePassengerDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGHELIPASSENGERINFOLST");
            }
        }

        private async void OnDeleteData(GetPassengerDetailListByType_BookingResult result) {
            try {
                this.IsBusy = true;
                // To Update Passenger detail if it is from Passenger Detail List UI.

                string _status = (IsHeliPassenger || IsVisaPassenger) ? "DL" : "T";
                if (result.wStatusCode == "A")
                    _status = "T";

                var resultList = new[] {
                    new GetPassengerDetailsResult {
                            RowID = result.RowID,
                            wBookingRid = result.wBookingRid,
                            wStatus = "T",
                            wPassengerBookingStatus = _status,
                            wPassengerSeqNo = result.wPassengerSeqNo,
                            wUpdDt = result.wUpdDt,
                            wUpdBy = (long)LoginInfo.wUserRid,
                            wType = result.wType,
                            wIsWaiting = 'N',
                            wCancelBy = (long)LoginInfo.wUserRid,
                            wCancelReasonCd = string.Empty,
                            wOtherReason = string.Empty
                        }
                };

                ParamIn.bActionType = ActionType.DELETE;
                SetPassengerDetailsRt rt = new SetPassengerDetailsRt();
                rt.pLst = resultList;
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = await Task.Factory.StartNew(() => __repository.SetPassengerDetails(rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Passenger Info Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service Passenger  Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private async Task<UcPassengerInfoModel> GetPassengerData(GetPassengerDetailListByType_BookingResult result) {
            var _passenger = new UcPassengerInfoModel();
            if (result != null) {
                _passenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult();
                _passenger.BookingRefNo = result.wBookingRefNo;
                _passenger.GetPassengerDetailsResult.wRefNo = result.wRefNo;
                _passenger.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _passenger.GetPassengerDetailsResult.wAccount = result.wAccount;
                _passenger.GetPassengerDetailsResult.RowID = result.RowID;
                _passenger.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _passenger.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;
                _passenger.GetPassengerDetailsResult.wRemark = result.wRemark;
                _passenger.GetPassengerDetailsResult.wCrtBy = result.wCrtBy;
                _passenger.GetPassengerDetailsResult.wCrtDt = result.wCrtDt;
                _passenger.GetPassengerDetailsResult.wUpdDt = result.wUpdDt;
                _passenger.GetPassengerDetailsResult.wUpdBy = result.wUpdBy;
                _passenger.GetPassengerDetailsResult.wType = result.wType;
                _passenger.GetPassengerDetailsResult.wRouteRid = (long)result.wRouteRid;
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                _passenger.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                _passenger.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _passenger.GetPassengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                _passenger.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _passenger.GetPassengerDetailsResult.wOtherReason = result.wOtherReason;
                _passenger.GetPassengerDetailsResult.wChangeOrderCount = result.wChangeOrderCount;
                _passenger.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;

                var _rp = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingRid = result.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    var bookingResult = _rp.wLst.FirstOrDefault();
                    _passenger.wDebitDt = bookingResult.wDebitDt;
                    _passenger.wExpDt = bookingResult.wExpDt;
                }

                if (__passengerType == "PP")
                    _passenger.BookingType = BookingType.PRIVATEPLANE;
                else if (__passengerType == "HELI") {
                    _passenger.PassengerBookingStatus = result.wStatusCode;
                    _passenger.BookingType = BookingType.HELI;

                    var _rt = new GetBookingHeliByBookingRidRt() {
                        pBookingRid = result.wBookingRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _heliRp = await Task.Factory.StartNew(() => __repository.GetBookingHeliByBookingRid(_rt));
                    if (_heliRp.msg == "OK" && _heliRp.wLst?.Length > 0) {
                        var bookingHeliData = _heliRp.wLst.First();
                        _passenger.GetPassengerDetailsResult.wPassengerBookingStatus = bookingHeliData.wBookingStatus;
                        _passenger.BookingStatus = bookingHeliData.wBookingStatus;
                        _passenger.wRouteRid = bookingHeliData.wRouteRid;
                        _passenger.wDepartDt = bookingHeliData.wDepartDt;
                        _passenger.wTicketPrice = bookingHeliData.wUnitAmt;
                        _passenger.wHandlingFee = bookingHeliData.wHandlingFee;
                        _passenger.IsCharteredFlight = bookingHeliData.wIsCharteredFlight == 'Y';
                    }
                } else if (__passengerType == "VISA") {
                    _passenger.GetPassengerDetailsResult.wApplicationType = result.wApplicationType;
                    _passenger.GetPassengerDetailsResult.wApplicationStatus = result.wApplicationStatus;
                    _passenger.GetPassengerDetailsResult.wAmount = result.wAmount;
                    _passenger.GetPassengerDetailsResult.wCost = result.wCost;
                    _passenger.BookingType = BookingType.VISA;
                }
                _passenger.BookingRid = result.wBookingRid;
                _passenger.IsPassengerType = true;
                _passenger.PassengerBookingStatus = result.wStatusCode;
                _passenger.GetPassengerDetailsResult.wPassengerBookingStatus = result.wStatusCode;
                _passenger.GetPassengerDetailsResult.wStatus = result.wStatus;
                _passenger.GetPassengerDetailsResult.wType = __passengerType;
                _passenger.ReqAgentCodeIn = result.wDebitAgentCodeIn.TryParse<long>();
                _passenger.ReqAgentCode = result.wAgentCodeIn;

            }

            return _passenger;
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
             new SearchPanelModel {
                 pControl = SearchControl.UcList1,
                 pUcList_ItemListName = Lang.wStatus,
                 pVisibility = true,
                 pSeq = 1,
                 pParentPanel = ParentPanel.NormalPanel,
                 pUcList_ItemList = StatusLst.ToList(),
                 pUcList_SelectionMode = SelectionMode.Single,
                 pUcList_ShowType = UcListShowType.ComboBox,
             });

            return _spvm;
        }

        private void OnShowClientColumnCommand() {

            if (!VisClientColumn) {
                if (ParamIn?.bFunctionCd == ViewModelCode.PRIVATEPLANEPASSENGERLIST) {
                    SearchStr = "預訂 - 私人飛機乘客資料 - 客戶";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PRIVATEPLANEPASSENGERLIST, bType = "ShowClientColumn" }, ViewModelCode.PRIVATEPLANEPASSENGERLIST);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.VISAAPPLICATIONPASSENGERLIST) {
                    SearchStr = "預訂 - 簽證客戶資料 - 客戶";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.VISAAPPLICATIONPASSENGERLIST, bType = "ShowClientColumn" }, ViewModelCode.VISAAPPLICATIONPASSENGERLIST);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.BOOKINGHELIPASSENGERINFOLST) {
                    SearchStr = "預訂 - 直昇機票乘客資料 - 客戶";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.BOOKINGHELIPASSENGERINFOLST, bType = "ShowClientColumn" }, ViewModelCode.BOOKINGHELIPASSENGERINFOLST);
                }

                SearchStr = "";
                return;
            }
            
        }

        private void OnShowDocNoColumnCommand() {


            if (!VisDocNoColumn) {
                if (ParamIn?.bFunctionCd == ViewModelCode.PRIVATEPLANEPASSENGERLIST) {
                    SearchStr = "預訂 - 私人飛機乘客資料 - 證件號碼";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PRIVATEPLANEPASSENGERLIST, bType = "ShowDocNoColumn" }, ViewModelCode.PRIVATEPLANEPASSENGERLIST);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.VISAAPPLICATIONPASSENGERLIST) {
                    SearchStr = "預訂 - 簽證客戶資料 - 證件號碼";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.VISAAPPLICATIONPASSENGERLIST, bType = "ShowDocNoColumn" }, ViewModelCode.VISAAPPLICATIONPASSENGERLIST);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.BOOKINGHELIPASSENGERINFOLST) {
                    SearchStr = "預訂 - 直昇機票乘客資料 - 證件號碼";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.BOOKINGHELIPASSENGERINFOLST, bType = "ShowDocNoColumn" }, ViewModelCode.BOOKINGHELIPASSENGERINFOLST);
                }

                SearchStr = "";
                return;
            }

        }
        #endregion
    }
}
