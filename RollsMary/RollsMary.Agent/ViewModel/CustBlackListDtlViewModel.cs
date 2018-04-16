using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 巨額用戶記錄
    /// </summary>
    public class CustBlackListDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustBlackListDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public CustBlackListDtlViewModel(IAgentRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private GetCustBlackList_ByRowIDResult _CustBlackListResult;
        public GetCustBlackList_ByRowIDResult CustBlackListResult {
            get { return _CustBlackListResult; }
            set { Set(() => CustBlackListResult, ref _CustBlackListResult, value); }
        }

        private bool _IsEnable = false;
        public bool IsEnable {
            get { return _IsEnable; }
            set {
                Set(() => IsEnable, ref _IsEnable, value);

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
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }
        #endregion

        #region public Function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTBLACKLISTDTL;
            ModuleTitle = Lang.txtCustBlackListDtl;
            SetDtlTitleName(Lang.txtCustBlackListDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCode)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}
            if (String.IsNullOrEmpty(CustBlackListResult.wCustCName) || String.IsNullOrEmpty(CustBlackListResult.wCustEName) || String.IsNullOrEmpty(CustBlackListResult.wIDNo)) {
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

        #endregion

        #region private Function        

        private async void LoadData() {
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;

            GetCustBlackList_ByRowIDRp _c = await _repository.GetCustBlackList_ByRowId((ParamIn == null) ? -1 : ((EditAgentMessage)ParamIn).RowId);
            CustBlackListResult = _c.wLst;
            if (CustBlackListResult != null) {
                IsEnable = false;
            } else {
                IsEnable = true;
                CustBlackListResult = new GetCustBlackList_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCustCName = "",
                    wCustEName = "",
                    wBirthDate = DateTime.Now.Date,
                    wStatus = 'A',
                    wSex = 'M',
                    wIDType = "ID",
                    wIDNo = "",
                    wRemark = ""
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }

        private async void SaveData(char? bActionType = null) {
            CustBlackListResult.wCompNo = UcCompanyVM.wCompNo;
            CustBlackListResult.wUpdBy = (base.UpdateUserRid ?? 0);
            CustBlackListResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            CustBlackListResult.wCurDateTime = DateTime.UtcNow.AddHours(8);
            CustBlackListResult.wBirthDate = CustBlackListResult.wBirthDate.Date;
            if ((CustBlackListResult.wStatus != 'T' && CustBlackListResult.wStatus != 'I') || string.IsNullOrEmpty(CustBlackListResult.wStatus.ToString())) {
                CustBlackListResult.wStatus = 'A';
            }
            SetBaseRp _rtn = await _repository.SetCustBlackList(new List<GetCustBlackList_ByRowIDResult>() { CustBlackListResult }, bActionType == null ? ((EditAgentMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        #endregion

    }
}
