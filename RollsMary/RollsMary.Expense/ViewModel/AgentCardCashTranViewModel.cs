
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Threading;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->會員卡記錄
    /// </summary>
    public class AgentCardCashTranViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Command Function
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentCardCashTranViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTCARDCASHTRAN;
            ModuleTitle = Lang.typeAGENTCARDCASHTRAN_Core;

            TitleName = Lang.typeAGENTCARDCASHTRAN_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();

            base.Preload();
        }

        private ObservableCollection<GetAgentCardCashTranResult> _AgentCardCashTranResult;
        public ObservableCollection<GetAgentCardCashTranResult> AgentCardCashTranResult { get { return _AgentCardCashTranResult; } set { Set(() => AgentCardCashTranResult, ref _AgentCardCashTranResult, value); } }

        private GetAgentCardTranRt _InquiryModel = new GetAgentCardTranRt();
        public GetAgentCardTranRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private decimal _newCashInAmt;
        public decimal NewCashInAmt {
            get { return _newCashInAmt; }
            set { Set(() => NewCashInAmt, ref _newCashInAmt, value); }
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


        //public override void Run_SaveCommand() {
        //    SaveData();
        //    base.Run_SaveCommand();
        //}

        public override void Run_AddCommand() {
            SaveData();
            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCardCashTranResult>(pListView);
        //}

        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentCardTranRt _rt = new GetAgentCardTranRt();
                _rt.pCardCodeIn = (ParamIn == null) ? string.Empty : ((AgentCardTranModel)ParamIn).pCardCodeIn;
                GetAgentCardCashTranRp _u = await _repository.GetAgentCardCashTran(_rt);

                if (_u.wRecordCount > 0) {
                    AgentCardCashTranResult = new ObservableCollection<GetAgentCardCashTranResult>(_u.mLst);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            GetAgentCardCashTran_ByRowIDResult _result = new GetAgentCardCashTran_ByRowIDResult();
            _result.wCompNo = LoginInfo.wCompNo;
            _result.wCageCodeIn = LoginInfo.wCageCodeIn;
            _result.wCardCodeIn = ((AgentCardTranModel)ParamIn).pCardCodeIn;
            _result.wCurDateTime = DateTime.UtcNow.AddHours(8);
            _result.wCashInAmt = _newCashInAmt;
            _result.wBal = 0;
            _result.wTxNo = string.Empty;
            _result.wUpdBy = base.UpdateUserRid ?? 0;
            _result.wUpdDt = DateTime.UtcNow.AddHours(8);


            string _rtn = await _repository.SetAgentCardCashTran(new List<GetAgentCardCashTran_ByRowIDResult>() { _result }, ((AgentCardTranModel)ParamIn).pActionType);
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
