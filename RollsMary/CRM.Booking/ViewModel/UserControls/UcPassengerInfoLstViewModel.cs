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
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPassengerInfoLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private IBookingRepository __repository;
        private string __passengerType;
        private string __statusKey = string.Empty;

        public UcPassengerInfoLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGHELIPASSENGERINFOLST;
            ModuleTitle = "BOOKINGHELIPASSENGERINFOLST";
            TitleName = Lang.typeHELICOPTERPASSENGERINFODTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.PRIVATEPLANEPASSENGERLIST) {
                SetViewModelForPrivatePlane();
                __passengerType = "PP";
                IsHeliPassenger = IsVisaPassenger = false;
                // __spvm.SearchPanelModel[0].pUcList_ItemList = new List<Option>(CommonStatusLst);
                //LoadData();
            } else if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.BOOKINGHELIPASSENGERINFOLST) {
                SetViewModelForHeli();
                __passengerType = "HELI";
                IsHeliPassenger = true;
                IsPrivatePlanePassenger = IsVisaPassenger = false;
                StatusLst = new ObservableCollection<Option>(Helper.Utils.GetLookupList("HELICOPTER_TICKET_STATUS"));
                __spvm.SearchPanelModel[0].pUcList_ItemList = StatusLst.ToList();
                //LoadData();
            } else if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.VISAAPPLICATIONPASSENGERLIST) {
                SetViewModelForVisa();
                __passengerType = "VISA";
                IsPrivatePlanePassenger = IsHeliPassenger = false;
                StatusLst = new ObservableCollection<Option>(Helper.Utils.GetLookupList("VISA_PASSENGER_STATUS"));
                __spvm.SearchPanelModel[0].pUcList_ItemList = StatusLst.ToList();
                //LoadData();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetPassengerDetailListByType_BookingResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region Command

        #region Reset Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __statusKey = " ";
            LoadData();
            base.Run_ResetCommand();
        }
        #endregion

        #region Search Command
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __statusKey = __spvm.UcList1VM.Key == " " ? null : __spvm.UcList1VM.Key;
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion

        #region Edit Command
        private ICommand __editPassengerInfoCmd;
        public ICommand EditPassengerInfoCmd {
            get {
                if (__editPassengerInfoCmd == null) {
                    __editPassengerInfoCmd = new RelayCommand<object>((param) => EditPassengerInfo(param));
                }
                return __editPassengerInfoCmd;
            }
        }

        private async void EditPassengerInfo(object pRecord) {
            GetPassengerDetailListByType_BookingResult result = pRecord as GetPassengerDetailListByType_BookingResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;

            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = await DoSetupPassengerInfoDetails(result);
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }
        #endregion

        #region Delete Command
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
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGHELIPASSENGERINFOLST");
            }
        }


        private void OnDeleteData(GetPassengerDetailListByType_BookingResult pRecord) {
            GetPassengerDetailListByType_BookingResult result = pRecord;
            // To Update Passenger detail if it is from Passenger Detail List UI.

            string _status = (IsHeliPassenger || IsVisaPassenger) ? "DL" : "T";
            if (result.wStatusCode == "A")
                _status = "T";

            List<SetPassengerDetailsResult> resultList = new List<SetPassengerDetailsResult>();
            resultList.Add(
                    new SetPassengerDetailsResult {
                        RowID = result.RowID,
                        wBookingRid = result.wBookingRid,
                        wStatus = "T",
                        wPassengerBookingStatus = _status,
                        wPassengerSeqNo = result.wPassengerSeqNo,
                        wUpdDt = result.wUpdDt,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wType = result.wType,//PASSENGER_TYPE.PRIVATE_PLANE,
                        wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth,
                        wIsWaiting = 'N',
                        wRefRid = result.wRefRid,
                        wCancelBy = (long)LoginInfo.wUserRid,
                        wCancelReasonCd = string.Empty,
                        wOtherReason = string.Empty
                    });

            ParamIn.bActionType = ActionType.DELETE;
            SetPassengerDetailsRt rt = new SetPassengerDetailsRt();
            rt.pLst = resultList.ToArray();
            rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
            rt.bMainCompNo = LoginInfo.wCompMainNo;
            SetPassengerDetailsRp _rp = __repository.SetPassengerDetails(rt, ParamIn.bActionType);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Passenger Info Details", ParamIn.bActionType.ToString(), _rp.msg));
            }
            LoadData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetPassengerDetailListByType_BookingResult);
        }
        #endregion
        #endregion

        #endregion

        #region Data Binding
        private bool __isHeliPassenger;
        public bool IsHeliPassenger {
            get { return this.__isHeliPassenger; }
            set {
                Set(() => IsHeliPassenger, ref __isHeliPassenger, value);
                RaisePropertyChanged("IsHeliPassenger");
            }
        }

        private bool __isPrivatePlanePassenger;
        public bool IsPrivatePlanePassenger {
            get { return this.__isPrivatePlanePassenger; }
            set {
                Set(() => IsPrivatePlanePassenger, ref __isPrivatePlanePassenger, value);
                RaisePropertyChanged("IsPrivatePlanePassenger");
            }
        }

        private bool __isVisaPassenger;
        public bool IsVisaPassenger {
            get { return this.__isVisaPassenger; }
            set {
                Set(() => IsVisaPassenger, ref __isVisaPassenger, value);
                RaisePropertyChanged("IsVisaPassenger");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __commonStatusLst;
        public ObservableCollection<Option> CommonStatusLst {
            get { return this.__commonStatusLst; }
            set {
                Set(() => CommonStatusLst, ref __commonStatusLst, value);
                RaisePropertyChanged("CommonStatusLst");
            }
        }

        private ObservableCollection<GetPassengerDetailListByType_BookingResult> __passengerInfoLstResultData;
        public ObservableCollection<GetPassengerDetailListByType_BookingResult> PassengerInfoLstResultData {
            get { return __passengerInfoLstResultData; }
            set { Set(() => PassengerInfoLstResultData, ref __passengerInfoLstResultData, value); }
        }
        #endregion

        #region Function
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                PassengerInfoLstResultData = new ObservableCollection<GetPassengerDetailListByType_BookingResult>(list);
                __UcPagerVM.RecordCount = PassengerInfoLstResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (PassengerInfoLstResultData != null)
                    PassengerInfoLstResultData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetPassengerDetailListByType_BookingResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetPassengerDetailListByTypeRt {
                pwType = __passengerType,
                pwStatus = string.IsNullOrEmpty(__statusKey) ? "" : __statusKey,
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetPassengerDetailListByTypeAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        return response.wLst;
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

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("HELICOPTER_TICKET_STATUS");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCommonStatus() {
            IsBusy = true;
            try {
                CommonStatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetViewModelForPrivatePlane() {
            FunctionCd = ViewModelCode.PRIVATEPLANEPASSENGERLIST;
            ModuleTitle = "BOOKINGPRIVATEPLANEPASSENGERINFOLST";
            TitleName = Lang.typePRIVATEPLANEPASSENGERINFODTL_Core;
            IsPrivatePlanePassenger = true;
        }

        private void SetViewModelForHeli() {
            FunctionCd = ViewModelCode.BOOKINGHELIPASSENGERINFOLST;
            ModuleTitle = "BOOKINGHELIPASSENGERINFOLST";
            TitleName = Lang.typeHELICOPTERPASSENGERINFODTL_Core;
            IsHeliPassenger = true;
        }

        private void SetViewModelForVisa() {
            FunctionCd = ViewModelCode.VISAAPPLICATIONPASSENGERLIST;
            ModuleTitle = "BOOKINGVISAAPPLICATIONPASSENGERLIST";
            TitleName = Lang.typeVISAAPPLICATIONPASSENGERLIST_Core;
            IsVisaPassenger = true;
        }

        private async Task<UcPassengerInfoModel> DoSetupPassengerInfoDetails(GetPassengerDetailListByType_BookingResult result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            if (result != null) {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.BookingRefNo = result.wBookingRefNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRefNo = result.wRefNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAccount = result.wAccount;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = result.RowID;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPrivatePlaneBookingId = result.wPrivatePlaneBookingId;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocRid = result.wPersonTravelDocRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRemark = result.wRemark;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = result.wCrtBy;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = result.wCrtDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wUpdDt = result.wUpdDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wUpdBy = result.wUpdBy;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wType = result.wType;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRefRid = result.wRefRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRouteRid = (long)result.wRouteRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason = result.wOtherReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount = result.wChangeOrderCount;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;
                GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = result.wBookingRid });
                GetBookingResult bookingResult = null;
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    bookingResult = _rp.wLst.FirstOrDefault();
                    _ucPassengerInfoModel.wDebitDt = bookingResult.wDebitDt;
                    _ucPassengerInfoModel.wExpDt = bookingResult.wExpDt;
                }

                if (__passengerType == "PP")
                    _ucPassengerInfoModel.BookingType = BookingType.PRIVATEPLANE;
                else if (__passengerType == "HELI") {
                    _ucPassengerInfoModel.BookingClientStatus = result.wStatusCode;
                    _ucPassengerInfoModel.BookingType = BookingType.HELI;
                    GetBookingHeliRt _rt = new GetBookingHeliRt() {
                        pBookingStatus = string.Empty,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRefRid = result.wBookingRid
                    };

                    GetBookingHeliRp _bookingHeliDetails = await __repository.GetBookingHeliAsync(_rt);
                    GetBookingHeliResult bookingHeliData = null;
                    if (_bookingHeliDetails.msg.Equals("OK") && _bookingHeliDetails.wRecordCount > 0 && _bookingHeliDetails.wLst != null && _bookingHeliDetails.wLst.Length > 0) {
                        bookingHeliData = _bookingHeliDetails.wLst[0];
                        _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus = bookingHeliData.wBookingStatus;
                        _ucPassengerInfoModel.BookingStatus = bookingHeliData.wBookingStatus;
                        _ucPassengerInfoModel.wRouteRid = bookingHeliData.wRouteRid;
                        _ucPassengerInfoModel.wDepartDt = bookingHeliData.wDepartDt;
                        _ucPassengerInfoModel.wTicketPrice = bookingHeliData.wUnitAmt;
                        _ucPassengerInfoModel.wHandlingFee = bookingHeliData.wHandlingFee;
                        _ucPassengerInfoModel.IsCharteredFlight = bookingHeliData.wIsCharteredFlight == 'Y';
                    }
                } else if (__passengerType == "VISA") {
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationType = result.wApplicationType;
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus = result.wApplicationStatus;
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount = result.wAmount;
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wCost = result.wCost;
                    _ucPassengerInfoModel.BookingType = BookingType.VISA;
                }
                _ucPassengerInfoModel.BookingRid = result.wBookingRid;
                _ucPassengerInfoModel.IsPassengerType = true;
                _ucPassengerInfoModel.BookingClientStatus = result.wStatusCode;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus = result.wStatusCode;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = result.wStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wType = __passengerType;
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt32(result.wDebitAgentCodeIn);
                _ucPassengerInfoModel.ReqAgentCode = result.wAgentCodeIn;

            }
            return _ucPassengerInfoModel;
        }

        #endregion

        #region UC
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();
                    LoadCommonStatus();

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList1,
                         pUcList_ItemListName = Lang.wStatus,
                         pVisibility = true,
                         pSeq = 1,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = StatusLst.ToList(),
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox,
                     });
                }
                return __spvm;
            }
        }
        #endregion

        #region UcPagerVM
        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
