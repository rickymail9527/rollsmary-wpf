using System;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.Agent.View;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Global.Constants;
using System.ComponentModel;
using System.Windows;

namespace RollsMary.Agent.ViewModel {
    public class AgentRoveTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTROVETRANDTL;
            ModuleTitle = Lang.txtAgentRoveTranDtl;

            SetDtlTitleName(Lang.txtAgentRoveTranDtl);
            base.Set_ViewModel();
        }
        public override void Preload() {

            switch (PageActionType) {
                case ActionType.INSERT:
                    IsEnable = true;
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    IsEnable = false;
                    break;
            }

            UcCompanyVM = new UcCompanyViewModel() { IsShowAllLocation = false, IsShowCage = false, IsShowCurrCode = false, IsShowAllCompany = false, IsShowLocation = false, IsShowDropDownComp = true };
            UcAgentCdVM = new UcAgentViewModel() { };
            UcAgentCdVM.PropertyChanged += UcAgentCdVM_PropertyChanged;
            UcAgentCdVM.GetAgentCommand.Execute(null);
            LoadData();
            base.Preload();
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn) || string.IsNullOrEmpty(RoveTranResult.wType) || UcTransAmoutVM.wAmount == 0 || RoveTranResult.wCurDateTime == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, "OK", MessageBoxButton.OKCancel) != MessageBoxResult.OK) return false;
            var param = ParamIn as EditAgentRevoTranMessage;
            if (param == null || param.pActionType != 'U') {
                return false;
            }
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            SaveData('D');
            base.Run_DelCommand();
        }

        #region Properties

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private UcCompanyViewModel __ucCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get { return __ucCompanyVM; }
            set { Set(() => UcCompanyVM, ref __ucCompanyVM, value); }
        }

        private UcAmountViewModel _ucTransAmoutVM;
        public UcAmountViewModel UcTransAmoutVM {
            get {
                if (_ucTransAmoutVM == null) {
                    _ucTransAmoutVM = new UcAmountViewModel() {  VisCurrCode = System.Windows.Visibility.Collapsed,  wTxtAmount = Lang.global_txtTransactionValue };
                }
                return _ucTransAmoutVM;
            }
            set { Set(() => UcTransAmoutVM, ref _ucTransAmoutVM, value); }
        }

        private UcAmountViewModel _ucWinLossVM;
        public UcAmountViewModel UcWinLossVM {
            get {
                if (_ucWinLossVM == null) {
                    _ucWinLossVM = new UcAmountViewModel() {  VisCurrCode = System.Windows.Visibility.Collapsed,  wTxtAmount = Lang.global_txtShowAgentSummaryWinLoss };
                }
                return _ucWinLossVM;
            }
            set { Set(() => UcWinLossVM, ref _ucWinLossVM, value); }
        }

        private UcAmountViewModel _ucIOUReturnVM;
        public UcAmountViewModel UcIOUReturnVM {
            get {
                if (_ucIOUReturnVM == null) {
                    _ucIOUReturnVM = new UcAmountViewModel() {  VisCurrCode = System.Windows.Visibility.Collapsed,  wTxtAmount = Lang.global_txtReturnIOU };
                }
                return _ucIOUReturnVM;
            }
            set { Set(() => UcIOUReturnVM, ref _ucIOUReturnVM, value); }
        }

        private UcAmountViewModel _ucCashChipVM;
        public UcAmountViewModel UcCashChipVM {
            get {
                if (_ucCashChipVM == null) {
                    _ucCashChipVM = new UcAmountViewModel() {  VisCurrCode = System.Windows.Visibility.Collapsed,  wTxtAmount = Lang.global_txtTran };
                }
                return _ucCashChipVM;
            }
            set { Set(() => UcCashChipVM, ref _ucCashChipVM, value); }
        }

        private UcAmountViewModel _ucCashOutVM;
        public UcAmountViewModel UcCashOutVM {
            get {
                if (_ucCashOutVM == null) {
                    _ucCashOutVM = new UcAmountViewModel() {  VisCurrCode = System.Windows.Visibility.Collapsed,  wTxtAmount = Lang.global_txtCachOut };
                }
                return _ucCashOutVM;
            }
            set { Set(() => UcCashOutVM, ref _ucCashOutVM, value); }
        }

        private UcAmountViewModel _ucCashChipOutVM;
        public UcAmountViewModel UcCashChipOutVM {
            get {
                if (_ucCashChipOutVM == null) {
                    _ucCashChipOutVM = new UcAmountViewModel() {  VisCurrCode = System.Windows.Visibility.Collapsed,  wTxtAmount = Lang.global_txtCashChipOut };
                }
                return _ucCashChipOutVM;
            }
            set { Set(() => UcCashChipOutVM, ref _ucCashChipOutVM, value); }
        }

        //private UcCustomerLstViewModel _ucCustSearchVM;
        //public UcCustomerLstViewModel UcCustSearchVM {
        //    get {
        //        if (_ucCustSearchVM == null) {
        //            _ucCustSearchVM = new UcCustomerLstViewModel() { };
        //            _ucCustSearchVM.PropertyChanged += _ucCustSearchVM_PropertyChanged;
        //        }
        //        return _ucCustSearchVM;
        //    }
        //}

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel();
                    __ucCustomerVM.UcPhotoVM.isVisReadOnly = Visibility.Collapsed;
                    __ucCustomerVM.wGroup = "ROVE";
                }
                return __ucCustomerVM;
            }
        }

        private GetRoveTran_ByRowIDResult _roveTranResult;
        public GetRoveTran_ByRowIDResult RoveTranResult {
            get { return _roveTranResult; }
            set {
                Set(() => RoveTranResult, ref _roveTranResult, value);
            }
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

        #endregion

        #region Function


        private async void LoadData() {
            var _c = await _repository.GetRoveTran_ByRowId((ParamIn == null) ? -1 : ((EditAgentRevoTranMessage)ParamIn).RowId);
            RoveTranResult = _c.wLst;
            if (RoveTranResult != null) {
                UcAgentCdVM.wAgentCodeIn = RoveTranResult.wAgentCodeIn;
                UcCompanyVM.wCompNo = RoveTranResult.wCompNo;

                UcIOUReturnVM.wAmount = RoveTranResult.wIOUReturn ?? 0;
                UcWinLossVM.wAmount = RoveTranResult.wWinLoss ?? 0;
                UcCashChipVM.wAmount = RoveTranResult.wCashChip ?? 0;
                UcCashOutVM.wAmount = RoveTranResult.wCashOut ?? 0;
                UcCashChipOutVM.wAmount = RoveTranResult.wCashChipOut ?? 0;
                UcTransAmoutVM.wAmount = RoveTranResult.wAmount;
                UcCustomerVM.wCustCName = RoveTranResult.wCustName;
            }
            else {
                RoveTranResult = new GetRoveTran_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCurDateTime = DateTime.Now,

                };
            }
        }

        private async void SaveData(char? bActionType = null) {
            RoveTranResult.wCompNo = UcCompanyVM.wCompNo;
            RoveTranResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            RoveTranResult.wAgentCode = UcAgentCdVM.wAgentCode;
            RoveTranResult.wStatus = 'A';
            RoveTranResult.wIOUReturn = UcIOUReturnVM.wAmount;
            RoveTranResult.wWinLoss = UcWinLossVM.wAmount;
            RoveTranResult.wCashChip = UcCashChipVM.wAmount;
            RoveTranResult.wCashOut = UcCashOutVM.wAmount;
            RoveTranResult.wCashChipOut = UcCashChipOutVM.wAmount;
            //RoveTranResult.wUpdBy = base.UpdateUserRid;
            RoveTranResult.wUpdBy = base.UpdateUserRid ?? 0;
            RoveTranResult.wAuthBy = base.UpdateAuthRid;
            RoveTranResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            RoveTranResult.wAmount = UcTransAmoutVM.wAmount;
            RoveTranResult.wCustName = UcCustomerVM.wCustCName;

            var param = ParamIn as EditAgentRevoTranMessage;
            SetRoveTranRt pRt = new SetRoveTranRt() { bActionType = bActionType == null ? param.pActionType : bActionType.Value };
            pRt.pRoveTranData = new GetRoveTran_ByRowIDResult[] { RoveTranResult };
            SetBaseRp _rtn = await _repository.SetRoveTran(pRt);
            if (_rtn.msg == "OK") {
                RoveTranResult.RowID = _rtn.ReturnRowID;
                //param.pActionType = 'U';
                //ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                if (UcCustomerVM.wCustomerRID == null) {
                    CreatePopup(typeof(CustomerDtlView), "CUSTOMERDTL_RTN", new EditCustomerMessage { RowId = _rtn.ReturnRowID, bActionType = ActionType.EDIT}, true, ActionType.EDIT);
                }

                base.Run_CloseCommand();
            }
            else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
            }
        }

        private void UcAgentCdVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            //UcCustSearchVM.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            //UcCustSearchVM.GetCustomerCommand.Execute(null);
            if (e.PropertyName == "wAgentCodeIn") {
                UcCustomerVM.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            }
        }

        //private void _ucCustSearchVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
        //    if (e.PropertyName == "wCustCName") {
        //        RoveTranResult.wCustName = UcCustSearchVM.wCustCName;
        //    }
        //}
        #endregion


    }
}
