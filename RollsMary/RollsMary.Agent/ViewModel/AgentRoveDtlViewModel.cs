using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Base.ViewModel.UserControls;
using System;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 巨額用戶記錄
    /// </summary>
    public class AgentRoveDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public AgentRoveDtlViewModel(IAgentRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private GetAgentRove_ByRowIDResult _AgentRoveResult;
        public GetAgentRove_ByRowIDResult AgentRoveResult {
            get { return _AgentRoveResult; }
            set { Set(() => AgentRoveResult, ref _AgentRoveResult, value); }
        }

        private bool _IsEnable = false;
        public bool IsEnable {
            get { return _IsEnable; }
            set {
                Set(() => IsEnable, ref  _IsEnable, value);

                if (UcAgentCdVM != null) {
                    UcAgentCdVM.wIsEnabled = IsEnable;
                }
                if (UcCompanyVM != null) {
                    UcCompanyVM.wIsEnabled = IsEnable;
                }

            }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowCage = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }
        #endregion

        #region public Function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTROVEDTL;
            ModuleTitle = Lang.txtAgentRoveDtl;
            SetDtlTitleName(Lang.txtAgentRoveDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
            UcAgentCdVM.PropertyChanged += UcAgentCdVM_PropertyChanged;
            UcAgentCdVM.GetAgentCommand.Execute(null);
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCode)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                SaveData('D');
                base.Run_DelCommand();
            //}
        }

        public override void Cleanup() {
            if (UcAgentCdVM != null) {
                UcAgentCdVM.PropertyChanged -= UcAgentCdVM_PropertyChanged;
            }

            base.Cleanup();
        }
        #endregion

        #region private Function
        void UcAgentCdVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (PageActionType == ActionType.INSERT && UcAgentCdVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "AgentData":
                        GetAgentRoveSameCode(UcAgentCdVM.AgentData.wAgentCode_Old);
                        break;
                    default:
                        break;
                }
            }
        }

        private async void GetAgentRoveSameCode(string agentCodeOld) {
            var _rtn = await _repository.GetAgentRoveSameCode(agentCodeOld);
            if (_rtn.msg == "OK") {
                if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                    UcAgentCdVM.Reset();
                    ShowMessage(DialogType.Caution, Lang.global_msgErrAgentCodeExists + " (" + _rtn.wLst[0].wAgentCode_Old + ")");
                }
                else {
                    AgentRoveResult.wAgentCode = UcAgentCdVM.AgentData.wAgentCode;
                    AgentRoveResult.wAgentCode_Old = UcAgentCdVM.AgentData.wAgentCode_Old;
                    AgentRoveResult.wAgentCode_Display = UcAgentCdVM.AgentData.wAgentCode_Display;
                    AgentRoveResult.wAgentCodeIn = UcAgentCdVM.AgentData.wAgentCodeIn;
                    AgentRoveResult.wSex = UcAgentCdVM.AgentData.wSex;
                    AgentRoveResult.wCFirstName = UcAgentCdVM.AgentData.wCName;
                    AgentRoveResult.wEFirstName = UcAgentCdVM.AgentData.wEName;
                    AgentRoveResult.wStatus = UcAgentCdVM.AgentData.wStatus;
                }
            }
            else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void LoadData() {
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;

            GetAgentRove_ByRowIDRp _c = await _repository.GetAgentRove_ByRowId((ParamIn == null) ? -1 : ((EditAgentMessage)ParamIn).RowId);
            AgentRoveResult = _c.wLst;
            if (AgentRoveResult != null) {
                IsEnable = false;
                UcAgentCdVM.wAgentCodeIn = AgentRoveResult.wAgentCodeIn;
                UcAgentCdVM.wAgentCode = AgentRoveResult.wAgentCode;
                _UcCompanyVM.wCompNo = _AgentRoveResult.wCompNo;
            }
            else {
                IsEnable = true;
                AgentRoveResult = new GetAgentRove_ByRowIDResult() {
                    //wCompNo = LoginInfo.wCompNo,
                    //wCreateDate = DateTime.Now,
                    //wIDExpiryDate = DateTime.Now,
                    //wCageCodeIn = LoginInfo.wCageCodeIn,
                    //wCLastName = "",
                    //wCFirstName = "",
                    //wELastName = "",
                    //wEFirstName = "",
                    //wType = "REMARK",
                    //wAgentCodeIn = "",
                    //wAgentCode = "",
                    //wOccupation = "",
                    //wProfessional = "",
                    //wAddress = "",
                    //wIDTypeRemark = "",
                    //wNationality = "",
                    //wIDIssuedCountry = "",
                    wCompNo = LoginInfo.wCompNo,
                    wCompCName = "",
                    wCompEName = "",
                    wType = "AGENT",
                    wStatus = 'A',
                    wAgentCodeIn = "",
                    wAgentCode = "",
                    wAgentCode_Old = "",
                    wAgentCode_Display = "",
                    wCFirstName = "",
                    wCLastName = "",
                    wCName = "",
                    wEFirstName = "",
                    wELastName = "",
                    wEName = "",
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCageCName = "",
                    wCageEName = "",
                    wSex = 'M',
                    wBirthDate = null,
                    wBirthPlace = "HKG",
                    wBirthPlaceCName = "",
                    wIDType = "ID",
                    wIDTypeRemark = "",
                    wIDNo = "",
                    wIDExpiryDate = null,
                    wIDIssuedCountry = "",
                    wAddress = "",
                    wTel = "",
                    wOccupation = "",
                    wOccupationRemark = "",
                    wProfessional = "",
                    wNationality = "",
                    wNationalityCName = "",
                    wCreateDate = DateTime.Now.Date,
                    wUpdBy = "",
                    wUpdByCName = "",
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }

        private async void SaveData(char? bActionType = null) {
            AgentRoveResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            AgentRoveResult.wAgentCode = UcAgentCdVM.wAgentCode;
            AgentRoveResult.wCompNo = UcCompanyVM.wCompNo;
            AgentRoveResult.wUpdBy = (base.UpdateUserRid ?? 0).ToString();
            AgentRoveResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            if ((AgentRoveResult.wStatus != 'T' && AgentRoveResult.wStatus != 'I') || string.IsNullOrEmpty(AgentRoveResult.wStatus.ToString())) {
                AgentRoveResult.wStatus = 'A';
            }
            SetBaseRp _rtn = await _repository.SetAgentRove(new List<GetAgentRove_ByRowIDResult>() { AgentRoveResult }, bActionType == null ? ((EditAgentMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            }
            else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        #endregion

    }
}
