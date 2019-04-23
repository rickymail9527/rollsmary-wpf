using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->會員卡記錄
    /// </summary>
    public class BTMVisaCardDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Command Function
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BTMVisaCardDtlViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BTMVISACARDDTL;
            ModuleTitle = Lang.txtBTMVisaCardDtl;

            TitleName = Lang.txtBTMVisaCardDtl;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            if (((BTMVisaCardModel)ParamIn).pActionType == 'I')
                IsEnabled = true;
            else
                IsEnabled = false;
            base.Preload();
        }

        private GetAgentCard_ByRowIDResult _AgentCardResult;
        public GetAgentCard_ByRowIDResult AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

        private BTMVisaCardModel __BTMVisaCardModel;
        public BTMVisaCardModel BTMVisaCardModel { get { return __BTMVisaCardModel; } set { Set(() => BTMVisaCardModel, ref __BTMVisaCardModel, value); } }

        private GetAgentCardApplication_ByRowIDResult _AgentCardApplication_ByRowIDResult;
        public GetAgentCardApplication_ByRowIDResult AgentCardApplication_ByRowIDResult {
            get { return _AgentCardApplication_ByRowIDResult; }
            set { Set(() => AgentCardApplication_ByRowIDResult, ref _AgentCardApplication_ByRowIDResult, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd) { };
                }
                return _UcAgentCodeVM;
            }
        }

        private bool __IsEnabled = false;

        public bool IsEnabled {
            get { return __IsEnabled; }
            set { Set(() => IsEnabled, ref __IsEnabled, value); }
        }
        //private GetBTM


        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(_UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.msgRptNeedAgentCd + ")");
                return false;
            }
            if (BTMVisaCardModel.wGender == char.MinValue) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wSex + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wCName_First)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wCName + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wCName_Last)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wCName_Last + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wEName_First)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wEName + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wEName_Last)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wEName_Last + ")");
                return false;
            }
            if (BTMVisaCardModel.wBirthDay == DateTime.MinValue) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtDateOfBirth + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wIdNo)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wIDNo + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wTelCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtCountryCode + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wTelNo)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtTelNo + ")");
                return false;
            }
            if (BTMVisaCardModel.wCardCollection == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtCardCollection + ")");
                return false;
            }
            if (BTMVisaCardModel.wCreditAmt < 1) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtCreditAmt + ")");
                return false;
            }
            if (string.IsNullOrEmpty(BTMVisaCardModel.wNameOnCard)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtHolderCName + ")");
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            BTMVisaCardModel.wUpdBy = base.UpdateUserRid ?? 0;
            BTMVisaCardModel.wUpdDt = DateTime.UtcNow.AddHours(8);

            SaveData();
        }

        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                List<GetAgentCard_ByRowIDResult> _resultList = new List<GetAgentCard_ByRowIDResult>();
                GetAgentCard_ByRowIDRp _u = await _repository.GetAgentCard_ByRowId((ParamIn == null) ? -1 : ((BTMVisaCardModel)ParamIn).RowId);

                AgentCardResult = _u.wResult;
                if (AgentCardResult != null) {
                    _resultList.Add(AgentCardResult);

                    BTMVisaCardModel = _resultList.Select(s => s.CastWithPropertyNames<BTMVisaCardModel>()).FirstOrDefault();
                } else
                    BTMVisaCardModel = new BTMVisaCardModel();
                if (AgentCardResult != null) {
                    UcAgentCodeVM.wAgentCodeIn = AgentCardResult.wAgentCodeIn;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            //string _rtn = await _repository.SetAgentCard(new List<GetAgentCard_ByRowIDResult>() { AgentCardResult }, ((AgentCardModel)ParamIn).pActionType);
            string _rtn = "";
            GetAgentCardApplication_ByRowIDResult applicationData = new GetAgentCardApplication_ByRowIDResult();
            List<BTMVisaCardModel> _dataList = new List<BTMVisaCardModel>();
            _dataList.Add(BTMVisaCardModel);
            applicationData = _dataList.Select(s => s.CastWithPropertyNames<GetAgentCardApplication_ByRowIDResult>()).FirstOrDefault();

            applicationData.wAgentCodeIn = _UcAgentCodeVM.wAgentCodeIn;
            applicationData.wAgentCode = _UcAgentCodeVM.wAgentCode;
            applicationData.wAgentCode_Old = _UcAgentCodeVM.AgentData.wAgentCode_Old;
            applicationData.wApplicationType = ((BTMVisaCardModel)ParamIn).pActionType == 'I' ? 'A' : 'C'; //A = apply new card, C = Change Credit
            applicationData.wStatus = 'I'; //I = 申請中, R =被拒絕, A =可使用, S =被冷結, C=被取消
                                           //applicationData.wBirthDay = (DateTime)BTMVisaCardModel.wBirthDay;
                                           //applicationData.wCardCodeIn = BTMVisaCardModel.wCardCodeIn;
                                           //applicationData.wCardCollection = BTMVisaCardModel.wCardCollection;
                                           //applicationData.wCardNo = BTMVisaCardModel.wCardNo;
                                           //applicationData.wCName_First = BTMVisaCardModel.wCName_First;
                                           //applicationData.wCName_Last = BTMVisaCardModel.wCName_Last;
                                           //applicationData.wCompNo = BTMVisaCardModel.wCompNo;
                                           //applicationData.wCreditAmt = BTMVisaCardModel.wCreditAmt;


            _rtn = await _repository.SetAgentCardApplication(new List<GetAgentCardApplication_ByRowIDResult>() { applicationData }, 'I');

            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn, Thread.CurrentThread.CurrentUICulture));
            }
        }

        #endregion
    }
}
