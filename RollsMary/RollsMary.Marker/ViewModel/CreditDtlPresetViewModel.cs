using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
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
        private string __RefRID;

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
            CreditTranPresetURemarkOptList = new ObservableCollection<Option>(CreditTranPresetURemarkOpt.Options);

            if (ParamIn != null) {
                __Rowid = ParamIn.bRowID;
                __CurrCode = ParamIn.bCurrCode;
                __PageType = ParamIn.bActionType;
                __AgentCodeIn = ParamIn.bAgentCodeIn;
                __RefRID = ParamIn.bRefNo;
            }
            //            Set_CommandEnable(CommandLst.DelCommand, __PageType == ActionType.EDIT);
            LoadData();
            base.Preload();
        }


        #region Data Binding
        string _currCodeAvailable = "HKD,CNY,PHP,AUD,KRW,TWD,USD";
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
            get { return _IsEndDateEnable; }
            set { Set(() => IsAmtEnable, ref _IsAmtEnable, value); }
        }
        #endregion

        #region Function        

        public override bool Before_SaveCommand() {
            if (CreditTranPresetData.wCreditStartDate < DateTime.Today && CreditTranPresetData.wStatus == 'P') {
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
            SaveData(__PageType == ActionType.INSERT ? 'I' : 'U');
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

        private async void LoadData() {
            IsBusy = true;
            try {
                foreach (var item in CreditTranPresetURemarkOptList) {
                    item.IsSelected = false;
                }

                if (__PageType == ActionType.EDIT) {
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __Rowid };
                    GetCreditTranPresetByRowIDRp _rp = await __repository.GetCreditTranPresetByRowID(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        CreditTranPresetData = _rp.wLst.FirstOrDefault();

                        if (!String.IsNullOrWhiteSpace(CreditTranPresetData.wURemark)) {
                            foreach (var item in CreditTranPresetURemarkOptList) {
                                if (!String.IsNullOrWhiteSpace(item.Key)) {
                                    item.IsSelected = CreditTranPresetData.wURemark.Contains(item.Key);
                                }
                            }
                        }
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

        private async void SaveData(char actionType) {
            CreditTranPresetData.wCompNo = LoginInfo.wCompNo;
            CreditTranPresetData.wUpdBy = base.UpdateUserRid ?? 0;
            CreditTranPresetData.wUpdDt = DateTime.UtcNow.AddHours(8);
            CreditTranPresetData.wAuthBy = base.UpdateAuthRid ?? 0;

            if (__RefRID != null) {
                CreditTranPresetData.wCreditAppRid = long.Parse(__RefRID);
            }            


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

        #endregion
    }
}
