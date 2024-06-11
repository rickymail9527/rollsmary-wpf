
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.View.Popup;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->卡消費管理Dtl
    /// </summary>
    public class ExpTranCardDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {


        //Command Function
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpTranCardDtlViewModel>(TypeKey);
        }
        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPTRANCARDDTL;
            ModuleTitle = Lang.txtExpTranCardDtl;

            SetDtlTitleName(Lang.txtExpTranCardDtl);

            base.Set_ViewModel();
        }

        public override void Preload() {
            var param = ((EditExpTranCardMessage)ParamIn);

            if (param.RowId > 0 && param.pActionType == 'U') {
                LoadData();
            } else {
                Set_CommandEnable(CommandLst.DelCommand, false);

                ExpTranCardResult = new GetExpTranCard_ByRowIDResult() {

                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wShift = LoginInfo.wInputShift[0],
                    wDate = (DateTime)LoginInfo.wInputDate,
                    wCurDateTime = null,
                    wCustName = "",
                    wExpTypeCode = "",
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wExpCName = "",
                    wExpEName = "",
                    wExpSubCName = "",
                    wExpSubEName = "",
                    wCurCode = LoginInfo.wCurrCode,
                    wPrice = 0,
                    wUnit = 1,
                    wAmount = 0,
                    wRemark = "",
                    wRoomNo = "",
                    wRoomCfmCode = "",
                    wRoomExpAmt = 0,
                    wExpLocation = "",
                    wExpType = "E",
                    wExpGroup = "UO",
                    wDeductType = "DC",
                    wVoucherNo = "",
                    wNight = 0,
                    wPrtPage = 1,
                    wPrtRow = 1,
                    wIsAdj = 'Y',
                    wExpCategory = "",
                    wGuid = "",
                    wIsDeposit = 'N',
                    wIsDepositDone = 'N',
                    wProductCategory = "",
                    wProductDetail = "",
                    wBookingRid = -1,
                    wBookingActionRid = -1,
                    wIsDepositExposed = 'N',
                    wBookingStatus = ""
                };

                if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                    var array = LoginInfo.wPeriodCodeIn.Split('_');
                    UcDateVM.wYearMth = array[1];
                }
            }

            LoadCompCage();

            base.Preload();
        }

        public List<CurrencyModel> CurrencyList {
            get {
                return SysInfo.CurrencyList.Where(q => LoginInfo.wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
            }
        }

        public bool IsNew {
            get {
                return ((EditExpTranCardMessage)ParamIn).bActionType == ActionType.INSERT;
            }
        }

        public Visibility EditVisable {
            get {
                return (((EditExpTranCardMessage)ParamIn).bActionType == ActionType.INSERT) ? Visibility.Collapsed : Visibility.Visible;
            }
        }


        private ICommand __SelectedCardChgCommand;
        public ICommand SelectedCardChgCommand {
            get {
                if (__SelectedCardChgCommand == null) {
                    __SelectedCardChgCommand = new RelayCommand(() => SelectedCardChg());
                }
                return __SelectedCardChgCommand;
            }
        }


        private void SelectedCardChg() {

            //SelectedCardCodeIn



        }

        private GetExpTranCard_ByRowIDResult _ExpTranCardResult;
        public GetExpTranCard_ByRowIDResult ExpTranCardResult { get { return _ExpTranCardResult; } set { Set(() => ExpTranCardResult, ref _ExpTranCardResult, value); } }

        private ObservableCollection<GetCompCageListResult> _CompCageResult;
        public ObservableCollection<GetCompCageListResult> CompCageResult { get { return _CompCageResult; } set { Set(() => CompCageResult, ref _CompCageResult, value); } }

        private ObservableCollection<GetAgentCardResult> _AgentCardResult;
        public ObservableCollection<GetAgentCardResult> AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

        private GetCompCageListResult _SelectedCompany;
        public GetCompCageListResult SelectedCompany { get { return _SelectedCompany; } set { Set(() => SelectedCompany, ref _SelectedCompany, value); } }

        private List<string> _Years;
        public List<string> Years { get { return _Years; } set { Set(() => Years, ref _Years, value); } }

        private List<string> _Months;
        public List<string> Months { get { return _Months; } set { Set(() => Months, ref _Months, value); } }


        private string _SelectedCardCodeIn;

        public string SelectedCardCodeIn { get { return _SelectedCardCodeIn; } set { Set(() => SelectedCardCodeIn, ref _SelectedCardCodeIn, value); } }


        //private string _AgentCodeIn;
        //public string AgentCodeIn {
        //    get { return _AgentCodeIn; }
        //    set {
        //        Set(() => AgentCodeIn, ref _AgentCodeIn, value);
        //        if (!String.IsNullOrWhiteSpace(value)) {
        //            LoadAgentCard(value);
        //        }

        //    }
        //}
        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowCage = true;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowDropDownComp = true;

                }
                return _UcCompanyVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    //2021-02-26, OP#42671, 戶口卡消費及部門功能解除不活躍限制
                    //_UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd) {
                        IncludeTerminate = "I"
                    };
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }


        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    //_UcDateVM.IsShowDate = Get_Record(SearchControl.Date).pDateIsShowDate;
                    _UcDateVM.IsShowYearMth = true;
                    //_UcDateVM.IsShowYear = Get_Record(SearchControl.Date).pDateIsShowYear;
                }
                return _UcDateVM;
            }
        }

        public override bool Before_SaveCommand() {
            if (!Validation())
                return false;


            //Do Checking in Before Command, it will run before all action code checking
            //if (UcDateVM.wYearMth == null || UcAgentCodeVM.AgentData == null || ExpTranCardResult.wCurCode == null) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + ": " + Lang.wDate + "," + Lang.wAgentCode + "," + Lang.wCurrCode);
            //    return false;
            //}







            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (LoginInfo.wCompNo != ExpTranCardResult.wCompNo) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoCannotEditOtherCompanyData);
                return false;
            }

            return base.Before_DelCommand();
        }
        public override void Run_SaveCommand() {
            var param = ((EditExpTranCardMessage)ParamIn);
            ExpTranCardResult.wUpdBy = base.UpdateUserRid ?? 0;
            ExpTranCardResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            ExpTranCardResult.wAmount = ExpTranCardResult.wPrice * ExpTranCardResult.wUnit;
            ExpTranCardResult.wVoucherDt = ExpTranCardResult.wDate;

            if (param.bActionType == ActionType.INSERT) {
                ExpTranCardResult.wCompNo = UcCompanyVM.wCompNo;
                ExpTranCardResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                ExpTranCardResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                ExpTranCardResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                ExpTranCardResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                ExpTranCardResult.wYearMth = UcDateVM.wYearMth;
            }
            SaveData();
            //base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            DeleteData();
            //}
        }

        #region Function

        void _UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    LoadAgentCard(UcAgentCodeVM.wAgentCodeIn);
                    break;
                default:
                    break;
            }
        }
        private async void LoadCompCage() {
            //ddsCompCage.QueryParameters.Add(new Parameter { ParameterName = "pCompNo", Value = AcsShared.LoginInfo.wCompMainNo });
            //ddsCompCage.QueryParameters.Add(new Parameter { ParameterName = "pShowCompNo", Value = 0 });
            //ddsCompCage.QueryParameters.Add(new Parameter { ParameterName = "pShowCageCodeIn", Value = "" });
            //ddsCompCage.QueryParameters.Add(new Parameter { ParameterName = "pShowType", Value = 2 });
            //ddsCompCage.QueryParameters.Add(new Parameter { ParameterName = "pLineGrp", Value = AcsShared.LoginInfo.wLineGrp });
            GetCompCageRt _pRt = new GetCompCageRt() {
                bMainCompNo = LoginInfo.wCompMainNo,
                wShowCompNo = 0,
                wShowCageCodeIn = "",
                wShowType = 2,
                wLineGrp = LoginInfo.wLineGrp
            };
            GetCompCageListRp _u = await _repository.GetCompCageLst(_pRt);
            CompCageResult = new ObservableCollection<GetCompCageListResult>(_u.mLst);
        }
        private async void LoadAgentCard(string agentCodeIn) {
            GetAgentCardRp _u = await _repository.GetAgentCard(agentCodeIn);
            AgentCardResult = new ObservableCollection<GetAgentCardResult>(_u.mLst);
            //  if (AgentCardResult != null && AgentCardResult.Count > 0) {
            ExpTranCardResult.wCardCodeIn = AgentCardResult.Select(s => s.wCardCodeIn).FirstOrDefault();
            //    }
        }

        private async void LoadData() {

            UcDateVM.wIsEnabled = false;
            GetExpTranCard_ByRowIDRp _u = await _repository.GetExpTranCard_ByRowId((ParamIn == null) ? -1 : ((EditExpTranCardMessage)ParamIn).RowId);
            ExpTranCardResult = _u.wLst;
            Set_CommandEnable(CommandLst.DelCommand, ExpTranCardResult != null && LoginInfo.wCompNo == ExpTranCardResult.wCompNo && LoginInfo.wCageCodeIn == ExpTranCardResult.wCageCodeIn);
            Set_CommandEnable(CommandLst.SaveCommand, ExpTranCardResult != null && LoginInfo.wCompNo == ExpTranCardResult.wCompNo && LoginInfo.wCageCodeIn == ExpTranCardResult.wCageCodeIn);
            if (ExpTranCardResult != null) {
                UcAgentCodeVM.wAgentCodeIn = ExpTranCardResult.wAgentCodeIn;
                //UcAgentCodeVM.GetAgentCommand.Execute(null);
                UcDateVM.wYearMth = ExpTranCardResult.wYearMth;

                UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(e => e.wCompNo == ExpTranCardResult.wCompNo && e.wCageCodeIn == ExpTranCardResult.wCageCodeIn).FirstOrDefault();
            }
        }
        //private void LoadYearMth() {
        //    var lstYears = new List<string>();
        //    int thisYear = DateTime.UtcNow.AddHours(8).Year;
        //    for (int i = thisYear - 3; i <= thisYear + 3; i++) {
        //        lstYears.Add(i.ToString());
        //    }
        //    Years = lstYears;
        //    List<string> lstMonths = new List<string>();
        //    for (int i = 1; i <= 12; i++) {
        //        lstMonths.Add(i.ToString().PadLeft(2, '0'));
        //    }
        //    Months = lstMonths;
        //}
        private void Call_ExpenseSMSPreview(SetProcessExpTranResult[] wlst) {

            DataList<RollsMary.Base.BaseService.GetAgentCardResult> baseAgentCardResult = new DataList<RollsMary.Base.BaseService.GetAgentCardResult>();
            string codein = ExpTranCardResult.wCardCodeIn;


            foreach (GetAgentCardResult item in AgentCardResult) {
                baseAgentCardResult.Add(new Base.BaseService.GetAgentCardResult() {

                    RowID = item.RowID,
                    wAgentCode = item.wAgentCode,
                    wAgentCodeIn = item.wAgentCodeIn,
                    wAgentCode_Display = item.wAgentCode_Display,
                    wAgentCName = item.wAgentCName,
                    wCardNo = item.wCardNo,
                    wCardCodeIn = item.wCardCodeIn,
                    wCName_Last = item.wCName_Last,
                    wCName_First = item.wCName_First,
                    wType = item.wType,
                    wIdNo = item.wIdNo,
                    wAccountType = item.wAccountType,
                    wTelNo = item.wTelNo,
                    wTelCountryCode = item.wTelCountryCode,
                    wFullTel = item.wTelNo == null ? "" : ("+" + item.wTelCountryCode + "-" + item.wTelNo),
                    wHolderCName = item.wCName_Last + item.wCName_First

                });
            }





            ModelBase _param = new ModelBase() {
                bRowID = wlst[0].RowID ?? 0,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.POPUPEXPENSESMSPREVIEW,
                bData = baseAgentCardResult,
                bRefNo = "SMS_EXPENSE",
                bFlowCd = "POPUPEXPENSESMSPREVIEW",
                bPageActionType = SMSTemplateType.SMS_EXPENSE,


            };

            //  ObservableCollection<GetAgentCardResult>
            CreatePopup(typeof(PopupExpenseSMSPreviewView), _param.bFunctionCd, _param, true);

        }

        private async void SaveData() {
            SetExpTranCardRp _rtn = new SetExpTranCardRp();
            _rtn = await _repository.SetExpTranCard(new List<GetExpTranCard_ByRowIDResult>() { ExpTranCardResult }, ((EditExpTranCardMessage)ParamIn).pActionType);
            if (_rtn.msg == "OK") {

                /*
                    OP#1191
                    客戶反應會有Exception Caught，所以，先暫時註解。
                    主要原因，是因為找不到會員卡mAgentCard的資料
                    mAgentCard table in SE PRD or LAB no data
                 
                 */
                //Call_ExpenseSMSPreview(_rtn.wLst); //OP#1191 AgentCard SMS 註解
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn.msg, Thread.CurrentThread.CurrentUICulture));
            }
        }

        private async void DeleteData() {
            SetExpTranCardRp _rtn = new SetExpTranCardRp();
            _rtn = await _repository.SetExpTranCard(new List<GetExpTranCard_ByRowIDResult>() { ExpTranCardResult }, 'D');
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn.msg, Thread.CurrentThread.CurrentUICulture));
            }
        }

        private bool Validation() {
            if (LoginInfo.wCompNo != ExpTranCardResult.wCompNo) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
                  {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wYearMth) ,string.IsNullOrEmpty(UcDateVM.wYearMth)},
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAgentCode), UcAgentCodeVM.wAgentCodeIn==null},
                 {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wCurrCode) ,string.IsNullOrEmpty(ExpTranCardResult.wCurCode)},

            });
        }

        //public override void px_ProcessAction(string pFunctionCd, string pActionType, MessageBase pParam) {
        //    //base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        //}

        #endregion
    }
}
