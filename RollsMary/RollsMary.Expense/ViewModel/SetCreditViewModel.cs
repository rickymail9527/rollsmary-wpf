using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Threading;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->設定信用額
    /// </summary>
    public class SetCreditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Command Function
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SetCreditViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETCREDIT;
            ModuleTitle = Lang.txtSetCredit;

            TitleName = Lang.txtSetCredit;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();

            base.Preload();
        }

        private GetAgentCard_ByRowIDResult _AgentCardResult;
        public GetAgentCard_ByRowIDResult AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

        private GetAgentCardTranRt _InquiryModel = new GetAgentCardTranRt();
        public GetAgentCardTranRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private decimal _creditAmt;
        public decimal CreditAmt {
            get { return _creditAmt; }
            set { Set(() => CreditAmt, ref _creditAmt, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentCodeVM;
            }
        }



        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentCard_ByRowIDRp _u = await _repository.GetAgentCard_ByRowId((ParamIn == null) ? -1 : ((AgentCardModel)ParamIn).RowId);
                AgentCardResult = _u.wResult;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            AgentCardResult.wCreditAmt = _creditAmt;
            string _rtn = await _repository.SetAgentCard(new List<GetAgentCard_ByRowIDResult>() { AgentCardResult }, ((AgentCardModel)ParamIn).pActionType, true);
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
