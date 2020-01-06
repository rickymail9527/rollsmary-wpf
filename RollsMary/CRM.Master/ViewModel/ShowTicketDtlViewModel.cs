using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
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
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    class ShowTicketDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            if (__UcCreateDateVM != null) {
                __UcCreateDateVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowTicketDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        private UcDateViewModel __UcCreateDateVM;
        public UcDateViewModel UcCreateDateVM {
            get {
                if (__UcCreateDateVM == null) {
                    __UcCreateDateVM = new UcDateViewModel();
                    __UcCreateDateVM.IsShowYear = false;
                    __UcCreateDateVM.IsShowYearMth = false;
                    __UcCreateDateVM.IsShowDateText = false;
                    __UcCreateDateVM.IsShowDate = true;
                    __UcCreateDateVM.IsShowTime = true;
                }
                return __UcCreateDateVM;
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
            }
        }
        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }


        #region Constructor
        public ShowTicketDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            ShowResultData = new GetShow_MasterResult();

        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private bool _isVisibleCnt;
        private char __isFullDay;
        private char __haveTicket;
        private string __wHeaderTitle;
        private string __createdBy;
        private bool _isHiddenCnt;
        private bool __isSelectedItem;
        private long ShowRowID;
        private ICommand _addTicketPrice;
        private ICommand _editTicketPrice;
        private ICommand _removeTicketPrice;
        private DateTime __startDateTime;
        private GetShow_MasterResult __showResultData;
        private ObservableCollection<Option> __statusLst;
        private List<Option> __regionLst;
        private List<Option> __categoryLst;
        private ObservableCollection<GetShowTicketPriceByShowIDResult> __lvData;
        private ObservableCollection<GetShowTicketPriceByShowIDResult> __lvDataTemp;
        private List<GetShowTicketPriceByShowIDResult> __deletedList;
        GetShowTicketPriceByShowIDResult GetShowResult;
        private GetShow_MasterResult _oldShowResult;
        private int _ticketPriceListCount = 0;
        #endregion private properties

        #region Public Properties
        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }
        public string CreatedBy {
            get {
                return __createdBy;
            }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }
        public char IsFullDay {
            get {
                return __isFullDay;
            }
            set {
                Set(() => IsFullDay, ref __isFullDay, value);
                if (IsFullDay.Equals('Y')) {
                    UcCreateDateVM.IsShowTime = false;
                    UcCreateDateVM.wTime = Convert.ToDateTime("00:00:00");
                } else {
                    UcCreateDateVM.IsShowTime = true;
                }
            }
        }
        public char HaveTicket {
            get {
                return __haveTicket;
            }
            set {
                Set(() => HaveTicket, ref __haveTicket, value);
            }
        }
        public bool IsVisibleCnt {
            get {
                return _isVisibleCnt;
            }
            set {
                Set(() => IsVisibleCnt, ref _isVisibleCnt, value);
                this.IsHiddenCnt = !value;
            }
        }
        public bool IsHiddenCnt {
            get {
                return _isHiddenCnt;
            }
            set {
                Set(() => IsHiddenCnt, ref _isHiddenCnt, value);
            }

        }
        public DateTime StartDateTime {
            get {
                return __startDateTime;
            }
            set {
                Set(() => StartDateTime, ref __startDateTime, value);
                ShowResultData.wEndDt = StartDateTime;
            }

        }
        public bool IsSelectedItem {
            get {
                return __isSelectedItem;
            }
            set {
                Set(() => IsSelectedItem, ref __isSelectedItem, value);
            }
        }
        public ICommand AddTicketPrice {
            get {
                if (_addTicketPrice == null) {
                    _addTicketPrice = new RelayCommand(() => AddTicketPrices());//new RelayCommand<object>((param) => AddTicketPrices(param));
                }
                return _addTicketPrice;
            }
        }
        public ICommand EditTicketPrice {
            get {
                if (_editTicketPrice == null) {
                    _editTicketPrice = new RelayCommand<object>((param) => EditTicketPrices(param));
                }
                return _editTicketPrice;
            }
        }
        public ICommand RemoveTicketPrice {
            get {
                if (_removeTicketPrice == null) {
                    _removeTicketPrice = new RelayCommand<object>((param) => Remove(param));
                }
                return _removeTicketPrice;
            }
        }
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }
        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }
        public List<Option> CategoryLst {
            get { return this.__categoryLst; }
            set {
                Set(() => CategoryLst, ref __categoryLst, value);
            }
        }
        public ObservableCollection<GetShowTicketPriceByShowIDResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }
        public List<GetShowTicketPriceByShowIDResult> DeletedList {
            get { return __deletedList; }
            set { Set(() => DeletedList, ref __deletedList, value); }
        }
        public GetShow_MasterResult ShowResultData {
            get { return __showResultData; }
            set {
                Set(() => ShowResultData, ref __showResultData, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHOWTICKETDTL;
            ModuleTitle = "SHOWTICKETDTL";
            TitleName = Lang.ShowTic;
            base.Set_ViewModel();
        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            _oldShowResult = new GetShow_MasterResult();
            DeletedList = new List<GetShowTicketPriceByShowIDResult>();
            lvData = new ObservableCollection<GetShowTicketPriceByShowIDResult>();
            LoadDropDownData();
            CreatedBy = LoginInfo.wUserId;
            IsFullDay = 'N';
            HaveTicket = 'N';
            ShowResultData.wIsExtraName = 'N';
            ShowResultData.wVenue = "MFM";
            ShowResultData.wShowCatCode = "ST";
            ShowResultData.wPerformanceDt = Convert.ToDateTime("00:00:00");
            ShowResultData.wStatus = (char)Status.Active;
            IsActive = true;
            _oldShowResult.wIsExtraName = ShowResultData.wIsExtraName;
            _oldShowResult.wVenue = ShowResultData.wVenue;
            _oldShowResult.wShowCatCode = ShowResultData.wShowCatCode;
            _oldShowResult.wPerformanceDt = ShowResultData.wPerformanceDt;
            _oldShowResult.wStatus = ShowResultData.wStatus;
            _oldShowResult.wPerformanceArea = ShowResultData.wPerformanceArea;
            _oldShowResult.wSupplier = ShowResultData.wSupplier;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                ShowResultData = new GetShow_MasterResult();
                GetShow_MasterResult _showResult = ParamIn.bData as GetShow_MasterResult;
                _oldShowResult = (GetShow_MasterResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_showResult != null) {
                    if (_showResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    ShowResultData.RowID = _showResult.RowID;
                    ShowResultData.wShowName = _showResult.wShowName;
                    StartDateTime = _showResult.wStartDt;
                    ShowResultData.wEndDt = _showResult.wEndDt;
                    ShowResultData.wShowContent = _showResult.wShowContent;
                    ShowResultData.wCrtDt = _showResult.wCrtDt;
                    ShowResultData.wPerformanceDt = _showResult.wPerformanceDt;
                    ShowResultData.wSeqNo = _showResult.wSeqNo;
                    ShowResultData.wVenue = _showResult.wVenue;
                    ShowResultData.wIsFullDay = _showResult.wIsFullDay;
                    IsFullDay = _showResult.wIsFullDay;
                    HaveTicket = _showResult.wHaveTicket;
                    ShowResultData.wIsExtraName = _showResult.wIsExtraName;
                    ShowResultData.wPerformanceArea = _showResult.wPerformanceArea;
                    ShowResultData.wSupplier = _showResult.wSupplier;
                    ShowResultData.wStatus = _showResult.wStatus;
                    ShowResultData.wShowCatCode = _showResult.wShowCatCode;
                    ShowRowID = ShowResultData.RowID;
                    LoadTicketData(_showResult.RowID);
                    UcUpdatedbyVM.wUpdByCName = _showResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _showResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _showResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _showResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcUpdatedbyVM.IsShow = false;
                StartDateTime = DateTime.Today.Date;
                ShowResultData.wEndDt = DateTime.Today.Date;
                _oldShowResult.wEndDt = ShowResultData.wEndDt;
                _oldShowResult.wStartDt = StartDateTime;
                _oldShowResult.wIsFullDay = 'N';
                _oldShowResult.wHaveTicket = 'N';
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(ShowResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(ShowResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            if (ShowResultData.wSupplier > 0) {
                var _supplierLst = Share.Global.OptionLst.TravelAgencyList.GetTravelAgencyLst(includeTerminate: true);
                SelectedSupplier = _supplierLst.FirstOrDefault(item => item.Key == ShowResultData.wSupplier.ToString());
            }

            this.PageActionType = ParamIn.bActionType;
            base.Preload();
        }

        #endregion

        #region Commands
        #region AddTicketPrice Command
        private void AddTicketPrices() {
            if (ShowRowID == 0) {
                ShowMessage(DialogType.Information, Lang.msg_ShowTicket);
                return;
            }
            GetShowResult = new GetShowTicketPriceByShowIDResult();
            ModelBase _param = new ModelBase() { bData = GetShowResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SHOWTICKETPRICEDTL };
            CreatePopup(typeof(ShowTicketPriceDtlView), "", _param, true, ActionType.UPDATE);
            GetShowResult = new GetShowTicketPriceByShowIDResult();
            GetShowResult = _param.bData as GetShowTicketPriceByShowIDResult;
            if (string.IsNullOrWhiteSpace(GetShowResult.wTicketType)) {
                return;
            }
            if (lvData == null)
                lvData = new ObservableCollection<GetShowTicketPriceByShowIDResult>();
            GetShowResult.RowID = lvData.Count + 1;
            lvData.Add(GetShowResult);
            if (lvData.Count != _ticketPriceListCount)
                IsDirty = true;
        }
        #endregion
        #region Edit Command
        private void EditTicketPrices(object pRecord) {
            GetShowResult = pRecord as GetShowTicketPriceByShowIDResult;
            GetShowTicketPriceByShowIDResult GetShowResultTemp = new GetShowTicketPriceByShowIDResult();
            __lvDataTemp = lvData;
            ActionType _actionType = ActionType.UPDATE;
            if (GetShowResult.ActionType == "I")
                _actionType = ActionType.INSERT;
            ModelBase _param = new ModelBase() { bRowID = GetShowResult.RowID, bData = GetShowResult, bActionType = _actionType, bFunctionCd = ViewModelCode.SHOWTICKETPRICEDTL };
            ModelBase _oldParam = new ModelBase();
            _oldParam = (ModelBase)RollsMary.Share.Utils.CloneObject(_param); ;
            bool isUpdate = CreatePopup(typeof(ShowTicketPriceDtlView), "", _param, true, ActionType.UPDATE);
            if (_oldParam.bData != _param.bData) {
                IsDirty = true;
                __lvDataTemp.Remove(GetShowResult);
                __lvDataTemp.Add(_param.bData as GetShowTicketPriceByShowIDResult);
            }

            lvData = __lvDataTemp;
        }
        #endregion
        #region Remove Command
        private void Remove(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "SHOWTICKETPRICEDTL");
            }
        }

        private void OnDeleteData(GetShowTicketPriceByShowIDResult pRecord) {
            try {
                GetShowResult = pRecord;
                DeletedList.Add(GetShowResult);
                lvData.Remove(GetShowResult);
                IsDirty = true;
            } catch {

            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetShowTicketPriceByShowIDResult);
        }
        #endregion
        #region Save Command
        public override void Run_SaveCommand() {
            try {
                SaveDataShow();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Result", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion
        #region before_Save
        public override bool Before_SaveCommand() {
            if (!ValiAutoCompleteData()) return false;

            if ((string.IsNullOrEmpty(ShowResultData.wShowName))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wName)));
                return false;
            } else if (StartDateTime == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wStartSellingDate)));
                return false;
            } else if (ShowResultData.wEndDt == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wwEndSellingDate)));
                return false;
            } else if ((string.IsNullOrEmpty(CreatedBy))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wCreatedBy)));
                return false;
            } else if ((string.IsNullOrEmpty(ShowResultData.wVenue))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wVenue)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketPriceDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion
        #endregion

        #region Private Function
        private bool CompareTicketPriceDtl() {

            if (_oldShowResult.wShowContent != ShowResultData.wShowContent)
                return true;
            else if (_oldShowResult.wEndDt != ShowResultData.wEndDt)
                return true;
            else if (_oldShowResult.wIsExtraName != ShowResultData.wIsExtraName)
                return true;
            else if (_oldShowResult.wPerformanceArea != ShowResultData.wPerformanceArea)
                return true;
            else if (_oldShowResult.wSupplier != ShowResultData.wSupplier)
                return true;
            else if (_oldShowResult.wIsFullDay != IsFullDay)
                return true;
            else if (_oldShowResult.wHaveTicket != HaveTicket)
                return true;
            else if (_oldShowResult.wShowName != ShowResultData.wShowName)
                return true;
            else if (_oldShowResult.wPerformanceDt != ShowResultData.wPerformanceDt)
                return true;
            else if (_oldShowResult.wSeqNo != ShowResultData.wSeqNo)
                return true;
            else if (_oldShowResult.wShowCatCode != ShowResultData.wShowCatCode)
                return true;
            else if (_oldShowResult.wStartDt != StartDateTime)
                return true;
            else if (_oldShowResult.wStatus != ShowResultData.wStatus)
                return true;
            else if (_oldShowResult.wVenue != ShowResultData.wVenue)
                return true;

            return false;
        }

        private async void LoadTravelAgency() {
            IsBusy = true;
            try {
                ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
                GetTravelAgencyRp _u = await __repository.GetTravelAgencyAsync(new GetTravelAgencyRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                travelAgencyList.Add(new Option { Title = string.Empty, Key = "-1" });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetTravelAgencyResult result in _u.wLst.Where(obj => obj.wIsShowTic == 'Y'))
                        travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
                TravelAgencyLst = travelAgencyList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Show Ticket Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadTicketData(long pwShowID) {
            IsBusy = true;
            _ticketPriceListCount = 0;
            try {
                GetShowTicketPriceByShowIDRt _rt = new GetShowTicketPriceByShowIDRt() {
                    pWShowID = pwShowID,
                    pwLangcd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetShowTicketPriceByShowIDRp _u = await __repository.GetShowTicketPriceByShowIDAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetShowTicketPriceByShowIDResult[] _lst = _u.wLst;
                        lvData = new ObservableCollection<GetShowTicketPriceByShowIDResult>(_lst);
                        lvData.ToList().ForEach(x => x.ActionType = "U");
                        _ticketPriceListCount = _u.wLst.Length;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadDropDownData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
            CategoryLst = Helper.Utils.GetLookupList("SHOW_CATEGORY").ToList();
            LoadTravelAgency();
        }

        private void SaveDataShow() {
            try {
                if (ShowResultData == null)
                    return;
                List<SetShowDetailsResult> list = new List<SetShowDetailsResult>();
                SetShowDetailsResult _setShowDetailsResult = LoadShowDetailsResult();
                list.Add(_setShowDetailsResult);
                SetShowDetailsRt rt = new SetShowDetailsRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetShowDetailsRp _rp = __repository.SetShowDetails(rt, PageActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp != null && _rp.pShowId > 0)
                        ShowRowID = _rp.pShowId;

                    if (PageActionType == ActionType.INSERT) {
                        PageActionType = ActionType.UPDATE;
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    if (SaveShowTicketPrice()) {
                        ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", "Show Details", ParamIn.bActionType.ToString(), Lang.Msg_SaveSuccess));
                    }

                    _oldShowResult = ShowResultData;
                    _oldShowResult.wStartDt = StartDateTime;
                    _oldShowResult.wIsFullDay = IsFullDay;
                    _oldShowResult.wHaveTicket = HaveTicket;
                    IsDirty = false;
                    IsError = true;

                    LoadTicketData(ShowRowID);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Details", ParamIn.bActionType.ToString(), ex.Message));
            }
        }

        private bool SaveShowTicketPrice() {
            bool flagInsert = true, flagUpdate = true, flagDelete = true;
            if ((lvData.Count > 0) || (DeletedList.Count > 0)) {
                List<GetShowTicketPriceByShowIDResult> list = new List<GetShowTicketPriceByShowIDResult>();
                list = lvData.Where(l => l.ActionType == "I").ToList();
                if (list.Count > 0) {
                    flagInsert = SetShowTicketPrice(list, ActionType.INSERT);
                }
                list = lvData.Where(l => l.ActionType == "U").ToList();
                if (list.Count > 0) {
                    flagUpdate = SetShowTicketPrice(list, ActionType.UPDATE);
                }
                if (DeletedList.Count > 0) {
                    flagDelete = SetShowTicketPrice(DeletedList, ActionType.DELETE);
                }
            }
            return flagInsert && flagUpdate && flagDelete;
        }

        private bool SetShowTicketPrice(List<GetShowTicketPriceByShowIDResult> list, ActionType actionType) {
            List<SetShowTicketPriceResult> _showTicketList = new List<SetShowTicketPriceResult>();
            foreach (var item in list) {
                SetShowTicketPriceResult _setShowTicketPriceResult = new SetShowTicketPriceResult();
                _setShowTicketPriceResult.wCost = item.wCost;
                _setShowTicketPriceResult.RowID = item.RowID;
                _setShowTicketPriceResult.wShowRid = ShowRowID;
                _setShowTicketPriceResult.wAmount = item.wAmount;
                _setShowTicketPriceResult.wCost = item.wCost;
                _setShowTicketPriceResult.wCurrency = item.wCurrCode;
                _setShowTicketPriceResult.wSeqNo = item.wSeqNo;
                _setShowTicketPriceResult.wTicketType = item.wTicketType;
                _setShowTicketPriceResult.wCrtBy = base.UpdateUserRid ?? 0;
                _setShowTicketPriceResult.wCrtDt = DateTime.Now;
                _setShowTicketPriceResult.wUpdBy = base.UpdateUserRid ?? 0;
                _setShowTicketPriceResult.wUpdDt = DateTime.Now;

                _showTicketList.Add(_setShowTicketPriceResult);
            }
            SetShowTicketPriceRt rt = new SetShowTicketPriceRt();
            rt.bIp = LoginInfo.wCurrentIp;
            rt.pLst = _showTicketList.ToArray();
            rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
            rt.bMainCompNo = LoginInfo.wCompMainNo;
            SetShowTicketPriceRp _rp = __repository.SetShowTicketPrice(rt, actionType);
            if (!_rp.msg.Equals("OK")) {
                if (_rp.msg.Contains("DELETE statement conflicted with the REFERENCE constraint")) {
                    ShowMessage(DialogType.Error, Lang.msg_TicketTypeAlreadyInUse);
                    foreach (var item in DeletedList) {
                        lvData.Add(item);
                    }
                    DeletedList = new List<GetShowTicketPriceByShowIDResult>();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Ticket", ParamIn.bActionType.ToString(), _rp.msg));
                }
                return false;
            } else {
                return true;
            }
        }

        private SetShowDetailsResult LoadShowDetailsResult() {
            SetShowDetailsResult result = new SetShowDetailsResult {
                RowID = ShowResultData.RowID,
                wName = ShowResultData.wShowName,
                wVenue = ShowResultData.wVenue,
                wContent = String.IsNullOrEmpty(ShowResultData.wShowContent) ? " " : ShowResultData.wShowContent,
                wStartDate = StartDateTime,
                //wStartDate = ShowResultData.wStartDate,
                wEndDate = ShowResultData.wEndDt,
                wIsExtraName = ShowResultData.wIsExtraName,
                wPerformanceArea = string.IsNullOrWhiteSpace(ShowResultData.wPerformanceArea) ? string.Empty : ShowResultData.wPerformanceArea,
                wSupplier = ShowResultData.wSupplier,
                wIsFullDay = IsFullDay,
                wHaveTicket = HaveTicket,
                wPerformanceDt = ShowResultData.wPerformanceDt,
                wSeqNo = ShowResultData.wSeqNo,
                wShowCatCode = ShowResultData.wShowCatCode,
                wStatus = ShowResultData.wStatus,
                wCrtDt = DateTime.Now,
                wCrtBy = base.UpdateUserRid ?? 0,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now
            };
            return result;
        }

        private bool ValiAutoCompleteData() {
            //供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                    if (TravelAgencyLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = TravelAgencyLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            return true;
        }

        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ShowResultData = new GetShow_MasterResult();
                LoadDropDownData();
                lvData = new ObservableCollection<GetShowTicketPriceByShowIDResult>();
            }

            base.Run_ResetCommand();
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                List<SetShowDetailsResult> list = new List<SetShowDetailsResult>();
                SetShowDetailsResult _setShowDetailsResult = LoadShowDetailsResult();
                list.Add(_setShowDetailsResult);

                SetShowDetailsRt rt = new SetShowDetailsRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetShowDetailsRp _rp = __repository.SetShowDetails(rt, ActionType.DELETE);
                if (_rp.msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Delete", ex.Message));
            }

        }
        #endregion
    }
}

