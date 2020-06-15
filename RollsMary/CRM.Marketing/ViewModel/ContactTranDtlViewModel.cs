using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {
    public class ContactTranDtlViewModel : ViewModelBase {
        public override void Cleanup() {

            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }

            if (__contactTranResultData != null) {
                __contactTranResultData.PropertyChanged -= __contactTranResultData_PropertyChanged;
                __contactTranResultData = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ContactTranDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMarketingRepository _repository;
        //#endregion private properties

        private ObservableCollection<Option> __statusLst;
        private GetContactTranResult __contactTranResultData;
        private CRM.Share.ShareService.GetTaskSheetLst_BaseRt __taskSheetLstRt;
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        private string _oldApproverName;
        private long _oldApproverID;
        #endregion

        #region "getter / setter"
        //private UcUserViewModel __ucUserVM;
        //public UcUserViewModel UcUserVM {
        //    get {
        //        if (__ucUserVM == null) {
        //            __ucUserVM = new UcUserViewModel();
        //            __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
        //        }
        //        return __ucUserVM;
        //    }
        //}

        //private void __ucUserVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
        //    if (e.PropertyName == "wUsrRid") {
        //        if (ContactTranResultData != null) {
        //            ContactTranResultData.wUsrRid = __ucUserVM.wUsrRid ?? 0;
        //        }
        //    } else if (e.PropertyName == "wDeptCd") {
        //        if (DepartmentLst != null) {
        //            var _q = DepartmentLst.Where(q => q.Key == __ucUserVM.wDeptCd);
        //            if (_q.Any()) {
        //                ContactTranResultData.wDeptCd = __ucUserVM.wDeptCd;
        //            }
        //        }
        //    }
        //}

        #endregion
        private ObservableCollection<Option> __ContactTranTypeLst;
        public ObservableCollection<Option> ContactTranTypeLst {
            get { return this.__ContactTranTypeLst; }
            set {
                Set(() => ContactTranTypeLst, ref __ContactTranTypeLst, value);
            }
        }

        private ObservableCollection<Option> __ContactTranStatusLst;
        public ObservableCollection<Option> ContactTranStatusLst {
            get { return this.__ContactTranStatusLst; }
            set {
                Set(() => ContactTranStatusLst, ref __ContactTranStatusLst, value);
            }
        }
        private ObservableCollection<Option> __adviceRefNoLst;
        public ObservableCollection<Option> AdviceRefNoLst {
            get { return this.__adviceRefNoLst; }
            set {
                Set(() => AdviceRefNoLst, ref __adviceRefNoLst, value);
            }
        }

        public ObservableCollection<Option> DepartmentLst {
            get {
                return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCRMCode);
            }
        }

        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        public GetContactTranResult ContactTranResultData {
            get {
                return __contactTranResultData;
            }
            set {
                Set(() => ContactTranResultData, ref __contactTranResultData, value);
            }
        }

        private ObservableCollection<GetContactTranParticipantLstResult> __ParticipantLstResultData;
        public ObservableCollection<GetContactTranParticipantLstResult> ParticipantLstResultData {
            get { return this.__ParticipantLstResultData; }
            set {
                Set(() => ParticipantLstResultData, ref __ParticipantLstResultData, value);
            }
        }

        private ObservableCollection<GetContactTranUsrLstResult> __UsrLstResultData;
        public ObservableCollection<GetContactTranUsrLstResult> UsrLstResultData {
            get { return this.__UsrLstResultData; }
            set {
                Set(() => UsrLstResultData, ref __UsrLstResultData, value);
            }
        }

        private ObservableCollection<MarketingService.GetDocumentByRefTable_MarketingResult> __DocumentLstResultData;
        public ObservableCollection<MarketingService.GetDocumentByRefTable_MarketingResult> DocumentLstResultData {
            get { return this.__DocumentLstResultData; }
            set {
                Set(() => DocumentLstResultData, ref __DocumentLstResultData, value);
            }
        }
        public ObservableCollection<Option> PurposeLst {
            get {
                return new ObservableCollection<Option>(from q in SysInfo.mCRMDBLookup
                                                        where q.wType == "CONTACT_PURPOSE" && q.wStatus == 'A'
                                                        orderby q.wSeqNo
                                                        select new Option() {
                                                            Key = q.wCode,
                                                            Title = q.wTitle
                                                        });
            }
        }

        private ObservableCollection<Option> __periodLst;
        public ObservableCollection<Option> PeriodLst {
            get { return this.__periodLst; }
            set {
                Set(() => PeriodLst, ref __periodLst, value);
            }
        }

        private ObservableCollection<Option> __approverLst;
        public ObservableCollection<Option> ApproverLst {
            get { return this.__approverLst; }
            set {
                Set(() => ApproverLst, ref __approverLst, value);
                this.ApproverProvider = new Provider.ContactTranApproverSuggestionProvider(value?.Select(item => new Option { Key = item.Key, Title = item.Title }));
            }
        }

        private Provider.ContactTranApproverSuggestionProvider __approverProvider;
        public Provider.ContactTranApproverSuggestionProvider ApproverProvider {
            get { return __approverProvider; }
            set { Set(() => ApproverProvider, ref __approverProvider, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                this.RegionSuggestionProvider = new Provider.RegionSuggestionProvider(value);
            }
        }
        private Provider.RegionSuggestionProvider __regionSuggestionProvider;
        public Provider.RegionSuggestionProvider RegionSuggestionProvider {
            get { return __regionSuggestionProvider; }
            private set { Set(() => RegionSuggestionProvider, ref __regionSuggestionProvider, value); }
        }
        public List<CurrencyModel> CurrCodeResult {
            get {
                return SysInfo.CurrencyList;
            }
        }
        private string __departureName;
        public string DepartureName {
            get { return this.__departureName; }
            set {
                Set(() => DepartureName, ref __departureName, value);
            }
        }
        private string __adviceRefNoName;
        public string AdviceRefNoName {
            get { return this.__adviceRefNoName; }
            set {
                Set(() => AdviceRefNoName, ref __adviceRefNoName, value);
            }
        }
        private string __approverName;
        public string ApproverName {
            get { return this.__approverName; }
            set {
                Set(() => ApproverName, ref __approverName, value);
            }
        }
        private string __regionName;
        public string RegionName {
            get { return this.__regionName; }
            set {
                Set(() => RegionName, ref __regionName, value);
            }
        }


        public CRM.Share.ShareService.GetTaskSheetLst_BaseRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                return __ucTaskSheetLstViewModel ?? (__ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel());
            }
        }

        public double _UsageTime;
        public double UsageTime {
            get {
                return _UsageTime;
            }
            set {
                Set(() => UsageTime, ref _UsageTime, value);
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
                RaisePropertyChanged("IsVisAddMode");
            }
        }

        private Visibility __IsVisCancelRemark;
        public Visibility IsVisCancelRemark {
            get { return __IsVisCancelRemark; }
            set {
                Set(() => IsVisCancelRemark, ref __IsVisCancelRemark, value);
                RaisePropertyChanged("IsVisCancelRemark");
            }
        }
        private Dictionary<string, object> __categoryLst;

        public Dictionary<string, object> CategoryLst {
            get {
                return __categoryLst;
            }
            set {
                Set(() => CategoryLst, ref __categoryLst, value);
            }
        }

        private Dictionary<string, object> __selectedCategoryItems;
        public Dictionary<string, object> SelectedCategoryItems {
            get {
                return __selectedCategoryItems;
            }
            set {
                Set(() => SelectedCategoryItems, ref __selectedCategoryItems, value);
                this.RaisePropertyChanged(nameof(IsSubCategoryVisible));
            }
        }

        private Dictionary<string, object> __subCategoryLst;

        public Dictionary<string, object> SubCategoryLst {
            get { return __subCategoryLst; }
            set { Set(() => SubCategoryLst, ref __subCategoryLst, value); }
        }

        private Dictionary<string, object> __selectedSubCategoryItems;
        public Dictionary<string, object> SelectedSubCategoryItems {
            get { return __selectedSubCategoryItems; }
            set { Set(() => SelectedSubCategoryItems, ref __selectedSubCategoryItems, value); }
        }

        public Visibility IsSubCategoryVisible {
            get {
                var _isSubCategoryVisible = this.SelectedCategoryItems?.Values.Contains("09") == true ? Visibility.Visible : Visibility.Collapsed;

                if (_isSubCategoryVisible != Visibility.Visible)
                    SelectedSubCategoryItems = null;

                return _isSubCategoryVisible;
            }
        }

        private ICommand __newParticipantCmd;
        public ICommand AddParticipantCmd {
            get {
                if (__newParticipantCmd == null) {
                    __newParticipantCmd = new RelayCommand(() => NewParticipantDtl());
                }
                return __newParticipantCmd;
            }
        }


        private ICommand __editParticipantGrid;
        public ICommand editParticipantGrid {
            get {
                if (__editParticipantGrid == null) {
                    __editParticipantGrid = new RelayCommand<object>((param) => EditParticipantData(param));
                }
                return __editParticipantGrid;
            }
        }

        private void EditParticipantData(object pRecord) {
            GetContactTranParticipantLstResult _rec = pRecord as GetContactTranParticipantLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_CONTACTTRANPARTICIPANTDTL, bRowID = (pRecord as GetContactTranParticipantLstResult).RowID };
            CreatePopup(typeof(ContactTranParticipantDtlView), "", _param, true, _param.bActionType);
            LoadParticipantData();
        }

        private ICommand __newUsrCmd;
        public ICommand AddUsrCmd {
            get {
                if (__newUsrCmd == null) {
                    __newUsrCmd = new RelayCommand(() => NewUsrDtl());
                }
                return __newUsrCmd;
            }
        }

        private void NewUsrDtl() {
            ModelBase _param = new ModelBase() { bData = new ContactTranUsrDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "CorpEventGuestDetail";
            _param.bData = ContactTranResultData;
            _param.bRowID = ContactTranResultData.RowID;
            _param.bRefNo = ContactTranResultData.wRefNo;
            CreatePopup(typeof(ContactTranUsrDtlView), "", _param, true, ActionType.INSERT);
            LoadUsrData();
        }

        private ICommand __editUsrCmd;
        public ICommand EditUsrCmd {
            get {
                if (__editUsrCmd == null) {
                    __editUsrCmd = new RelayCommand<object>((param) => EditUsrData(param));
                }
                return __editUsrCmd;
            }
        }

        private void EditUsrData(object pRecord) {
            GetContactTranUsrLstResult _rec = pRecord as GetContactTranUsrLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_CONTACTTRANUSRDTL, bRowID = (pRecord as GetContactTranUsrLstResult).RowID };
            CreatePopup(typeof(ContactTranUsrDtlView), "", _param, true, _param.bActionType);
            LoadUsrData();
        }

        private ICommand __newDocumentCmd;
        public ICommand AddDocumentCmd {
            get {
                if (__newDocumentCmd == null) {
                    __newDocumentCmd = new RelayCommand(() => NewDocumentDtl());
                }
                return __newDocumentCmd;
            }
        }

        private void NewDocumentDtl() {
            //ModelBase _param = new ModelBase() { bData = new PopupUploadFileView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            //_param.bPageActionType = "PopupUploadFile";
            //_param.bData = ContactTranResultData;
            //_param.bRowID = ContactTranResultData.RowID;
            //_param.bRefNo = ContactTranResultData.wRefNo;
            //CreatePopup(typeof(PopupUploadFileView), "", _param, true, ActionType.INSERT);
            CreatePopup("CRM.Share.dll",
                                  "CRM.Share.View.Popup.PopupUploadFileView",
                                  "",
                                  new UploadFileModel() {
                                      wRefRID = ContactTranResultData.RowID.ToString(),
                                      wRefTable = "eContactTran",
                                      wType = "PHOTO",
                                      wCategory = "Customer",
                                      pShowType = FileType.PHOTO | FileType.PASSPORT | FileType.ID | FileType.VISA | FileType.APPLICATION | FileType.APPLICATION | FileType.SIGNATURE | FileType.DOC | FileType.ASSET | FileType.OTHER
                                  },
                                  true,
                                  ActionType.INSERT);
            LoadDocumentData();
        }

        private ICommand __editDocumentCmd;
        public ICommand EditDocumentCmd {
            get {
                if (__editDocumentCmd == null) {
                    __editDocumentCmd = new RelayCommand<object>((param) => EditDocumentData(param));
                }
                return __editDocumentCmd;
            }
        }

        private ICommand __deleteDocumentCmd;
        public ICommand DeleteDocumentCmd {
            get {
                if (__deleteDocumentCmd == null) {
                    __deleteDocumentCmd = new RelayCommand<object>((param) => DeleteDocumentData(param));
                }
                return __deleteDocumentCmd;
            }
        }
        private ICommand __updateTimeCommand;

        public ICommand UpdateTimeCommand {
            get {
                if (__updateTimeCommand == null) {
                    __updateTimeCommand = new RelayCommand<object>((param) => UpdateTime());
                }
                return __updateTimeCommand;
            }
        }
        private void UpdateTime() {
            //1.全日 = 00:00:00 ~23:59:59
            //2.早餐 = 07:00:00 ~11:00:00
            //3.午餐 = 11:00:00 ~15:00:00
            //4.晚餐 = 18:00:00 ~23:00:00
            var _period = ContactTranResultData?.wPeriod.ToUpper();
            if (_period == "FULL") {
                ContactTranResultData.wDateFrom = DateTime.Now.Date;
                ContactTranResultData.wDateTo = DateTime.Now.Date.AddDays(1).AddSeconds(-1);
            } else if (_period == "BREAKFAST") {
                ContactTranResultData.wDateFrom = DateTime.Now.Date.AddHours(7);
                ContactTranResultData.wDateTo = DateTime.Now.Date.AddHours(11);
            } else if (_period == "LUNCH") {
                ContactTranResultData.wDateFrom = DateTime.Now.Date.AddHours(11);
                ContactTranResultData.wDateTo = DateTime.Now.Date.AddHours(15);
            } else if (_period == "DINNER") {
                ContactTranResultData.wDateFrom = DateTime.Now.Date.AddHours(18);
                ContactTranResultData.wDateTo = DateTime.Now.Date.AddHours(23);
            }
            // 約會週期為空時，不需要把時間自動設置為當前時間
            //else {
            //    ContactTranResultData.wDateFrom = DateTime.Now;
            //    ContactTranResultData.wDateTo = DateTime.Now;
            //}
        }

        private Option __selectedDeparture;
        public Option SelectedDeparture {
            get { return this.__selectedDeparture; }
            set {
                Set(() => SelectedDeparture, ref __selectedDeparture, value);
                if (ContactTranResultData != null) { ContactTranResultData.wDeptCd = value != null ? value.Key : string.Empty; }
                if (!string.IsNullOrEmpty(value?.Key)) {
                    var tempAllUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(value.Key, "", LoginInfo.wUsrSysLang);
                    if (tempAllUsersLists?.Count() > 0) {
                        ApproverLst = new ObservableCollection<Option>(tempAllUsersLists.Where(x => x.wStatus == "ACTIVE").Select(lst => new Option { Key = lst.RowID.ToString(), Title = lst.wCName }));
                    }
                }
            }
        }
        private Option __selectedAdviceRefNo;
        public Option SelectedAdviceRefNo {
            get { return this.__selectedAdviceRefNo; }
            set {
                Set(() => SelectedAdviceRefNo, ref __selectedAdviceRefNo, value);
                if (ContactTranResultData != null) { ContactTranResultData.wAdviceRid = value != null ? Convert.ToInt64(value.Key) : 0; }
            }
        }
        private Option __selectedApprover;
        public Option SelectedApprover {
            get { return this.__selectedApprover; }
            set {
                Set(() => SelectedApprover, ref __selectedApprover, value);
                if (ContactTranResultData != null) {
                    ContactTranResultData.wApprover = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }
        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return this.__selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (ContactTranResultData != null) { ContactTranResultData.wRegion = value != null ? value.Key : string.Empty; }
            }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private void EditDocumentData(object pRecord) {
            MarketingService.GetDocumentByRefTable_MarketingResult _rec = pRecord as MarketingService.GetDocumentByRefTable_MarketingResult;
            //ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_CONTACTTRANUSRDTL, bRowID = (pRecord as GetDocumentByRefTable_MarketingResult).RowID };

            UploadFileModel model = new UploadFileModel();
            model.wFile = _rec.wDocName + "." + _rec.wDocExt;
            model.wRefRID = _rec.wRefRID.ToString();
            model.wDesc = _rec.wDesc;
            model.wCategory = _rec.wCategory;
            model.RowID = _rec.RowID;
            model.wStatus = _rec.wStatus;
            model.wType = _rec.wType;
            model.wFileName = _rec.wDocName;
            model.wFileExt = _rec.wDocExt;
            model.wRefTable = _rec.wRefTable;
            model.pShowType = FileType.PHOTO | FileType.PASSPORT | FileType.ID | FileType.VISA | FileType.APPLICATION | FileType.APPLICATION | FileType.SIGNATURE | FileType.DOC | FileType.ASSET | FileType.OTHER;
            CreatePopup("CRM.Share.dll",
                       "CRM.Share.View.Popup.PopupUploadFileView",
                       "",
                       model,
                       true,
                       ActionType.EDIT);
            //CreatePopup(typeof(PopupUploadFileView), "", _param, true, _param.bActionType);
            LoadDocumentData();
        }

        private void DeleteDocumentData(object pRecord) {
            MarketingService.GetDocumentByRefTable_MarketingResult _rec = pRecord as MarketingService.GetDocumentByRefTable_MarketingResult;
            Check_ActionCodeProcess("DELETE", new ModelBase { bActionType = ActionType.DELETE, bRowID = _rec.RowID, bData = _rec }, ViewModelCode.CONTACTPOPUPUPLOADFILE);
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bRowID);
        }

        private async void OnDeleteData(long pRowID) {

            IsBusy = true;
            try {
                List<GetDocumentByRowID_MarketingResult> agentDocLst = new List<GetDocumentByRowID_MarketingResult>();
                agentDocLst.Add(new GetDocumentByRowID_MarketingResult() {
                    RowID = pRowID,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wRefTable = "",
                    wRefRID = 0,//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                    wStatus = ' ',
                    wType = "",//FileType.DOC.ToString(),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = "",
                    wDesc = "",
                    wDocExt = "",
                    wDocName = "",
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wSysRemark = LoginInfo.wCompNo.ToString()
                });

                MarketingService.SetDocumentRp _rtn = new MarketingService.SetDocumentRp();
                MarketingService.SetDocumentRt rt = new MarketingService.SetDocumentRt() {
                    bActionType = 'D',
                    pDocumentModel = agentDocLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rtn = await _repository.SetDocumentAsync(rt);

                if (_rtn.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    LoadDocumentData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        private void NewParticipantDtl() {
            ModelBase _param = new ModelBase() { bData = new ContactTranParticipantDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "CorpEventGuestDetail";
            _param.bData = ContactTranResultData;
            _param.bRowID = ContactTranResultData.RowID;
            _param.bRefNo = ContactTranResultData.wRefNo;
            CreatePopup(typeof(ContactTranParticipantDtlView), "", _param, true, ActionType.INSERT);
            LoadParticipantData();

        }
        private async void LoadParticipantData() {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {

                    // OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326
                    //if ((ParamIn.bData as GetContactTranLstResult) != null || ContactTranResultData != null) {

                    GetContactTranParticipantLstRt _rt = new GetContactTranParticipantLstRt() {
                        pContactTranRid = ContactTranResultData == null ? ParamIn.bRowID : ContactTranResultData.RowID,
                        bLangCd = LoginInfo.wUsrSysLang,
                        pStatus = 'A',
                        bPageSize = int.MaxValue,
                        bPageNum = 1,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetContactTranParticipantLstRp _u = await _repository.GetContactTranParticipantLstAsync(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {

                            GetContactTranParticipantLstResult[] _lst = _u.wLst;
                            ParticipantLstResultData = new ObservableCollection<GetContactTranParticipantLstResult>(_lst);
                        } else {
                            if (ParticipantLstResultData != null)
                                ParticipantLstResultData.Clear();
                            //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                    //}
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }


        }

        private async void LoadUsrData() {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {

                    // OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326
                    //if ((ParamIn.bData as GetContactTranLstResult) != null || ContactTranResultData != null) {
                    GetContactTranUsrLstRt _rt = new GetContactTranUsrLstRt() {
                        pContactTranRid = ContactTranResultData == null ? ParamIn.bRowID : ContactTranResultData.RowID,
                        bLangCd = LoginInfo.wUsrSysLang,
                        pStatus = 'A',
                        bPageSize = int.MaxValue,
                        bPageNum = 1,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetContactTranUsrLstRp _u = await _repository.GetContactTranUsrLstAsync(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {

                            GetContactTranUsrLstResult[] _lst = _u.wLst;
                            UsrLstResultData = new ObservableCollection<GetContactTranUsrLstResult>(_lst);
                        } else {
                            if (UsrLstResultData != null)
                                UsrLstResultData.Clear();
                            //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                }
                //}

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }


        }

        private async void LoadDocumentData() {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    // OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326
                    //if ((ParamIn.bData as GetContactTranLstResult) != null || ContactTranResultData != null) {
                    MarketingService.GetDocumentByRefTableRt _rt = new MarketingService.GetDocumentByRefTableRt() {
                        pRefRID = ContactTranResultData == null ? ParamIn.bRowID : ContactTranResultData.RowID,
                        pRefTable = "eContactTran",
                        pType = "",
                        bPageSize = int.MaxValue,
                        bPageNum = 1,
                        bIp = LoginInfo.wCurrentIp
                    };
                    MarketingService.GetDocumentByRefTableRp _u = await _repository.GetDocumentByRefTableAsync(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {

                            MarketingService.GetDocumentByRefTable_MarketingResult[] _lst = _u.pLst;
                            DocumentLstResultData = new ObservableCollection<MarketingService.GetDocumentByRefTable_MarketingResult>(_lst);
                        } else {
                            if (DocumentLstResultData != null)
                                DocumentLstResultData.Clear();
                            //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                    //}
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }


        }
        public ContactTranDtlViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_CONTACTTRANDTL;
            ModuleTitle = TitleName = Lang.typeCRM_CONTACTTRANDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            IsVisAddMode = Visibility.Collapsed;
            IsVisCancelRemark = Visibility.Collapsed;
            LoadContactTranStatus();
            LoadAdviceRefNoLst();
            LoadRegionLst();
            LoadCategoryLst();
            LoadSubCategoryLst();
            LoadPeriodLst();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsVisAddMode = Visibility.Visible;

                if (ParamIn.bRowID > 0) {
                    TaskSheetLstRt.pRelatedRid = ParamIn.bRowID;
                    TaskSheetLstRt.pRelatedType = "eContactTran";
                    LoadData(ParamIn.bRowID);
                    LoadParticipantData();
                    LoadUsrData();
                    LoadDocumentData();
                }
            } else {
                IsVisAddMode = Visibility.Collapsed;
                ContactTranResultData = new GetContactTranResult() {
                    wExpAmountCurrCode = LoginInfo.wCurrCode,
                    wExpAmount = 0,
                    wContactStatus = "PENDING",
                    wRemark = "",
                    wIsFullDay = 'N',
                    wStatus = 'A',
                    wPeriod = string.Empty
                };
                ContactTranResultData.wDateFrom = DateTime.Now;
                ContactTranResultData.wDateTo = DateTime.Now;
                ContactTranResultData.wRegion = "MFM";
                ContactTranResultData.wDeptCd = LoginInfo.wDept;
                if (RegionLst?.Count > 0 && ContactTranResultData.wRegion != null) {
                    SelectedRegion = RegionLst.FirstOrDefault(obj => obj.Key == ContactTranResultData.wRegion);
                }
                if (DepartmentLst?.Count > 0 && ContactTranResultData.wDeptCd != null) {
                    SelectedDeparture = DepartmentLst.FirstOrDefault(obj => obj.Key == ContactTranResultData.wDeptCd);
                }
                ContactTranResultData.PropertyChanged += __contactTranResultData_PropertyChanged;
            }

            base.Preload();
        }

        //private void _UcDateVMFromPropertyChanged(object sender, PropertyChangedEventArgs e) {
        //    if (UcDateVMFrom.wDateTime.HasValue) {
        //        ContactTranResultData.wDateFrom = UcDateVMFrom.wDateTime.Value;
        //    } else if (UcDateVMFrom.wDate.HasValue) {
        //        ContactTranResultData.wDateFrom = UcDateVMFrom.wDate.Value;
        //    }

        //    if (ContactTranResultData.wDateFrom > ContactTranResultData.wDateTo) {
        //        ShowMessage(DialogType.Warning, Lang.global_msgWarnDateFromLargerThanDateTo);
        //    }
        //    UsageTime = (ContactTranResultData.wDateTo - ContactTranResultData.wDateFrom).TotalHours;
        //}

        //private void _UcDateVMToPropertyChanged(object sender, PropertyChangedEventArgs e) {
        //    if (UcDateVMTo.wDateTime.HasValue) {
        //        ContactTranResultData.wDateTo = UcDateVMTo.wDateTime.Value;
        //    } else if (UcDateVMTo.wDate.HasValue) {
        //        ContactTranResultData.wDateTo = UcDateVMTo.wDate.Value;
        //    }
        //    UsageTime = (ContactTranResultData.wDateTo - ContactTranResultData.wDateFrom).TotalHours;
        //}



        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            //部門
            if (SelectedDeparture == null) {
                if (!string.IsNullOrWhiteSpace(DepartureName) && DepartmentLst?.Count > 0) {
                    if (DepartmentLst.Count(obj => obj.Title == DepartureName) == 0) {
                        DepartureName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                        return false;
                    } else {
                        SelectedDeparture = DepartmentLst.FirstOrDefault(dl => dl.Title == DepartureName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartureName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DepartureName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }
            //需求意見編號 
            if (SelectedAdviceRefNo == null) {
                if (!string.IsNullOrWhiteSpace(AdviceRefNoName) && AdviceRefNoLst?.Count > 0) {
                    if (AdviceRefNoLst.Count(obj => obj.Title == AdviceRefNoName) == 0) {
                        AdviceRefNoName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtAdviceRefNo)));
                        return false;
                    } else {
                        SelectedAdviceRefNo = AdviceRefNoLst.FirstOrDefault(dl => dl.Title == AdviceRefNoName);
                    }
                } else if (!string.IsNullOrWhiteSpace(AdviceRefNoName) && (AdviceRefNoLst == null || AdviceRefNoLst.Count == 0)) {
                    AdviceRefNoName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtAdviceRefNo)));
                    return false;
                }
            }
            //批准經理
            if (SelectedApprover == null && (ApproverName != _oldApproverName)) {
                if (!string.IsNullOrWhiteSpace(ApproverName) && ApproverLst?.Count > 0) {
                    if (ApproverLst.Count(obj => obj.Title == ApproverName) == 0) {
                        ApproverName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtApproveManager)));
                        return false;
                    } else {
                        SelectedApprover = ApproverLst.FirstOrDefault(dl => dl.Title == ApproverName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ApproverName) && (ApproverLst == null || ApproverLst.Count == 0)) {
                    ApproverName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtApproveManager)));
                    return false;
                }
            }
            //地區 
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionLst?.Count > 0) {
                    if (RegionLst.Count(obj => obj.Title == RegionName) == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtArea)));
                        return false;
                    } else {
                        SelectedRegion = RegionLst.FirstOrDefault(dl => dl.Title == RegionName);
                    }
                } else if (!string.IsNullOrWhiteSpace(RegionName) && (RegionLst == null || RegionLst.Count == 0)) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtArea)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wContactTypeName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wContactTypeName)));
                return false;
            } else if (string.IsNullOrEmpty(ContactTranResultData.wLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wLocation)));
                return false;
            } else if (string.IsNullOrEmpty(ContactTranResultData.wDeptCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDepartment)));
                return false;
            } else if (SelectedCategoryItems == null || SelectedCategoryItems?.Count() <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtType)));
                return false;
            } else if (string.IsNullOrEmpty(ContactTranResultData.wRegion)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtArea)));
                return false;
            } else if (string.IsNullOrEmpty(ContactTranResultData.wContactStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wContactTranStatus)));
                return false;
            } else if (ContactTranResultData.wDateFrom.ToString() == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtStartDate)));
                return false;
            } else if (ContactTranResultData.wDateTo.ToString() == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtEnddate)));
                return false;
            } else if (ContactTranResultData.wDateFrom > ContactTranResultData.wDateTo) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrDateRange);
                return false;
            }
            UsageTime = (ContactTranResultData.wDateTo - ContactTranResultData.wDateFrom).TotalHours;

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            SetContactTran();
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            SetContactTran();
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            DelData();
            base.Run_DelCommand();
        }

        private async void DelData() {
            try {

                SetContactTranRt pRt = new SetContactTranRt() { bIp = LoginInfo.wCurrentIp };
                pRt.wLst = new GetContactTranResult[] { ContactTranResultData };
                pRt.bActionType = Utils.ParseActionType(ActionType.DELETE);

                SetContactTranRp _rp = await _repository.SetContactTranAsync(pRt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Contact Tran Details", ParamIn.bActionType.ToString(), _rp.msg));

                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    base.Run_CloseCommand(true);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Contact Tran Details", ParamIn.bActionType.ToString(), ex.Message));

            }
        }
        private ICommand _downloadDocumentCmd;
        public ICommand DownloadDocumentCmd {
            get {
                if (_downloadDocumentCmd == null) {
                    _downloadDocumentCmd = new RelayCommand<object>((param) => OnDownloadDocumentCmd(param));
                }
                return _downloadDocumentCmd;
            }
        }

        private void OnDownloadDocumentCmd(object pRecord) {
            MarketingService.GetDocumentByRefTable_MarketingResult _rec = pRecord as MarketingService.GetDocumentByRefTable_MarketingResult;
            //var dialog = new SaveFileDialog {
            //    DefaultExt = "." + _rec.wDocExt,
            //    Filter = "JPG Images|*.jpg|Png Image (.png)|*.png ",
            //    FilterIndex = 1
            //};
            // 2019-04-16: OP#27288，docx的檔案下載後會變成.jpg
            var dialog = new SaveFileDialog {
                DefaultExt = "." + _rec.wDocExt,
                Filter = string.IsNullOrWhiteSpace(_rec.wDocExt) ? string.Empty : $"*.{_rec.wDocExt}|*.{_rec.wDocExt}",
                FilterIndex = 1,
                FileName = _rec.wDocName //默认文件名
            };
            if (dialog.ShowDialog() ?? false) {
                //WriteableBitmap _wb = new WriteableBitmap((grdImage.Background as ImageBrush).ImageSource as BitmapSource);
                MemoryStream _ms = new MemoryStream(_rec.wFileData.Bytes);
                //WriteableBitmap _wb = PictureDecoder.DecodeJpeg(stream);
                //MemoryStream _ms = Share.Utils.JpgEncode(_wb, 100);
                //var bytes = AcsUtils.ToByteArray(new WriteableBitmap(img.Source as BitmapSource));
                using (var stream = dialog.OpenFile()) {
                    var writer = new BinaryWriter(stream);
                    writer.Write(_ms.ToArray());
                }
            }
        }

        private async void SaveData() {
            try {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    ContactTranResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    ContactTranResultData.wCrtDt = DateTime.Now;
                    ContactTranResultData.wCompNo = LoginInfo.wCompNo;
                }

                ContactTranResultData.wUpdBy = base.UpdateUserRid ?? 0;
                ContactTranResultData.wUpdDt = DateTime.Now;

                SetContactTranRt pRt = new SetContactTranRt() { bIp = LoginInfo.wCurrentIp, bMainCompNo = LoginInfo.wCompNo };
                pRt.wLst = new GetContactTranResult[] { ContactTranResultData };
                pRt.bActionType = Utils.ParseActionType(ParamIn.bActionType);

                foreach (var item in pRt.wLst) {
                    item.wFromDt = item.wDateFrom.ToString(ConstantString.STR_DATETIME);
                    item.wToDt = item.wDateTo.ToString(ConstantString.STR_DATETIME);
                    item.wAssistantDate = item.wAssistantDt?.ToString(ConstantString.STR_DATETIME);
                    item.wApproverDate = item.wApproverDt?.ToString(ConstantString.STR_DATETIME);
                }
                SetContactTranRp _rp = await _repository.SetContactTranAsync(pRt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Contact Tran Details", ParamIn.bActionType.ToString(), _rp.msg));

                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        LoadData(_rp.wLst.FirstOrDefault().RowID);
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = (long)_rp.wLst[0].RowID;
                    TaskSheetLstRt.pRelatedType = "eContactTran";
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Contact Tran Details", ParamIn.bActionType.ToString(), ex.Message));

            }


        }
        #endregion

        #region private Function
        private async void LoadData(long pRowID) {
            GetContactTranRt _rt = new GetContactTranRt {
                pRowID = pRowID,
                bIp = LoginInfo.wCurrentIp
            };
            GetContactTranRp _u = await _repository.GetContactTranAsync(_rt);

            if (_u.msg == "OK") {
                if (_u.wLst != null) {
                    ContactTranResultData = _u.wLst;

                    if (!string.IsNullOrEmpty(ContactTranResultData.wFromDt))
                        ContactTranResultData.wDateFrom = Convert.ToDateTime(ContactTranResultData.wFromDt);
                    if (!string.IsNullOrEmpty(ContactTranResultData.wToDt))
                        ContactTranResultData.wDateTo = Convert.ToDateTime(ContactTranResultData.wToDt);
                    if (!string.IsNullOrEmpty(ContactTranResultData.wAssistantDate))
                        ContactTranResultData.wAssistantDt = Convert.ToDateTime(ContactTranResultData.wAssistantDate);
                    if (!string.IsNullOrEmpty(ContactTranResultData.wApproverDate))
                        ContactTranResultData.wApproverDt = Convert.ToDateTime(ContactTranResultData.wApproverDate);
                    if (ContactTranResultData.wApprover > 0)
                        _oldApproverID = ContactTranResultData.wApprover;

                    __contactTranResultData.PropertyChanged += __contactTranResultData_PropertyChanged;
                    if (DepartmentLst?.Count > 0 && ContactTranResultData.wDeptCd != null) {
                        SelectedDeparture = DepartmentLst.FirstOrDefault(obj => obj.Key == ContactTranResultData.wDeptCd);
                    }
                    if (AdviceRefNoLst?.Count > 0 && ContactTranResultData.wAdviceRid > 0) {
                        SelectedAdviceRefNo = AdviceRefNoLst.FirstOrDefault(obj => obj.Key == ContactTranResultData.wAdviceRid.ToString());
                    }
                    if (ApproverLst?.Count > 0 && ContactTranResultData.wApprover > 0) {
                        SelectedApprover = ApproverLst.FirstOrDefault(obj => obj.Key == ContactTranResultData.wApprover.ToString());
                    }
                    if (RegionLst?.Count > 0 && ContactTranResultData.wRegion != null) {
                        SelectedRegion = RegionLst.FirstOrDefault(obj => obj.Key == ContactTranResultData.wRegion);
                    }
                    if (ContactTranResultData != null && ContactTranResultData.wDateTo != null && ContactTranResultData.wDateFrom != null && (ContactTranResultData.wDateTo > ContactTranResultData.wDateFrom))
                        UsageTime = (ContactTranResultData.wDateTo - ContactTranResultData.wDateFrom).TotalHours;

                    if (ContactTranResultData.wStatus == 'T') {
                        IsActive = false;
                    }
                    if (SelectedApprover == null && _oldApproverID > 0) {
                        ApproverName = LoginInfo.wUsrSysLang == "zh-TW" ? ContactTranResultData.CName : ContactTranResultData.EName;
                    }
                    if (SelectedApprover == null && _oldApproverID > 0) {
                        ContactTranResultData.wApprover = _oldApproverID;
                    }
                    _oldApproverName = LoginInfo.wUsrSysLang == "zh-TW" ? ContactTranResultData.CName : ContactTranResultData.EName;
                    //給類型賦值 
                    if (!string.IsNullOrEmpty(ContactTranResultData?.wCategoryCd) && CategoryLst?.Count > 0) {
                        string[] arrTemp = ContactTranResultData.wCategoryCd.Split(',');
                        var _items = new Dictionary<string, object>();
                        for (int i = 0; i < arrTemp.Length; i++) {
                            if (CategoryLst.Count(x => x.Value.ToString() == arrTemp[i]) > 0)
                                _items.Add(CategoryLst.FirstOrDefault(x => x.Value.ToString() == arrTemp[i]).Key.ToString(), arrTemp[i]);
                        }
                        SelectedCategoryItems = _items;
                    }

                    //給副類型賦值 
                    if (!string.IsNullOrEmpty(ContactTranResultData.wSubCategoryCd) && SubCategoryLst?.Count > 0) {
                        string[] arrTemp = ContactTranResultData.wSubCategoryCd.Split(',');
                        var _items = new Dictionary<string, object>();
                        for (int i = 0; i < arrTemp.Length; i++) {
                            if (SubCategoryLst.Count(x => x.Value.ToString() == arrTemp[i]) > 0)
                                _items.Add(SubCategoryLst.FirstOrDefault(x => x.Value.ToString() == arrTemp[i]).Key.ToString(), arrTemp[i]);
                        }
                        SelectedSubCategoryItems = _items;
                    }

                    IsVisCancelRemark = ContactTranResultData.wContactStatus == "CANCELLED" ? Visibility.Visible : Visibility.Collapsed;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + Environment.NewLine + _u.msg);
            }
        }

        private void LoadContactTranStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _contactTranStatusLst = new ObservableCollection<Option>();
                //_contactTranStatusLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup?.Count > 0) {
                    foreach (var result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "CONTACT_TRAN_STATUS"))
                        _contactTranStatusLst.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
                ContactTranStatusLst = _contactTranStatusLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }
        private void LoadPeriodLst() {
            try {
                ObservableCollection<Option> _periodLst = new ObservableCollection<Option>();
                _periodLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup?.Count > 0) {
                    foreach (var result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "CONTACT_PERIOD" && obj.wStatus == 'A'))
                        _periodLst.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
                PeriodLst = _periodLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        private void LoadAdviceRefNoLst() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            var _rp = _repository.GetAdviceRefNoLst();
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                _lst.AddRange(_rp.wLst.Select(result => new Option { Title = result.wRefNo, Key = result.RowID.ToString() }));
            }

            AdviceRefNoLst = _lst;
        }
        private void LoadRegionLst() {
            var _regionLst = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                var list = SysInfo.mCRMDBLookup.Where(item => item.wType == "REGION");
                _regionLst.AddRange(list?.Select(item => new Option { Title = item.wCode.Trim() + " - " + item.wTitle.Trim(), Key = item.wCode }));
            }
            RegionLst = _regionLst;
        }

        private void LoadCategoryLst() {
            var _items = new Dictionary<string, object>();
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                var list = SysInfo.mCRMDBLookup.Where(item => item.wType == "CONTACT_CATEGORY" && item.wStatus == 'A');
                foreach (var item in list) {
                    _items.Add(item.wTitle, item.wCode);
                }
            }
            CategoryLst = _items;
        }

        private void LoadSubCategoryLst() {
            var _items = new Dictionary<string, object>();
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                var list = SysInfo.mCRMDBLookup.Where(item => item.wType == "CONTACT_SUB_CATEGORY" && item.wStatus == 'A');
                foreach (var item in list) {
                    _items.Add(item.wTitle, item.wCode);
                }
            }

            SubCategoryLst = _items;
        }

        private void SetContactTran() {
            if (ContactTranResultData == null) {
                ContactTranResultData = new GetContactTranResult();
            }

            if (string.IsNullOrEmpty(ContactTranResultData.wRefNo)) {
                ContactTranResultData.wRefNo = "";
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wLocation)) {
                ContactTranResultData.wLocation = "";
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wDeptCd)) {
                ContactTranResultData.wDeptCd = "";
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wCategoryCd)) {
                ContactTranResultData.wCategoryCd = "";
            }
            if (ContactTranResultData.wIsFullDay == default(char)) {
                ContactTranResultData.wIsFullDay = ' ';
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wContactStatus)) {
                ContactTranResultData.wContactStatus = "";
            }
            if (ContactTranResultData.wStatus == default(char)) {
                ContactTranResultData.wStatus = 'A';
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wRemark)) {
                ContactTranResultData.wRemark = "";
            }
            if (ContactTranResultData.wDateFrom == null) {
                ContactTranResultData.wDateFrom = new DateTime(1900, 1, 1);
            }
            if (ContactTranResultData.wDateTo == null) {
                ContactTranResultData.wDateTo = new DateTime(2099, 12, 31);
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wReason)) {
                ContactTranResultData.wReason = "";
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wPurpose)) {
                ContactTranResultData.wPurpose = "";
            }
            if (string.IsNullOrEmpty(ContactTranResultData.wPeriod)) {
                ContactTranResultData.wPeriod = "";
            }
            if (SelectedAdviceRefNo == null) {
                ContactTranResultData.wAdviceRid = 0;
            }
            if (SelectedApprover == null && (ApproverName != _oldApproverName)) {
                ContactTranResultData.wApprover = 0;
            }

            if (ContactTranResultData.wAssistantDt == null) {
                ContactTranResultData.wAssistantDt = DateTime.MinValue;
            }
            if (ContactTranResultData.wApproverDt == null) {
                ContactTranResultData.wApproverDt = DateTime.MinValue;
            }

            if (ContactTranResultData.wExpAmountCurrCode == null) {
                ContactTranResultData.wExpAmountCurrCode = "";
            }
            ContactTranResultData.wCompNo = LoginInfo.wCompNo;
            ContactTranResultData.wCrtBy = base.UpdateUserRid ?? 0;
            ContactTranResultData.wCrtDt = DateTime.Now;

            ContactTranResultData.wUpdBy = base.UpdateUserRid ?? 0;
            ContactTranResultData.wUpdDt = DateTime.Now;

            if (SelectedCategoryItems?.Count > 0)
                ContactTranResultData.wCategoryCd = string.Join(",", SelectedCategoryItems.Select(item => item.Value));
            else
                ContactTranResultData.wCategoryCd = string.Empty;

            if (SelectedCategoryItems?.Values.Contains("09") == true && SelectedSubCategoryItems?.Count > 0)
                ContactTranResultData.wSubCategoryCd = string.Join(",", SelectedSubCategoryItems.Select(item => item.Value));
            else
                ContactTranResultData.wSubCategoryCd = string.Empty;
        }
        private void __contactTranResultData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wContactStatus":
                    IsVisCancelRemark = ContactTranResultData.wContactStatus == "CANCELLED" ? Visibility.Visible : Visibility.Collapsed;
                    break;
                case "wIsFullDay":
                    if (ContactTranResultData.wIsFullDay == 'Y') {
                        if (ContactTranResultData.wDateFrom != null) {
                            ContactTranResultData.wDateFrom = (DateTime)(ContactTranResultData.wDateFrom.Date);

                        }
                        if (ContactTranResultData.wDateTo != null) {
                            ContactTranResultData.wDateTo = (DateTime)(ContactTranResultData.wDateTo.Date.AddDays(1).AddMilliseconds(-1));
                        }
                    } else {
                        if (ContactTranResultData.wDateFrom == null)
                            ContactTranResultData.wDateFrom = Convert.ToDateTime("1900-01-01 00:00:00");

                        if (ContactTranResultData.wDateTo == null)
                            ContactTranResultData.wDateTo = Convert.ToDateTime("1900-01-01 00:00:00");
                    }

                    //UcDateVMFrom.IsShowTime = UcDateVMTo.IsShowTime = ContactTranResultData.wIsFullDay == 'N';
                    break;
                case "wDateFrom":
                    if ((ContactTranResultData.wDateFrom == DateTime.MinValue ? default(DateTime?) : ContactTranResultData.wDateFrom) == null)
                        ContactTranResultData.wDateFrom = DateTime.Now;
                    break;
                case "wDateTo":
                    if ((ContactTranResultData.wDateTo == DateTime.MinValue ? default(DateTime?) : ContactTranResultData.wDateTo) == null)
                        ContactTranResultData.wDateTo = DateTime.Now;
                    break;
                default:
                    break;
            }
        }
        #endregion


    }
}