using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Expense.ViewModel {
    public class ExpTranOtherDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Cleanup();
            }

            if (_UcDateVM != null) {
                _UcDateVM.PropertyChanged -= _UcDateVM_PropertyChanged;
                _UcDateVM.Cleanup();
            }

            if (_UcAmountVM != null) {
                _UcAmountVM.PropertyChanged -= _UcUcAmountVM_PropertyChanged;
                _UcAmountVM.Cleanup();
            }

            if (_UcAmountVM1 != null) {
                _UcAmountVM1.PropertyChanged -= _UcUcAmountVM_PropertyChanged;
                _UcAmountVM1.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpTranOtherDtlViewModel>(TypeKey);
        }

        #region private properties
        private IExpenseRepository __repository;
        #endregion

        #region Constructor
        public ExpTranOtherDtlViewModel() {
            __repository = new ExpenseRepository();
        }

        #endregion

        #region Command
        #endregion

        #region getters and setters
        private ObservableCollection<GetOutstandingBFExpListByAgent_ExpenseResult> _GetOutstandingBFExpListByAgent;
        public ObservableCollection<GetOutstandingBFExpListByAgent_ExpenseResult> GetOutstandingBFExpListByAgent {
            get { return _GetOutstandingBFExpListByAgent; }
            set { Set(() => GetOutstandingBFExpListByAgent, ref _GetOutstandingBFExpListByAgent, value); }
        }

        private GetBFTran_ByRowIDResult _BFTranDtlResult;
        public GetBFTran_ByRowIDResult BFTranDtlResult {
            get { return _BFTranDtlResult; }
            set {
                Set(() => BFTranDtlResult, ref _BFTranDtlResult, value);
            }
        }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.IsShowCage = true;
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowCurrCode = true;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowAllCompany = false;
                    //_UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                }
                return _UcDateVM;
            }
        }

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                if (_UcAgentCodeVM == null) {
                    //2021-02-26, OP#42671, 戶口卡消費及部門功能解除不活躍限制
                    //_UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd) {
                        IncludeTerminate = "I"
                    };
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private UcAmountViewModel _UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel();
                    _UcAmountVM.IsTenk = false;
                    _UcAmountVM.IsEnabledwCurrCode = false;
                    _UcAmountVM.IsReadOnlywFxRate = true;
                    _UcAmountVM.wTxtAmount = Lang.txtBFAmt;
                    _UcAmountVM.VisCurrCode = Visibility.Collapsed;
                    _UcAmountVM.PropertyChanged += _UcUcAmountVM_PropertyChanged;
                }
                return _UcAmountVM;
            }
        }

        private UcAmountViewModel _UcAmountVM1;
        public UcAmountViewModel UcAmountVM1 {
            get {
                if (_UcAmountVM1 == null) {
                    _UcAmountVM1 = new UcAmountViewModel();
                    _UcAmountVM1.IsTenk = false;
                    _UcAmountVM1.IsEnabledwCurrCode = false;
                    _UcAmountVM1.IsReadOnlywFxRate = true;
                    _UcAmountVM1.wTxtAmount = Lang.txtBFCardAmt;
                    _UcAmountVM1.VisCurrCode = Visibility.Collapsed;
                    _UcAmountVM1.PropertyChanged += _UcUcAmountVM_PropertyChanged;
                }
                return _UcAmountVM1;
            }
        }

        private string _DataType;
        public string DataType {
            get { return _DataType; }
            set {
                Set(() => DataType, ref _DataType, value);
            }
        }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); } }

        private bool _IsEdit;
        public bool IsEdit { get { return _IsEdit; } set { Set(() => IsEdit, ref _IsEdit, value); } }

        private bool _IsVisableBFAmt = true;
        public bool IsVisableBFAmt { get { return _IsVisableBFAmt; } set { Set(() => IsVisableBFAmt, ref _IsVisableBFAmt, value); } }

        private bool _IsVisableBFCardAmt = true;
        public bool IsVisableBFCardAmt { get { return _IsVisableBFCardAmt; } set { Set(() => IsVisableBFCardAmt, ref _IsVisableBFCardAmt, value); } }

        private string _BFDrinkActionType;
        public string BFDrinkActionType {
            get { return _BFDrinkActionType; }
            set {
                Set(() => BFDrinkActionType, ref _BFDrinkActionType, value);
                DataType = (_BFDrinkActionType == "NEW_BFEXP") ? "E" : "R";
                RaisePropertyChanged("DataType");
                GetBFTranOutStanding();
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPTRANOTHERDTL;

            base.Set_ViewModel();
        }

        public override void Preload() {
            SetTitle();
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            PreSet();

            if (BFTranDtlResult.wDate == null || String.IsNullOrWhiteSpace(BFTranDtlResult.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            }

            if (((DataType == "E") && BFTranDtlResult.wInAmt == 0) || ((DataType != "E") && BFTranDtlResult.wOutAmt == 0)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            }

            if ((IsEdit && DataType == "E" && BFTranDtlResult.wInAmt < BFTranDtlResult.wTotSetAmt)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            if (DataType == "OER" && BFTranDtlResult.wOutAmt > BFTranDtlResult.wOutstandAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            decimal _wOutstandingBFExpAmt = 0;
            if (GetOutstandingBFExpListByAgent != null) {
                _wOutstandingBFExpAmt = GetOutstandingBFExpListByAgent.Where(w => w.wCompNo == UcCompanyVM.wCompNo && w.wCageCodeIn == UcCompanyVM.wCageCodeIn
                                                            && w.wCurrCode == UcCompanyVM.wCurrCode).Select(s => s.wOutstandingBFExpAmt).FirstOrDefault() ?? 0;
            }
            if (IsNew && DataType == "R" && BFTranDtlResult.wOutAmt > _wOutstandingBFExpAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            if (DataType == "OER" && !string.IsNullOrEmpty(BFTranDtlResult.wPeriodCodeIn_Process) && BFTranDtlResult.wPeriodCodeIn_Process.Length >= 12 &&//這裡是用來判斷歸還時 輸入期不能小於執行期
              string.Compare(UcDateVM.wYearMth, RollsMary.Share.Utils.GetPeriodCodeInYearMth(BFTranDtlResult.wPeriodCodeIn_Process)) < 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgYearMthNoLargerPeriodCodeIn_Process);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (LoginInfo.wCompNo != BFTranDtlResult.wCompNo) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            PreSet();
            if (BFTranDtlResult.wTotSetAmt != 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoSettleExisted + ", " + Lang.global_msgInfoNotAllowToDel);
                return false;
            }
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        #endregion

        #region private function
        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wYear":
                    case "wMonth":
                        GetBFTranOutStanding();
                        break;
                    default:
                        break;
                }
            }
        }

        private void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            var obj = (UcAgentViewModel)sender;
            if (e.PropertyName == "AgentData" && BFTranDtlResult != null && obj.AgentData != null) {
                GetBFTranOutStanding();
            }
        }

        private void _UcUcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            var obj = (UcAmountViewModel)sender;
            //2020-06-28_09:46:42  欠前消費 &  欠前卡消費， 一次只能填一個， 另一個Disable
            if (obj == UcAmountVM) {
                if (obj.wAmount != 0) {
                    UcAmountVM1.IsReadOnlywAmount = true;
                    UcAmountVM1.wAmount = 0;
                    BFTranDtlResult.wExpGroup = "";
                } else {
                    if (UcAmountVM1.IsReadOnlywAmount) {
                        UcAmountVM1.IsReadOnlywAmount = false;
                    }
                }
            } else {
                if (obj.wAmount != 0) {
                    UcAmountVM.IsReadOnlywAmount = true;
                    UcAmountVM.wAmount = 0;
                    BFTranDtlResult.wExpGroup = "UO";
                } else {
                    if (UcAmountVM.IsReadOnlywAmount) {
                        UcAmountVM.IsReadOnlywAmount = false;
                    }
         
                }
            }
            // BFTranDtlResult.wInAmt= UcAmountVM.wAmount;
        }

        private void SetTitle() {
            if (ParamIn != null) {
                //__rowid = ParamIn.bRowID;
                //__IsRtn = ParamIn.bRefNo == "Rtn" ? true : false;
                //RaisePropertyChanged("IsRtnFormVisable");
                //__IsRtnUpdate = (ParamIn.bData ?? "") == "Update";
            }
            //__IsNew = __rowid < 0;
            string _title = Lang.typeEXPTRANOTHERDTL_Core;
            SetDtlTitleName(_title);
            this.ModuleTitle = TitleName;
        }

        private void LoadData() {
            var param = ((ExpTranOtherMessage)ParamIn);
            IsNew = (param.bActionType == ActionType.INSERT);
            IsEdit = (param.bActionType == ActionType.EDIT);
            DataType = param.pDataType;

            if (IsNew) {
                LoadNewData(); // Add new point and new return point
            } else if (IsEdit) {
                BFTranDtlResult = param.pData;
                LoadEditData();
            }

            if (IsNew || DataType == "OER") {
                Set_CommandEnable(CommandLst.DelCommand, false);
            }

        }

        private async void GetBFTranOutStanding() {
            if (UcAgentCodeVM.AgentData != null) {
                GetOutstandingBFExpListByAgent_ExpenseRt _rt = new GetOutstandingBFExpListByAgent_ExpenseRt();
                _rt.pAgentCodeIn = UcAgentCodeVM.AgentData.wAgentCodeIn;
                if (DataType == "E") {
                    _rt.pYearMth = GetNextYearMth(UcDateVM.wYearMth);
                } else {
                    _rt.pYearMth = UcDateVM.wYearMth;
                }

                GetOutstandingBFExpListByAgent_ExpenseRp _rp = await __repository.GetOutstandingBFExpListByAgent_Expense(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetOutstandingBFExpListByAgent = new ObservableCollection<GetOutstandingBFExpListByAgent_ExpenseResult>(_rp.wLst);
                    } else {
                        if (GetOutstandingBFExpListByAgent != null) {
                            GetOutstandingBFExpListByAgent.Clear();
                        }
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            }
        }

        private void LoadNewData() {
            BFDrinkActionType = "NEW_BFEXP";

            UcCompanyVM.wLocation = LoginInfo.wLocation;
            UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == LoginInfo.wLocation).FirstOrDefault();
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
            UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            UcCompanyVM.wIsEnabled = true;

            UcAgentCodeVM.AgentData = null;
            UcAgentCodeVM.wAgentCode = "";
            UcAgentCodeVM.wAgentCName = "";
            UcAgentCodeVM.wIsEnabled = true;
            UcAgentCodeVM.GetAgentCommand.Execute(null);

            if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                var array = LoginInfo.wPeriodCodeIn.Split('_');
                UcDateVM.wYearMth = array[1];
            } else {
                UcDateVM.wYear = DateTime.Now.Year.ToString();
                UcDateVM.wMonth = DateTime.Now.Month.ToString().PadLeft(2, '0');
            }
            UcDateVM.wIsEnabled = true;

            BFTranDtlResult = new GetBFTran_ByRowIDResult() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wShift = LoginInfo.wInputShift[0],
                wDate = LoginInfo.wInputDate,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth),
                wAgentCodeIn = "",
                wFrAgentCodeIn = "",
                wCurrCode = LoginInfo.wCurrCode,
                wInAmt = 0,
                wOutAmt = 0,
                wExpirePeriod = "",
                wSettleTranNo = "",
                wTotSetAmt = 0,
                wLastSettleDate = null,
                wRemark = "",
                wBFRID = null,
                wPointType = "NORMAL"
            };
        }

        private void LoadEditData() {
            //Company 
            UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
            UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
            UcCompanyVM.wCageCodeIn = BFTranDtlResult.wCageCodeIn;
            UcCompanyVM.wCurrCode = BFTranDtlResult.wCurrCode;
            UcCompanyVM.wIsEnabled = false;
            //Agent 
            UcAgentCodeVM.Reset();
            UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
            //YearMth
            UcDateVM.wYear = (!string.IsNullOrEmpty(BFTranDtlResult.wYearMth)) ? BFTranDtlResult.wYearMth.Substring(0, 4) : "";
            UcDateVM.wMonth = (!string.IsNullOrEmpty(BFTranDtlResult.wYearMth)) ? BFTranDtlResult.wYearMth.Substring(4, 2) : "";

            if (BFTranDtlResult.wExpGroup == "UO") {
                IsVisableBFAmt = false;
                if (DataType == "E") {
                    UcAmountVM1.wAmount = BFTranDtlResult.wInAmt ?? 0;
                    UcAmountVM1.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;
                    UcDateVM.wIsEnabled = false;
                } else if (DataType == "R") {
                    UcAmountVM1.wAmount = BFTranDtlResult.wOutAmt ?? 0;
                    UcAmountVM1.wAmountHKD = BFTranDtlResult.wOutAmt ?? 0;
                    UcAmountVM1.IsReadOnlywAmount = true;
                    UcDateVM.wIsEnabled = false;
                } else if (DataType == "OER") {
                    UcAmountVM1.wAmount = BFTranDtlResult.wOutstandAmt ?? 0;
                    UcAmountVM1.wAmountHKD = BFTranDtlResult.wOutstandAmt ?? 0;
                    UcDateVM.wYearMth = GetNextYearMth(BFTranDtlResult.wYearMth);
                }
            } else {
                IsVisableBFCardAmt = false;
                if (DataType == "E") {
                    UcAmountVM.wAmount = BFTranDtlResult.wInAmt ?? 0;
                    UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;
                    UcDateVM.wIsEnabled = false;
                } else if (DataType == "R") {
                    UcAmountVM.wAmount = BFTranDtlResult.wOutAmt ?? 0;
                    UcAmountVM.wAmountHKD = BFTranDtlResult.wOutAmt ?? 0;
                    UcAmountVM.IsReadOnlywAmount = true;
                    UcDateVM.wIsEnabled = false;
                } else if (DataType == "OER") {
                    UcAmountVM.wAmount = BFTranDtlResult.wOutstandAmt ?? 0;
                    UcAmountVM.wAmountHKD = BFTranDtlResult.wOutstandAmt ?? 0;
                    UcDateVM.wYearMth = GetNextYearMth(BFTranDtlResult.wYearMth);
                }
            }
        }

        private void PreSet() {
            if (IsNew) {
                BFTranDtlResult.wCompNo = UcCompanyVM.wCompNo;
                BFTranDtlResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                BFTranDtlResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                BFTranDtlResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                BFTranDtlResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                BFTranDtlResult.wYearMth = UcDateVM.wYearMth;
                BFTranDtlResult.wItemGrp = BFTran.BFEXP.ToString();
                BFTranDtlResult.wSettleTranNo = "";
                BFTranDtlResult.wTotSetAmt = 0;
                BFTranDtlResult.wTotSetAmtHKD = 0;
                BFTranDtlResult.wLastSettleDate = null;
                BFTranDtlResult.wStatus = 'O';
                BFTranDtlResult.wBFRID = (BFTranDtlResult.wBFRID == -1) ? null : BFTranDtlResult.wBFRID;
            }

            if (BFTranDtlResult.wExpGroup == "UO" || UcAmountVM1.wAmount != 0) {
                if (DataType == "E") {
                    BFTranDtlResult.wInAmt = UcAmountVM1.wAmount;
                    BFTranDtlResult.wOutAmt = 0;
                    BFTranDtlResult.wOutAmtHKD = 0;
                } else {
                    BFTranDtlResult.wInAmt = 0;
                    BFTranDtlResult.wInAmtHKD = 0;
                    BFTranDtlResult.wOutAmt = UcAmountVM1.wAmount;
                }
            } else {
                if (DataType == "E") {
                    BFTranDtlResult.wInAmt = UcAmountVM.wAmount;
                    BFTranDtlResult.wOutAmt = 0;
                    BFTranDtlResult.wOutAmtHKD = 0;
                } else {
                    BFTranDtlResult.wInAmt = 0;
                    BFTranDtlResult.wInAmtHKD = 0;
                    BFTranDtlResult.wOutAmt = UcAmountVM.wAmount;
                }
            }

            BFTranDtlResult.wActionType = (DataType == "E") ? "" : "ADJ";
            BFTranDtlResult.wExpirePeriod = "";
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
        }

        private async void DeleteData() {
            string _rtn = await __repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, 'D');
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private async void SaveData() {
            char _pActionType = ' ';
            if (IsEdit && DataType == "OER") {
                _pActionType = 'R';
            } else if (IsNew) {
                _pActionType = 'I';
            } else if (IsEdit) {
                _pActionType = 'U';
            }

            //Set Currcode for calculate fxrate.
            //UcAmountVM.wCurrCode = UcCompanyVM.wCurrCode;
            //BFTranDtlResult.wCurrCode = UcCompanyVM.wCurrCode;
            //if (DataType == "E") {
            //    BFTranDtlResult.wInAmtHKD = UcAmountVM.wAmountHKD;
            //} else {
            //    BFTranDtlResult.wOutAmtHKD = UcAmountVM.wAmountHKD;
            //}
            //BFTranDtlResult.wFxRate = UcAmountVM.wFxRate;
            //BFTranDtlResult.wTotSetAmtHKD = BFTranDtlResult.wTotSetAmt * UcAmountVM.wFxRate;
            if (UcAmountVM.wAmount != 0) {
                GetUcAmountAmtHKD(UcAmountVM);
            } else {
                GetUcAmountAmtHKD(UcAmountVM1);
            }
            BFTranDtlResult.wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth);
            BFTranDtlResult.wYear = UcDateVM.wYear;
            BFTranDtlResult.wMonth = UcDateVM.wMonth;
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;//經手人是在提示Before_SaveCommand之後的

            string _rtn = await __repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, _pActionType);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private void GetUcAmountAmtHKD(UcAmountViewModel UcAmount) {
            UcAmount.wCurrCode = UcCompanyVM.wCurrCode;
            BFTranDtlResult.wCurrCode = UcCompanyVM.wCurrCode;
            if (DataType == "E") {
                BFTranDtlResult.wInAmtHKD = UcAmount.wAmountHKD;
            } else {
                BFTranDtlResult.wOutAmtHKD = UcAmount.wAmountHKD;
            }
            BFTranDtlResult.wFxRate = UcAmount.wFxRate;
            BFTranDtlResult.wTotSetAmtHKD = BFTranDtlResult.wTotSetAmt * UcAmount.wFxRate;
        }

        private string GetNextYearMth(string pCurYearMth) {
            DateTime _datetime = Convert.ToDateTime(pCurYearMth.Substring(0, 4) + "/" + pCurYearMth.Substring(4, 2) + "/01");
            _datetime = _datetime.AddMonths(1);

            return _datetime.ToString(ConstantString.STR_DATE_YEARMTH);
        }
        #endregion


        /*
        #region properties
        private IExpenseRepository __repository;
        //由此判斷是否為欠前歸還頁面
        private bool __IsRtn = false;
        //判斷是否為新增
        private bool __IsNew = false;
        //判斷是僅為修改還款
        private bool __IsRtnUpdate = false;
        private long __rowid;
        #endregion properties

        #region Constructor
        public ExpTranOtherDtlViewModel() {
            __repository = new ExpenseRepository();
        }

        #endregion Constructor

        #region getter and setter

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowCurrCode = true;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateViewModel _UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                }
                return _UcDateVM;
            }
        }

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private UcAmountViewModel _UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel();
                    _UcAmountVM.IsTenk = false;
                    _UcAmountVM.wTxtAmount = Lang.txtBFAmt;
                    _UcAmountVM.wTxtAmountHKD = Lang.txtBFAmtHKD;
                    _UcAmountVM.wTxtFxRate = Lang.wCurrRate;
                    _UcAmountVM.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM.PropertyChanged += _UcAmountVM_PropertyChanged;
                    _UcAmountVM.BorderColor = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Colors.Brown);
                    _UcAmountVM.IsChgCompNoToChgCurrCode = true;
                }
                return _UcAmountVM;
            }
        }

        private Visibility _editVisable = Visibility.Visible;
        public Visibility EditVisable { get { return _editVisable; } set { Set(() => EditVisable, ref _editVisable, value); } }

        public Visibility IsRtnFormVisable { get { return __IsRtn ? Visibility.Visible : Visibility.Collapsed; } }

        private GetBFTran_ByRowIDResult _BFTranDtlResult;
        public GetBFTran_ByRowIDResult BFTranDtlResult { get { return _BFTranDtlResult; } set { Set(() => BFTranDtlResult, ref _BFTranDtlResult, value); } }

        #endregion getter and setter

        #region public functions

        public override void Preload() {
            SetTitle();
            LoadData();
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPTRANOTHERDTL;
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {


            PreSet();
            if (!Validation())
                return false;
            //if (BFTranDtlResult.wDate == null || String.IsNullOrWhiteSpace(BFTranDtlResult.wAgentCodeIn)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
            //    return false;
            //} else if ((__IsRtn && BFTranDtlResult.wOutAmt == 0) || (!__IsRtn && BFTranDtlResult.wInAmt == 0)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
            //    return false;
            //} else if (__IsRtn == true && BFTranDtlResult.wOutAmt > BFTranDtlResult.wOutstandAmt) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
            //    return false;
            //} else if (string.IsNullOrEmpty(BFTranDtlResult.wCurrCode)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoNotCurrCode);
            //    return false;
            //}
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {

            if (LoginInfo.wCompNo != BFTranDtlResult.wCompNo) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            PreSet();
            if (BFTranDtlResult.wTotSetAmt != 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoSettleExisted + ", " + Lang.global_msgInfoNotAllowToDel);
                return false;
            }
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Cleanup();
            }

            if (_UcDateVM != null) {
                _UcDateVM.PropertyChanged -= _UcDateVM_PropertyChanged;
                _UcDateVM.Cleanup();
            }

            if (_UcAmountVM != null) {
                _UcAmountVM.PropertyChanged -= _UcAmountVM_PropertyChanged;
                _UcAmountVM.Cleanup();
            }

            if (_UcCompanyVM != null) {
                _UcCompanyVM.PropertyChanged -= _UcCompanyVM_PropertyChanged;
                _UcCompanyVM.Cleanup();
            }

            base.Cleanup();
        }

        #endregion public functions

        #region private functions

        private void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
            //上述寫法當wAgentCodeIn改變時AgentData并沒有記錄，所以下面方法永遠不可能執行
            if (BFTranDtlResult != null) {
                switch (e.PropertyName) {
                    case "wAgentCodeIn":
                        GetBFTranOutStanding(UcCompanyVM.wCompNo, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.BFEXP.ToString(), UcAmountVM.wCurrCode);
                        break;
                    default:
                        break;
                }
            }
        }

        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (__IsRtn && __IsNew && BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wYear":
                    case "wMonth":
                        GetBFTranOutStanding(UcCompanyVM.wCompNo, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.BFEXP.ToString(), UcAmountVM.wCurrCode);
                        break;
                    default:
                        break;
                }
            }
        }

        private void _UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (__IsRtn && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wCurrCode":
                        GetBFTranOutStanding(UcCompanyVM.wCompNo, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.BFEXP.ToString(), UcAmountVM.wCurrCode);
                        break;
                    default:
                        break;
                }
            }
        }

        private void _UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
            //上述寫法當wAgentCodeIn改變時AgentData并沒有記錄，所以下面方法永遠不可能執行
            if (BFTranDtlResult != null) {
                switch (e.PropertyName) {
                    case "wCompNo":
                        UcAmountVM.wCompNo = UcCompanyVM.wCompNo;
                        break;
                    default:
                        break;
                }
            }
        }

        private async void GetBFTranOutStanding(int pCompNo, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode) {
            if (!__IsNew) {
                //if (BFTranDtlResult != null) {
                //    BFTranDtlResult.wOutstandAmt = _u.wResult.wOutstandAmt;
                //    BFTranDtlResult.wOutstandAmtHKD = _u.wResult.wOutstandAmtHKD;
                //}
            }
            if (UcAgentCodeVM.wAgentCodeIn != null) {
                GetBFTranOutStandingRp _u = await __repository.GetBFTranOutStanding(pCompNo, pYearMth, pAgentCodeIn, pItemGrp, pCurrCode);
                //_u.bPageNum = _UcPagerVM.PageNum;
                //_u.bPageSize = _UcPagerVM.PageSize;
                if (_u.wResult != null) {
                    if (BFTranDtlResult != null) {
                        BFTranDtlResult.wOutstandAmt = _u.wResult.wOutstandAmt;
                        BFTranDtlResult.wOutstandAmtHKD = _u.wResult.wOutstandAmtHKD;
                    }
                    //_UcPagerVM.RecordCount = BFTranResult.FirstOrDefault().wCnt ?? 0;
                }
            }

            //else {
            //    _UcPagerVM.RecordCount = 0;
            //    if (BFTranResult != null)
            //        BFTranResult.Clear();

            //    ////ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            //}
        }

        private async void LoadData() {
            try {
                if (__IsNew) {
                    //當是欠前消費
                    if (!__IsRtn) {
                        UcAmountVM.wAmount = 0;
                        UcAmountVM.IsEnabledwCurrCode = true;
                        UcAmountVM.wTxtAmount = Lang.txtBFAmt;
                        UcAmountVM.wTxtAmountHKD = Lang.txtBFAmtHKD;
                        UcAmountVM.wCurrCode = "HKD";
                    }
                    //當是欠前歸還
                    else {
                        UcAmountVM.wAmount = 0;
                        UcAmountVM.IsEnabledwCurrCode = true;
                        UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
                        UcAmountVM.wCurrCode = "HKD";
                    }
                    LoadNewData();
                    EditVisable = Visibility.Collapsed;
                    Set_CommandEnable(CommandLst.DelCommand, false);
                } else {
                    GetBFTran_ByRowIDRp _rp = await __repository.GetBFTranByRowId(__rowid);
                    if (_rp.msg == "OK") {
                        BFTranDtlResult = _rp.wResult;
                        Set_CommandEnable(CommandLst.SaveCommand, BFTranDtlResult != null && LoginInfo.wCompNo == BFTranDtlResult.wCompNo);
                        Set_CommandEnable(CommandLst.DelCommand, BFTranDtlResult != null && LoginInfo.wCompNo == BFTranDtlResult.wCompNo);
                    } else {
                        ShowMessage(DialogType.Error, Lang.txtError + "\n" + _rp.msg);
                    }
                    if (!__IsRtn) {

                        UcAgentCodeVM.Reset();
                        UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
                        UcAgentCodeVM.GetAgentCommand.Execute(null);
                        UcAgentCodeVM.wIsEnabled = false;

                        UcAmountVM.IsEnabledwCurrCode = false;
                        UcAmountVM.wTxtAmount = Lang.txtBFAmt;
                        UcAmountVM.wTxtAmountHKD = Lang.txtBFAmtHKD;
                        UcAmountVM.IsReadOnlywFxRate = true;
                        UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
                        UcAmountVM.wAmount = BFTranDtlResult.wInAmt ?? 0;
                        UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;

                        UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
                        UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
                        UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
                        UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
                        UcCompanyVM.wIsEnabled = false;

                        UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
                        UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
                        UcDateVM.wIsEnabled = false;

                    } else {
                        UcAgentCodeVM.Reset();
                        UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
                        UcAgentCodeVM.GetAgentCommand.Execute(null);
                        UcAgentCodeVM.wIsEnabled = __IsRtnUpdate;

                        UcAmountVM.IsEnabledwCurrCode = true;
                        UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
                        UcAmountVM.IsReadOnlywFxRate = true;
                        UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
                        UcAmountVM.wAmount = BFTranDtlResult.wOutAmt ?? 0;

                        UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
                        UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
                        UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
                        UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
                        UcCompanyVM.wIsEnabled = false;

                        UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
                        UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
                        UcDateVM.wIsEnabled = false;
                    }
                }
            } finally {

            }
        }

        private void LoadNewData() {
            UcAgentCodeVM.wIsEnabled = true;
            UcCompanyVM.wLocation = LoginInfo.wLocation;
            UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == LoginInfo.wLocation).FirstOrDefault();
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            UcCompanyVM.wIsEnabled = true;
            UcAgentCodeVM.wAgentCode = "";
            UcAgentCodeVM.AgentData = null;
            UcAgentCodeVM.wAgentCName = "";
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                var array = LoginInfo.wPeriodCodeIn.Split('_');
                UcDateVM.wYearMth = array[1];
            } else {
                UcDateVM.wYear = DateTime.Now.Year.ToString();
                UcDateVM.wMonth = DateTime.Now.Month.ToString().PadLeft(2, '0');
            }
            UcDateVM.wIsEnabled = true;

            BFTranDtlResult = new GetBFTran_ByRowIDResult() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wShift = LoginInfo.wInputShift[0],
                wDate = LoginInfo.wInputDate,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth),
                wAgentCodeIn = "",
                wFrAgentCodeIn = "",
                wCurrCode = LoginInfo.wCurrCode,
                wInAmt = __IsRtn ? 0 : 1,
                wOutAmt = __IsRtn ? 1 : 0,
                wExpirePeriod = "",
                wSettleTranNo = "",
                wTotSetAmt = 0,
                wLastSettleDate = null,
                wRemark = "",
                wBFRID = null
            };
        }

        private void SetTitle() {
            if (ParamIn != null) {
                __rowid = ParamIn.bRowID;
                __IsRtn = ParamIn.bRefNo == "Rtn" ? true : false;
                RaisePropertyChanged("IsRtnFormVisable");
                __IsRtnUpdate = (ParamIn.bData ?? "") == "Update";
            }
            __IsNew = __rowid < 0;
            string _title = __IsRtn ? Lang.wBFExpRtnAmount : Lang.global_txtBFExpAmt;
            SetDtlTitleName(_title);
            this.ModuleTitle = TitleName;
        }

        private void PreSet() {
            if (__IsNew) {
                BFTranDtlResult.wCompNo = UcCompanyVM.wCompNo;
                BFTranDtlResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                BFTranDtlResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                BFTranDtlResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                BFTranDtlResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                BFTranDtlResult.wYearMth = UcDateVM.wYearMth;
                BFTranDtlResult.wItemGrp = BFTran.BFEXP.ToString();
                BFTranDtlResult.wSettleTranNo = "";
                BFTranDtlResult.wTotSetAmt = 0;
                BFTranDtlResult.wTotSetAmtHKD = 0;
                BFTranDtlResult.wLastSettleDate = null;
                BFTranDtlResult.wStatus = 'O';
                BFTranDtlResult.wBFRID = (BFTranDtlResult.wBFRID == -1) ? null : BFTranDtlResult.wBFRID;
            } else {
                BFTranDtlResult.wCompNo = LoginInfo.wCompNo;
                BFTranDtlResult.wCageCodeIn = LoginInfo.wCageCodeIn;
                BFTranDtlResult.wShift = LoginInfo.wInputShift[0];
                BFTranDtlResult.wDate = LoginInfo.wInputDate;
                BFTranDtlResult.wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth);
                BFTranDtlResult.wExpirePeriod = String.Empty;
                BFTranDtlResult.wSettleTranNo = String.Empty;
            }

            if (__IsRtn) {
                //BFTranDtlResult.wFxRate = (decimal)nuOutAmt.numFxRate.Value;
                BFTranDtlResult.wInAmt = 0;
                BFTranDtlResult.wInAmtHKD = 0;
                BFTranDtlResult.wOutAmt = UcAmountVM.wAmount;
                BFTranDtlResult.wOutAmtHKD = UcAmountVM.wAmountHKD;

            } else {
                //BFTranDtlResult.wFxRate = (decimal)nuInAmt.numFxRate.Value;
                BFTranDtlResult.wOutAmt = 0;
                BFTranDtlResult.wOutAmtHKD = 0;
                BFTranDtlResult.wInAmt = UcAmountVM.wAmount;
                BFTranDtlResult.wInAmtHKD = UcAmountVM.wAmountHKD;
            }
            BFTranDtlResult.wCurrCode = UcAmountVM.wCurrCode;
            BFTranDtlResult.wFxRate = UcAmountVM.wFxRate;

            BFTranDtlResult.wTotSetAmtHKD = BFTranDtlResult.wTotSetAmt * UcAmountVM.wFxRate;
            BFTranDtlResult.wActionType = __IsRtn ? "ADJ" : "";
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;//这个是save的时候调用

        }

        private async void DeleteData() {
            string _rtn = await __repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, 'D');
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private async void SaveData() {
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;//經手人是在提示Before_SaveCommand之後的
            string _rtn = await __repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, __IsRtn && !__IsNew && !__IsRtnUpdate ? 'R' : (__IsNew ? 'I' : 'U'));
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private bool Validation() {
            if (BFTranDtlResult == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsEditInfo);
                return false;
            }

            if (LoginInfo.wCompNo != BFTranDtlResult.wCompNo) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            if (__IsRtn == true && BFTranDtlResult.wOutAmt > (BFTranDtlResult.wOutstandAmt ?? 0)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
            {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wDate),BFTranDtlResult.wDate == null },
            {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAgentCode), String.IsNullOrWhiteSpace(BFTranDtlResult.wAgentCodeIn) },
            {string.Format(Lang.global_msgErrFieldCannotBeZero, UcAmountVM.wTxtAmount), (__IsRtn && BFTranDtlResult.wOutAmt == 0) || (!__IsRtn && BFTranDtlResult.wInAmt == 0)},
            {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wCurrCode), string.IsNullOrEmpty(BFTranDtlResult.wCurrCode) }
                });


        }

        #endregion private functions
        */
    }
}
