using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace RollsMary.Marker.ViewModel {
    public class CreditDtlPresetViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditDtlPresetViewModel>(TypeKey);
        }

        #region private properties
        private IMarkerRepository __repository;
        private ActionType __PageType;
        private long __Rowid;
        private string __CurrCode;
        private string __AgentCodeIn;
        private long __RefRID;
        private decimal __creditTotalAmt;
        private Nullable<DateTime> __creditExpiryDate;

        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITDTLPRESET;
            SetDtlTitleName(Lang.typeCREDITDTLPRESET_Core);
            base.Set_ViewModel();
        }

        //Constructor
        public CreditDtlPresetViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
        }

        public override void Preload() {
            //var m = ParamIn as CreditDtlPresetModel;
            IsCreditApplicationAutoFieldsEnabled = true;
            CreditTranPresetURemarkOptList = new ObservableCollection<Option>(CreditTranPresetURemarkOpt.Options);

            if (ParamIn != null) {
                __Rowid = ParamIn.bRowID;
                __CurrCode = ParamIn.bCurrCode;
                __PageType = ParamIn.bActionType;
                __AgentCodeIn = ParamIn.bAgentCodeIn;
                if (ParamIn.bRefNo != null) {
                    long.TryParse(ParamIn.bRefNo, out __RefRID);
                }
            }
            //            Set_CommandEnable(CommandLst.DelCommand, __PageType == ActionType.EDIT);
            LoadData().ContinueWith(t => {
                if (!string.IsNullOrEmpty(__AgentCodeIn))
                    LoadApprovedCreditApplications(__AgentCodeIn, __CurrCode);
            });

            base.Preload();
        }


        #region Data Binding
        string _currCodeAvailable = "HKD,CNY,PHP,AUD,KRW,TWD,USD,UST";
        private List<Option> __currCodeResult;
        public List<Option> CurrCodeResult {
            get { return Share.Global.OptionLst.CurrCodeLst.Options.Where(q => _currCodeAvailable.Contains(q.Key)).ToList(); }
            set { __currCodeResult = value; }
        }

        private UcAgentViewModel __ucAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (__ucAgentCodeVM == null) {
                    __ucAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCodeVM;
            }
        }

        private GetCreditTranPresetByRowIDResult _creditTranPresetData;
        public GetCreditTranPresetByRowIDResult CreditTranPresetData {
            get { return _creditTranPresetData; }
            set { Set(() => CreditTranPresetData, ref _creditTranPresetData, value); }
        }

        private ObservableCollection<Option> __CreditTranPresetURemarkOptList;
        public ObservableCollection<Option> CreditTranPresetURemarkOptList {
            get { return __CreditTranPresetURemarkOptList; }
            set { Set(() => CreditTranPresetURemarkOptList, ref __CreditTranPresetURemarkOptList, value); }
        }

        private ObservableCollection<GetCreditApplicationListResult> __CreditApplicationList;
        public ObservableCollection<GetCreditApplicationListResult> CreditApplicationList {
            get { return __CreditApplicationList; }
            set { Set(() => CreditApplicationList, ref __CreditApplicationList, value); }
        }

        private bool __IsCreditApplicationGridBusy;

        public bool IsCreditApplicationGridBusy {
            get { return __IsCreditApplicationGridBusy; }
            set { Set(() => IsCreditApplicationGridBusy, ref __IsCreditApplicationGridBusy, value); }
        }

        private bool isCreditApplicationSelected;

        private GetCreditApplicationListResult selectedCreditApplication;
        #endregion

        #region 
        private bool _IsStartDateEnable = true;
        public bool IsStartDateEnable {
            get { return _IsStartDateEnable; }
            set { Set(() => IsStartDateEnable, ref _IsStartDateEnable, value); }
        }

        private bool _IsEndDateEnable = true;
        public bool IsEndDateEnable {
            get { return _IsEndDateEnable; }
            set { Set(() => IsEndDateEnable, ref _IsEndDateEnable, value); }
        }

        private bool _IsAmtEnable = true;
        public bool IsAmtEnable {
            get { return _IsAmtEnable; }
            set { Set(() => IsAmtEnable, ref _IsAmtEnable, value); }
        }

        private bool __isCreditApplicationAutoFieldsEnabled;
        public bool IsCreditApplicationAutoFieldsEnabled {
            get { return __isCreditApplicationAutoFieldsEnabled; }
            set {
                Set(() => IsCreditApplicationAutoFieldsEnabled, ref __isCreditApplicationAutoFieldsEnabled, value);
            }
        }

        private bool __isCreditApplicationListEnabled;
        public bool IsCreditApplicationListEnabled {
            get { return __isCreditApplicationListEnabled; }
            set {
                Set(() => IsCreditApplicationListEnabled, ref __isCreditApplicationListEnabled, value);
            }
        }

        private RelayCommand<GetCreditApplicationListResult> __SelectCreditApplicationCommand;
        public RelayCommand<GetCreditApplicationListResult> SelectCreditApplicationCommand {
            get {
                if (__SelectCreditApplicationCommand == null) {
                    __SelectCreditApplicationCommand = new RelayCommand<GetCreditApplicationListResult>((pRecord) => SelectCreditApplication(pRecord));
                }
                return __SelectCreditApplicationCommand;
            }
        }

        private Visibility __isShowCATable;
        public Visibility IsShowCATable {
            get { return __isShowCATable; }
            set {
                Set(() => IsShowCATable, ref __isShowCATable, value);
            }
        }

        private bool __isAppDeptRemarkShow;
        public bool IsAppDeptRemarkShow {
            get { return __isAppDeptRemarkShow; }
            set {
                Set(() => IsAppDeptRemarkShow, ref __isAppDeptRemarkShow, value);
            }
        }

        private string __appDeptRemark;
        public string AppDeptRemark {
            get { return __appDeptRemark; }
            set {
                Set(() => AppDeptRemark, ref __appDeptRemark, value);
            }
        }
        #endregion

        #region Function        

        public override bool Before_SaveCommand() {
            if (CreditTranPresetData.wCreditStartDate < DateTime.Today && CreditTranPresetData.wStatus == 'P' && __PageType.Equals(ActionType.INSERT)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgStartDateLargerThenToday, DateTime.Today.ToShortDateString()));
                return false;
            }

            if (CreditTranPresetData.wCreditEndDate < DateTime.Today) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgEndDateLargerThenToday, DateTime.Today.ToShortDateString()));
                return false;
            }

            if (CreditTranPresetData.wCreditStartDate > CreditTranPresetData.wCreditEndDate) {
                ShowMessage(DialogType.Caution, Lang.msgEndDateLargerThenStartday);
                return false;
            }

            //return false;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (selectedCreditApplication is object) {
                var splitedList = selectedCreditApplication.MainType.Split('|');
                if ((splitedList.Contains("REDUCE") || splitedList.Contains("INCREASE")) && __Rowid != 0) {
                    SaveEditAmtExtendDate();
                } else {
                    SaveData(__PageType == ActionType.INSERT ? 'I' : 'U');
                }
            } else {
                SaveData(__PageType == ActionType.INSERT ? 'I' : 'U');
            }
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            SaveData('D');
            base.Run_DelCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }

        public void SetControlEnable(char pStatus) {
            IsStartDateEnable = false;
            IsEndDateEnable = false;
            IsAmtEnable = false;

            switch (pStatus) {
                case 'P':
                    IsStartDateEnable = true;
                    IsEndDateEnable = true;
                    IsAmtEnable = true;
                    break;
                case 'A':
                    IsEndDateEnable = true;
                    break;
            }
        }

        private async Task LoadData() {
            IsBusy = true;
            try {
                foreach (var item in CreditTranPresetURemarkOptList) {
                    item.IsSelected = false;
                }

                if (__PageType == ActionType.EDIT || (__PageType == ActionType.INSERT && __Rowid != 0)) {
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __Rowid };
                    GetCreditTranPresetByRowIDRp _rp = await __repository.GetCreditTranPresetByRowID(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        CreditTranPresetData = _rp.wLst.FirstOrDefault();
                        __creditTotalAmt = CreditTranPresetData.wCreditCapitalAmt;
                        __creditExpiryDate = CreditTranPresetData.wCreditEndDate;

                        if (!String.IsNullOrWhiteSpace(CreditTranPresetData.wURemark)) {
                            foreach (var item in CreditTranPresetURemarkOptList) {
                                if (!String.IsNullOrWhiteSpace(item.Key)) {
                                    item.IsSelected = CreditTranPresetData.wURemark.Contains(item.Key);
                                }
                            }
                        }
                        IsShowCATable = CreditTranPresetData.wStatus.Equals('P') ? Visibility.Hidden : Visibility.Visible;

                    }
                } else {
                    CreditTranPresetData = new GetCreditTranPresetByRowIDResult();
                    CreditTranPresetData.wCurrCode = __CurrCode;
                    CreditTranPresetData.wAgentCodeIn = __AgentCodeIn;
                    CreditTranPresetData.wCreditStartDate = DateTime.Now;
                    CreditTranPresetData.wCreditEndDate = DateTime.Now;
                    CreditTranPresetData.wStatus = 'P';
                    CreditTranPresetData.wURemark = "";

                }

                UcAgentCodeVM.wAgentCodeIn = CreditTranPresetData.wAgentCodeIn;
                this.SetControlEnable(CreditTranPresetData.wStatus);

            } finally {
                IsBusy = false;
                //Set_CommandEnable(CommandLst.DelCommand, (CreditTranPresetData.wStatus == 'P' && CreditTranPresetData.RowID != 0));
            }
        }
        #region OP#39646
        //private async void LoadApprovedCreditApplications(string pAgentCodeIn) {
        //    IsCreditApplicationGridBusy = true;
        //    try {
        //        GetCreditApplicationListRt _rt = new GetCreditApplicationListRt();
        //        _rt.pAgentCodeIn = pAgentCodeIn;
        //        _rt.pCreditType = CreditApplicationCreditType.TEMP;
        //        _rt.pRecStatusKeys = new CreditApplicationStatus[] { CreditApplicationStatus.APPROVED };
        //        _rt.pIsCompleted = false;

        //        CreditApplicationList = null;

        //        GetCreditApplicationListRp _rp = await __repository.GetCreditApplicationListAsync(_rt);
        //        if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
        //            CreditApplicationList = new ObservableCollection<GetCreditApplicationListResult>(_rp.wLst);
        //            if (__RefRID > 0) {
        //                var selectedCA = CreditApplicationList.Where(r => r.RowID == __RefRID).FirstOrDefault();
        //                if (selectedCA != null) {
        //                    SelectCreditApplication(selectedCA);
        //                } else {
        //                    IsCreditApplicationListEnabled = true;
        //                }
        //            } else {
        //                IsCreditApplicationListEnabled = true;
        //            }
        //        }
        //    } finally {
        //        IsCreditApplicationGridBusy = false;
        //    }
        //}

        //private void SelectCreditApplication(GetCreditApplicationListResult pRecord) {
        //    if (selectedCreditApplication != null)
        //        selectedCreditApplication.IsSelected = false;
        //    if (selectedCreditApplication != null && selectedCreditApplication.RowID == pRecord.RowID) {
        //        selectedCreditApplication = null;
        //        IsCreditApplicationAutoFieldsEnabled = true;
        //        if (CreditTranPresetData.wStatus == 'P')
        //            IsStartDateEnable = true;
        //        IsEndDateEnable = true;
        //    } else {
        //        pRecord.IsSelected = true;
        //        __RefRID = pRecord.RowID;
        //        selectedCreditApplication = pRecord;
        //        CreditTranPresetData.wCreditCapitalAmt = pRecord.AppliedAmt.Value;
        //        CreditTranPresetData.wCreditStartDate = pRecord.EffectiveDate.Value;
        //        if (pRecord.CreditExpiryDate == null) {
        //            ShowMessage(DialogType.Error, Lang.txtCreditApplicationTempExpiryDateNullMsg);
        //            IsEndDateEnable = true;
        //        } else {
        //            CreditTranPresetData.wCreditEndDate = pRecord.CreditExpiryDate.Value;
        //            IsEndDateEnable = false;
        //        }
        //        IsCreditApplicationAutoFieldsEnabled = false;
        //        if (IsStartDateEnable)
        //            IsStartDateEnable = false;

        //        if (!isCreditApplicationSelected) {
        //            var ciouOpt = CreditTranPresetURemarkOptList.Where(r => r.Key.Equals("CIOU")).FirstOrDefault();
        //            ciouOpt.IsSelected = true;
        //            isCreditApplicationSelected = true;
        //        }
        //    }
        //    //CreditTranPresetData.wCreditCapitalAmt = CreditTranPresetData.wCreditCapitalAmtOrg + CreditTranPresetData.wCreditCapitalAmtDiff + CreditTranPresetData.wCreditCapitalPresetAmt;
        //}
        #endregion

        #region OP#38332 客戶業務申請
        // OP#38332 will use below func 
        private async void LoadApprovedCreditApplications(string pAgentCodeIn, string pCurrCode) {
            IsCreditApplicationGridBusy = true;
            try {
                GetCreditApplicationListRt _rt = new GetCreditApplicationListRt();
                _rt.pAgentCodeIn = pAgentCodeIn;
                _rt.pCurrCode = pCurrCode;
                _rt.pSubRecType = CreditApplicationConstants.CREDIT_TEMP_APP;
                _rt.pRecStatusKeys = new AgentApplicationStatus[] { AgentApplicationStatus.DEPTFELLOW };
                _rt.pIsCompleted = false;

                CreditApplicationList = null;

                GetCreditApplicationListRp _rp = await __repository.GetCreditApplicationListAsync(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    CreditApplicationList = new ObservableCollection<GetCreditApplicationListResult>(_rp.wLst);
                    if (__PageType == ActionType.EDIT || (__PageType == ActionType.INSERT && __Rowid != 0))
                        CreditApplicationList = new ObservableCollection<GetCreditApplicationListResult>(CreditApplicationList.Where(r => !r.MainType.Contains("NEW")));
                    else if (__PageType == ActionType.INSERT && __Rowid == 0)
                        CreditApplicationList = new ObservableCollection<GetCreditApplicationListResult>(CreditApplicationList.Where(r => r.MainType.Contains("NEW")));

                    if (__RefRID > 0) {
                        var selectedCA = CreditApplicationList.Where(r => r.RowID == __RefRID).FirstOrDefault();
                        if (selectedCA != null) {
                            SelectCreditApplication(selectedCA);
                        } else {
                            IsCreditApplicationListEnabled = true;
                        }
                    } else {
                        IsCreditApplicationListEnabled = true;
                    }
                }
            } finally {
                IsCreditApplicationGridBusy = false;
            }
        }

        private void SelectCreditApplication(GetCreditApplicationListResult pRecord) {
            Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, true);
            decimal creditTranPresetDiff = 0;
            CreditTranPresetData.wCreditEndDate = __creditExpiryDate ?? DateTime.Today;
            CreditTranPresetData.wCreditCapitalAmt = __creditTotalAmt;
            __RefRID = 0;


            if (selectedCreditApplication != null)
                selectedCreditApplication.IsSelected = false;

            if (selectedCreditApplication != null && selectedCreditApplication.RowID == pRecord.RowID) {
                selectedCreditApplication = null;
                IsEndDateEnable = true;
                if (__PageType == ActionType.INSERT && __Rowid == 0) {
                    IsCreditApplicationAutoFieldsEnabled = true;
                }

                if (CreditTranPresetData.wStatus == 'P' && __Rowid == 0) {
                    IsStartDateEnable = true;
                    IsAmtEnable = true;
                }
                IsAppDeptRemarkShow = false;
            } else {
                pRecord.IsSelected = true;
                __RefRID = pRecord.RowID;
                selectedCreditApplication = pRecord;

                var splitedList = pRecord.MainType.Split('|');
                if (splitedList.Contains("INCREASE") || splitedList.Contains("REDUCE")) {
                    CreditTranPresetData.wCreditStartDate = DateTime.Today;
                    creditTranPresetDiff = splitedList.Contains("REDUCE") ? pRecord.AppliedAmt.Value * -1 : pRecord.AppliedAmt.Value;
                    CreditTranPresetData.wCreditCapitalAmt = __creditTotalAmt + creditTranPresetDiff;
                    IsAmtEnable = false;
                } else if (splitedList.Contains("NEW")) {
                    CreditTranPresetData.wCreditCapitalAmt = pRecord.AppliedAmt.Value;
                    CreditTranPresetData.wCreditStartDate = DateTime.Today;
                    IsAmtEnable = false;
                }

                if (pRecord.CreditExpiryDate == null) {
                    if ((splitedList.Contains("INCREASE") || splitedList.Contains("REDUCE"))) {
                        IsEndDateEnable = false;
                    } else {
                        ShowMessage(DialogType.Error, Lang.txtCreditApplicationTempExpiryDateNullMsg);
                        IsEndDateEnable = true;
                    }
                } else {
                    if (pRecord.CreditExpiryDate.Value < CreditTranPresetData.wCreditEndDate) {
                        if ((splitedList.Contains("INCREASE") || splitedList.Contains("REDUCE")) && splitedList.Contains("EXTEND")) {
                            CreditTranPresetData.wCreditCapitalAmt = __creditTotalAmt;
                        }
                        ShowMessage(DialogType.Error, Lang.txtCreditApplicationWrongEndDate);
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.DelCommand, false);
                    } else if (splitedList.Length == 1 && splitedList.Contains("EXTEND")) {
                        CreditTranPresetData.wCreditEndDate = pRecord.CreditExpiryDate.Value;
                        IsAmtEnable = false;
                    } else {
                        CreditTranPresetData.wCreditEndDate = pRecord.CreditExpiryDate.Value;
                    }

                    IsEndDateEnable = false;
                }

                IsCreditApplicationAutoFieldsEnabled = false;

                if (IsStartDateEnable)
                    IsStartDateEnable = false;

                if (!isCreditApplicationSelected) {
                    var ciouOpt = CreditTranPresetURemarkOptList.Where(r => r.Key.Equals("CIOU")).FirstOrDefault();
                    ciouOpt.IsSelected = true;
                    isCreditApplicationSelected = true;
                }
                IsAppDeptRemarkShow = true;
            }
            //CreditTranPresetData.wCreditCapitalAmt = CreditTranPresetData.wCreditCapitalAmtOrg + CreditTranPresetData.wCreditCapitalAmtDiff + CreditTranPresetData.wCreditCapitalPresetAmt;
        }
        #endregion

        private async void SaveData(char actionType) {
            CreditTranPresetData.wCompNo = LoginInfo.wCompNo;
            CreditTranPresetData.wUpdBy = base.UpdateUserRid ?? 0;
            CreditTranPresetData.wUpdDt = DateTime.UtcNow.AddHours(8);
            CreditTranPresetData.wAuthBy = base.UpdateAuthRid ?? 0;

            CreditTranPresetData.wCreditAppRid = __RefRID;
            CreditTranPresetData.wCreditAppDeptRemark = __RefRID > 0 ? AppDeptRemark : null;
            if (CreditTranPresetURemarkOptList.Any(x => x.IsSelected)) {
                CreditTranPresetData.wURemark = String.Join(",", CreditTranPresetURemarkOptList.Where(x => x.IsSelected).Select(x => x.Key));
            } else {
                CreditTranPresetData.wURemark = "";
            }

            List<GetCreditTranPresetByRowIDResult> _temp = new List<GetCreditTranPresetByRowIDResult>();
            _temp.Add(CreditTranPresetData);

            SetCreditTranPresetRt _rt = new SetCreditTranPresetRt();
            _rt.pData = _temp.ToArray();
            _rt.bActionType = actionType;
            _rt.bMainCompNo = LoginInfo.wCompNo;

            IsBusy = true;
            try {
                SetCreditTranPresetRp _rp = await __repository.SetCreditTranPreset(_rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    #region SMS
                    if (!CreditTranPresetData.wURemark.Contains("PAUSE")) {
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = CreditTranPresetData.wAgentCodeIn;
                        _smsModel.RowID = _rp.wLst.FirstOrDefault().RowID ?? 0;
                        _smsModel.SMSType = SMSTemplateType.SMS_CREDIT_PRESET;
                        _smsModel.wCurrCode = CreditTranPresetData.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                    #endregion

                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveEditAmtExtendDate() {
            CreditTranPresetData.RowID = 0;
            CreditTranPresetData.wCompNo = LoginInfo.wCompNo;
            CreditTranPresetData.wUpdBy = base.UpdateUserRid ?? 0;
            CreditTranPresetData.wUpdDt = DateTime.UtcNow.AddHours(8);
            CreditTranPresetData.wAuthBy = base.UpdateAuthRid ?? 0;
            CreditTranPresetData.wStatus = 'P';

            CreditTranPresetData.wCreditAppRid = __RefRID;
            CreditTranPresetData.wCreditAppDeptRemark = __RefRID > 0 ? AppDeptRemark : null;
            if (CreditTranPresetURemarkOptList.Any(x => x.IsSelected)) {
                CreditTranPresetData.wURemark = String.Join(",", CreditTranPresetURemarkOptList.Where(x => x.IsSelected).Select(x => x.Key));
            } else {
                CreditTranPresetData.wURemark = "";
            }
            List<GetCreditTranPresetByRowIDResult> _temp = new List<GetCreditTranPresetByRowIDResult>();
            _temp.Add(CreditTranPresetData);

            SetCreditTranPresetAmtDateExtendRt _rt = new SetCreditTranPresetAmtDateExtendRt();
            _rt.pData = _temp.ToArray();
            _rt.bMainCompNo = LoginInfo.wCompNo;

            IsBusy = true;
            try {
                SetCreditTranPresetAmtDateExtendRp _rp = await __repository.SetCreditTranPresetAmtDateExtend(_rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    #region SMS
                    if (!CreditTranPresetData.wURemark.Contains("PAUSE")) {
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = CreditTranPresetData.wAgentCodeIn;
                        _smsModel.RowID = _rp.wLst.FirstOrDefault().RowID ?? 0;
                        _smsModel.SMSType = SMSTemplateType.SMS_CREDIT_PRESET;
                        _smsModel.wCurrCode = CreditTranPresetData.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                    #endregion

                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion
    }
}
