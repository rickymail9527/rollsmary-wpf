using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->設定信用額
    /// </summary>
    public class BTMVisaCardCreditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Command Function
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BTMVisaCardCreditViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BTMVISACARDCREDIT;
            ModuleTitle = Lang.typeBTMVISACARDCREDIT_Core;

            TitleName = Lang.typeBTMVISACARDCREDIT_Core;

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

        private BTMVisaCardModel __BTMVisaCardModel;
        public BTMVisaCardModel BTMVisaCardModel { get { return __BTMVisaCardModel; } set { Set(() => BTMVisaCardModel, ref __BTMVisaCardModel, value); } }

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

        //private async void LoadData() {
        //    try {
        //        IsBusy = true;
        //        GetAgentCard_ByRowIDRp _u = await _repository.GetAgentCard_ByRowId((ParamIn == null) ? -1 : ((AgentCardModel)ParamIn).RowId);
        //        AgentCardResult = _u.wResult;
        //    } finally {
        //        IsBusy = false;
        //    }
        //}

        //private async void SaveData() {
        //    AgentCardResult.wCreditAmt = _creditAmt;
        //    string _rtn = await _repository.SetAgentCard(new List<GetAgentCard_ByRowIDResult>() { AgentCardResult }, ((AgentCardModel)ParamIn).pActionType, true);
        //    if (_rtn == "OK") {
        //        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
        //        Run_CloseCommand();
        //    } else {
        //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn, Thread.CurrentThread.CurrentUICulture));
        //    }
        //}

        private async void LoadData() {
            try {
                IsBusy = true;
                List<GetAgentCard_ByRowIDResult> _resultList = new List<GetAgentCard_ByRowIDResult>();
                GetAgentCard_ByRowIDRp _u = await _repository.GetAgentCard_ByRowId((ParamIn == null) ? -1 : ((AgentCardModel)ParamIn).RowId);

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
            applicationData.wApplicationType = 'C'; //A = apply new card, C = Change Credit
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
