using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Windows.Input;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->會員卡臨時信用額
    /// </summary>
    public class AgentCardCreditTranViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentCardCreditTranViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTCARDCREDITTRAN;
            ModuleTitle = Lang.typeAGENTCARDCREDITTRAN_Core;

            TitleName = Lang.typeAGENTCARDCREDITTRAN_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();

            base.Preload();
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _TxtBoxLostFocusCommand;
        public ICommand TxtBoxLostFocusCommand {
            get {
                if (_TxtBoxLostFocusCommand == null) {
                    _TxtBoxLostFocusCommand = new RelayCommand<object>((param) => ChangeCredit(param));
                }
                return _TxtBoxLostFocusCommand;
            }
        }

        private DataList<GetAgentCardCreditTranResult> _AgentCardCreditTranResult;
        public DataList<GetAgentCardCreditTranResult> AgentCardCreditTranResult { get { return _AgentCardCreditTranResult; } set { Set(() => AgentCardCreditTranResult, ref _AgentCardCreditTranResult, value); } }

        private DataList<GetAgentCardCreditTranResult> _TempResult;
        public DataList<GetAgentCardCreditTranResult> TempResult { get { return _TempResult; } set { Set(() => TempResult, ref _TempResult, value); } }

        private GetAgentCard_ByRowIDResult _AgentCardResult;
        public GetAgentCard_ByRowIDResult AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

        private GetAgentCardCreditTran_ByCardCodeInResult _CurrCreditTranResult;
        public GetAgentCardCreditTran_ByCardCodeInResult CurrCreditTranResult { get { return _CurrCreditTranResult; } set { Set(() => CurrCreditTranResult, ref _CurrCreditTranResult, value); } }

        private GetAgentCardTranRt _InquiryModel = new GetAgentCardTranRt();
        public GetAgentCardTranRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private decimal _creditAmt;
        public decimal CreditAmt {
            get { return _creditAmt; }
            set { Set(() => CreditAmt, ref _creditAmt, value); }
        }

        private string _year;
        public string Year {
            get { return _year; }
            set { Set(() => Year, ref _year, value); }
        }

        private string _month;
        public string Month {
            get { return _month; }
            set { Set(() => Month, ref _month, value); }
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCardCashTranResult>(pListView);
        //}

        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                string _currYear = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEAR);
                string _currMonth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_MONTH);

                // Get Credit Tran List
                GetAgentCardTranRt _rt = new GetAgentCardTranRt();
                _rt.pCardCodeIn = (ParamIn == null) ? string.Empty : ((AgentCardTranModel)ParamIn).pCardCodeIn;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetAgentCardCreditTranRp _u = await _repository.GetAgentCardCreditTran(_rt);
                if (_u.wRecordCount > 0) {
                    AgentCardCreditTranResult = new DataList<GetAgentCardCreditTranResult>(_u.mLst);
                    _UcPagerVM.RecordCount = AgentCardCreditTranResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    AgentCardCreditTranResult = new DataList<GetAgentCardCreditTranResult>();
                    _UcPagerVM.RecordCount = 0;
                }

                // Get Curr Credit Tran
                _rt = new GetAgentCardTranRt();
                _rt.pCardCodeIn = (ParamIn == null) ? string.Empty : ((AgentCardTranModel)ParamIn).pCardCodeIn;
                _rt.pYear = _currYear;
                _rt.pMonth = _currMonth;
                GetAgentCardCreditTran_ByCardCodeInRp _cardCreditRp = await _repository.GetAgentCardCreditTran_ByCardCodeIn(_rt);
                CurrCreditTranResult = _cardCreditRp.wResult;

                // Get Agent Card
                GetAgentCard_ByRowIDRp _acRp = await _repository.GetAgentCard_ByRowId((ParamIn == null) ? -1 : ((AgentCardTranModel)ParamIn).RowId);
                AgentCardResult = _acRp.wResult;
                CreditAmt = 0;
                Year = _currYear;
                Month = _currMonth;

            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            List<GetAgentCardCreditTran_ByCardCodeInResult> _saveData = new List<GetAgentCardCreditTran_ByCardCodeInResult>();
            var _data = AgentCardCreditTranResult.GetChange();

            if (_data.Count() > 0) {
                // Update list
                foreach (GetAgentCardCreditTranResult _rowCreditTran in _data.ToList()) {
                    GetAgentCardCreditTran_ByCardCodeInResult _tmpCreditTran = new GetAgentCardCreditTran_ByCardCodeInResult();
                    _tmpCreditTran.RowID = _rowCreditTran.RowID;
                    _tmpCreditTran.wCardCodeIn = _rowCreditTran.wCardCodeIn;
                    _tmpCreditTran.wYear = _rowCreditTran.wYear;
                    _tmpCreditTran.wMonth = _rowCreditTran.wMonth;
                    _tmpCreditTran.wCreditAmt = _rowCreditTran.wCreditAmt;
                    _tmpCreditTran.wUpdBy = base.UpdateUserRid ?? 0;
                    _tmpCreditTran.wUpdDt = DateTime.UtcNow.AddHours(8);

                    _saveData.Add(_tmpCreditTran);
                }

                string _rtn = await _repository.SetAgentCardCreditTran(_saveData, ((AgentCardTranModel)ParamIn).pActionType);
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn, Thread.CurrentThread.CurrentUICulture));
                }
            } else {
                // insert or update current period data
                if (CurrCreditTranResult != null) {
                    // update
                    CurrCreditTranResult.wCreditAmt = _creditAmt;
                    CurrCreditTranResult.wUpdBy = base.UpdateUserRid ?? 0;
                    CurrCreditTranResult.wUpdDt = DateTime.UtcNow.AddHours(8);

                    string _rtn = await _repository.SetAgentCardCreditTran(new List<GetAgentCardCreditTran_ByCardCodeInResult>() { CurrCreditTranResult }, ((AgentCardTranModel)ParamIn).pActionType);
                    if (_rtn == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn, Thread.CurrentThread.CurrentUICulture));
                    }
                } else {
                    // insert
                    CurrCreditTranResult = new GetAgentCardCreditTran_ByCardCodeInResult();
                    CurrCreditTranResult.wCardCodeIn = AgentCardResult.wCardCodeIn;
                    CurrCreditTranResult.wYear = _year;
                    CurrCreditTranResult.wMonth = _month;
                    CurrCreditTranResult.wCreditAmt = _creditAmt;
                    CurrCreditTranResult.wUpdBy = base.UpdateUserRid ?? 0;
                    CurrCreditTranResult.wUpdDt = DateTime.UtcNow.AddHours(8);

                    string _rtn = await _repository.SetAgentCardCreditTran(new List<GetAgentCardCreditTran_ByCardCodeInResult>() { CurrCreditTranResult }, 'I');
                    if (_rtn == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn, Thread.CurrentThread.CurrentUICulture));
                    }
                }
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //不能更改搜尋KeyWords, So不用加上SearchStr_Org, 
                    LoadData();
                    break;
            }
        }

        private void EditData(object pRecord) {
            Year = ((GetAgentCardCreditTranResult)pRecord).wYear;
            Month = ((GetAgentCardCreditTranResult)pRecord).wMonth;
            CreditAmt = ((GetAgentCardCreditTranResult)pRecord).wCreditAmt ?? 0;

            TempResult = AgentCardCreditTranResult;
        }

        private void ChangeCredit(object pRecord) {
            if (TempResult != null) {
                GetAgentCardCreditTranResult _temp = TempResult.Where(q => q.wYear == Year && q.wMonth == Month).FirstOrDefault();

                if (_temp.wCreditAmt != CreditAmt) {
                    TempResult.Remove(_temp);
                    _temp.wCreditAmt = CreditAmt;
                    _temp.RecordState = "Y";

                    TempResult.Add(_temp);
                    AgentCardCreditTranResult = new DataList<GetAgentCardCreditTranResult>(TempResult.OrderByDescending(x => x.wYear).OrderByDescending(x => x.wMonth));
                }
            }
        }
        #endregion


    }
}
