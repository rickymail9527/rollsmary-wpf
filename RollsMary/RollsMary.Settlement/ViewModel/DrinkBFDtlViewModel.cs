using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Settlement.ViewModel {
    public class DrinkBFDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DrinkBFDtlViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public DrinkBFDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region Command

        #endregion

        #region getters and setters

        private ObservableCollection<GetOutstandingBFPointListByAgent_SettlementResult> _GetOutstandingBFPointListByAgent;
        public ObservableCollection<GetOutstandingBFPointListByAgent_SettlementResult> GetOutstandingBFPointListByAgent {
            get { return _GetOutstandingBFPointListByAgent; }
            set { Set(() => GetOutstandingBFPointListByAgent, ref _GetOutstandingBFPointListByAgent, value); }
        }

        private GetBFTran_ByRowIDResult _BFTranDtlResult;
        public GetBFTran_ByRowIDResult BFTranDtlResult {
            get { return _BFTranDtlResult; }
            set {
                Set(() => BFTranDtlResult, ref _BFTranDtlResult, value);
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.IsShowCage = true;
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowCurrCode = true;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowAllCompany = false;
                }
                return _UcCompanyVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMthText = Lang.txtInputPeriod;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                }
                return _UcDateVM;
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

        private RollsMary.Base.ViewModel.UserControls.UcAmountViewModel _UcAmountVM;
        public RollsMary.Base.ViewModel.UserControls.UcAmountViewModel UcAmountVM {
            get {
                //Load when using control
                if (_UcAmountVM == null) {
                    _UcAmountVM = new RollsMary.Base.ViewModel.UserControls.UcAmountViewModel();
                    _UcAmountVM.IsTenk = false;
                    _UcAmountVM.IsEnabledwCurrCode = false;
                    _UcAmountVM.IsReadOnlywFxRate = true;
                    _UcAmountVM.wTxtAmount = Lang.txtPoint;
                    _UcAmountVM.VisCurrCode = Visibility.Collapsed;
                }
                return _UcAmountVM;
            }
        }

        private string _DataType;
        public string DataType {
            get { return _DataType; }
            set {
                Set(() => DataType, ref _DataType, value);
                RaisePropertyChanged("Vis_ExpireYearMth");
            }
        }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); } }

        private bool _IsEdit;
        public bool IsEdit { get { return _IsEdit; } set { Set(() => IsEdit, ref _IsEdit, value); } }

        private bool _Vis_ExpireYearMth;
        public bool Vis_ExpireYearMth { get { return (DataType == "P"); } set { Set(() => Vis_ExpireYearMth, ref _Vis_ExpireYearMth, value); } }

        private string _BFDrinkActionType;
        public string BFDrinkActionType {
            get { return _BFDrinkActionType; }
            set {
                Set(() => BFDrinkActionType, ref _BFDrinkActionType, value);
                DataType = (_BFDrinkActionType == "NEW_BFPOINT") ? "P" : "R";
                RaisePropertyChanged("DataType");
                GetBFTranOutStanding();
            }
        }

        private bool _IsEnableExpireYearMth = true;
        public bool IsEnableExpireYearMth { get { return _IsEnableExpireYearMth; } set { Set(() => IsEnableExpireYearMth, ref _IsEnableExpireYearMth, value); } }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DRINKBFDTL;
            TitleName = Lang.typeDRINKBFDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (BFTranDtlResult == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsEditInfo);
                return false;
            }
            if ((string.IsNullOrEmpty(BFTranDtlResult.wExpirePeriod) || BFTranDtlResult.wExpirePeriod.Length < 6) && Vis_ExpireYearMth) {
                ShowMessage(DialogType.Information, Lang.msgInvalidData + ":" + Lang.wExpirePeriod);
                return false;
            }

            PreSet();
            if (BFTranDtlResult.wDate == null || String.IsNullOrWhiteSpace(BFTranDtlResult.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            }

            if (((DataType == "P") && BFTranDtlResult.wInAmt == 0) || ((DataType != "P") && BFTranDtlResult.wOutAmt == 0)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            }

            if ((IsEdit && DataType == "P" && BFTranDtlResult.wInAmt < BFTranDtlResult.wTotSetAmt)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            if (DataType == "OPR" && BFTranDtlResult.wOutAmt > BFTranDtlResult.wOutstandAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            if (IsNew && (DataType == "P") && int.Parse(BFTranDtlResult.wYearMth) >= int.Parse((string.IsNullOrEmpty(BFTranDtlResult.wExpirePeriod) ? "0" : BFTranDtlResult.wExpirePeriod))) {
                ShowMessage(DialogType.Caution, Lang.global_msgExpireYearMthNoLargerPeriodCodeIn_Process);
                return false;
            }

            decimal _wOutstandingBFPointAmt = 0;
            if (GetOutstandingBFPointListByAgent != null) {
                _wOutstandingBFPointAmt = GetOutstandingBFPointListByAgent.Where(w => w.wCompNo == UcCompanyVM.wCompNo && w.wCageCodeIn == UcCompanyVM.wCageCodeIn
                                                            && w.wCurrCode == UcCompanyVM.wCurrCode
                                                            && w.wPointType == BFTranDtlResult.wPointType).Select(s => s.wOutstandingBFPointAmt).FirstOrDefault() ?? 0;
            }
            if (IsNew && DataType == "R" && BFTranDtlResult.wOutAmt > _wOutstandingBFPointAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            }

            if (DataType == "OPR" && !string.IsNullOrEmpty(BFTranDtlResult.wPeriodCodeIn_Process) && BFTranDtlResult.wPeriodCodeIn_Process.Length >= 12 &&//這裡是用來判斷歸還時 輸入期不能小於執行期
              string.Compare(UcDateVM.wYearMth, RollsMary.Share.Utils.GetPeriodCodeInYearMth(BFTranDtlResult.wPeriodCodeIn_Process)) < 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgYearMthNoLargerPeriodCodeIn_Process);
                return false;
            }

            //if (IsRtn && !string.IsNullOrEmpty(_YearMth) && string.Compare(UcDateVM.wYearMth, _YearMth) < 0) {//這裡是用來判斷新增積分扣減時 輸入期不能小於執行期
            //	ShowMessage(DialogType.Caution, Lang.global_msgYearMthNoLargerPeriodCodeIn_Process);
            //	return false;
            //}
            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            PreSet();

            //積分調整的記錄是不可以刪除的,只可以修改備註
            if (BFTranDtlResult.wIsTransfer == 'Y') {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoIsTransferRecord + ", " + Lang.global_msgInfoNotAllowToDel);
                return false;
            } else if (BFTranDtlResult.wTotSetAmt != 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoSettleExisted + ", " + Lang.global_msgInfoNotAllowToDel);
                return false;
            }
            return base.Before_DelCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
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

        private void LoadData() {
            var param = ((EditBFDrinkMessage)ParamIn);
            IsNew = (param.bActionType == ActionType.INSERT);
            IsEdit = (param.bActionType == ActionType.EDIT);
            DataType = param.pDataType;

            if (IsNew) {
                LoadNewData(); // Add new point and new return point
            } else if (IsEdit) {
                BFTranDtlResult = param.pData;
                LoadEditData();
            }

            if (IsNew || DataType == "OPR") {
                Set_CommandEnable(CommandLst.DelCommand, false);
            }

        }

        private void LoadNewData() {
            BFDrinkActionType = "NEW_BFPOINT";

            UcCompanyVM.wLocation = LoginInfo.wLocation;
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
            UcCompanyVM.wIsEnabled = true;

            UcAgentCodeVM.wIsEnabled = true;
            UcAgentCodeVM.wAgentCode = "";
            UcAgentCodeVM.AgentData = null;
            UcAgentCodeVM.wAgentCName = "";

            //UcAmountVM.wAmount = 0;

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
                wExpirePeriod = (DataType == "P") ? LoginInfo.wYearMth : "",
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

            if (DataType == "P") {
                UcAmountVM.wAmount = BFTranDtlResult.wInAmt ?? 0;
                UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;
                UcDateVM.wIsEnabled = false;
                //積分調整情況,金額不可以修改,只有備註可以修改
                if (BFTranDtlResult.wIsTransfer == 'Y') {
                    UcAmountVM.IsReadOnlywAmount = true;
                    IsEnableExpireYearMth = false;
                }
            } else if (DataType == "R") {
                UcAmountVM.wAmount = BFTranDtlResult.wOutAmt ?? 0;
                UcAmountVM.wAmountHKD = BFTranDtlResult.wOutAmt ?? 0;
                UcAmountVM.IsReadOnlywAmount = true;
                UcDateVM.wIsEnabled = false;
            } else if (DataType == "OPR") {
                UcAmountVM.wAmount = BFTranDtlResult.wOutstandAmt ?? 0;
                UcAmountVM.wAmountHKD = BFTranDtlResult.wOutstandAmt ?? 0;
                UcDateVM.wYearMth = GetNextYearMth(BFTranDtlResult.wYearMth);
            }
        }

        private async void GetBFTranOutStanding() {
            if (UcAgentCodeVM.AgentData != null) {
                GetOutstandingBFPointListByAgent_SettlementRt _rt = new GetOutstandingBFPointListByAgent_SettlementRt();
                _rt.pAgentCodeIn = UcAgentCodeVM.AgentData.wAgentCodeIn;
                if (DataType == "P") {
                    _rt.pYearMth = GetNextYearMth(UcDateVM.wYearMth);
                } else {
                    _rt.pYearMth = UcDateVM.wYearMth;
                }

                GetOutstandingBFPointListByAgent_SettlementRp _rp = await _repository.GetOutstandingBFPointListByAgent_Settlement(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetOutstandingBFPointListByAgent = new ObservableCollection<GetOutstandingBFPointListByAgent_SettlementResult>(_rp.wLst);
                    } else {
                        if (GetOutstandingBFPointListByAgent != null) {
                            GetOutstandingBFPointListByAgent.Clear();
                        }
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            }
        }

        private async void SaveData() {
            char _pActionType = ' ';
            if (IsEdit && DataType == "OPR") {
                _pActionType = 'R';
            } else if (IsNew) {
                _pActionType = 'I';
            } else if (IsEdit) {
                _pActionType = 'U';
            }

            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
            //Set Currcode for calculate fxrate.
            UcAmountVM.wCurrCode = UcCompanyVM.wCurrCode;
            BFTranDtlResult.wCurrCode = UcCompanyVM.wCurrCode;
            if (DataType == "P") {
                BFTranDtlResult.wInAmtHKD = UcAmountVM.wAmountHKD;
            } else {
                BFTranDtlResult.wOutAmtHKD = UcAmountVM.wAmountHKD;
            }
            BFTranDtlResult.wFxRate = UcAmountVM.wFxRate;
            BFTranDtlResult.wTotSetAmtHKD = BFTranDtlResult.wTotSetAmt * UcAmountVM.wFxRate;
            BFTranDtlResult.wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth);
            BFTranDtlResult.wYear = UcDateVM.wYear;
            BFTranDtlResult.wMonth = UcDateVM.wMonth;
            string _rtn = await _repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, _pActionType);
            if (_rtn == "OK") {

                /* OP#42165 [新會籍] 行程積分 - 扣減行程積分生成負消費 */
                if (BFTranDtlResult.wActionType == "ADJ" && BFTranDtlResult.wPointType == "TRIP_POINT") {
                    SetAdditionalFeeExpTranRt _rt = new SetAdditionalFeeExpTranRt();
                    _rt.pCompNo = LoginInfo.wCompNo;
                    _rt.pAgentCodeIn = UcAgentCodeVM.AgentData.wAgentCodeIn;
                    _rt.pCustName = UcAgentCodeVM.AgentData.wCName;
                    _rt.pExpenseDateTime = DateTime.Now;
                    _rt.pInvoiceDatetime = DateTime.Now;
                    _rt.pCurrency = UcCompanyVM.wCurrCode;
                    _rt.pExpDesc = "行程積分扣減消費";
                    _rt.pAmount = -UcAmountVM.wAmountHKD; //負消費
                    _rt.pExtUpdBy = base.UpdateUserRid.ToString() ?? string.Empty;
                    _rt.pRemark = "行程積分扣減消費";
                    _rt.pAuthorizerName = UcAgentCodeVM.AgentData.wCName;
                    _rt.pYearMth = UcDateVM.wYear + UcDateVM.wMonth; //2021-03-04,OP#43072 行程積分生成負消費按選擇週期
                    SetAdditionalFeeExpTranRp _rp = await _repository.SetAdditionalFeeExpTran(_rt);
                }
                /* OP#42165 [新會籍] 行程積分 - 扣減行程積分生成負消費 end */

                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private async void DeleteData() {
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
            string _rtn = await _repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, 'D');
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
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
                BFTranDtlResult.wItemGrp = BFTran.DRINK.ToString();
                BFTranDtlResult.wSettleTranNo = "";
                BFTranDtlResult.wTotSetAmt = 0;
                BFTranDtlResult.wTotSetAmtHKD = 0;
                BFTranDtlResult.wLastSettleDate = null;
                BFTranDtlResult.wStatus = 'O';
                BFTranDtlResult.wBFRID = (BFTranDtlResult.wBFRID == -1) ? null : BFTranDtlResult.wBFRID;
            }

            if (DataType == "P") {
                BFTranDtlResult.wInAmt = UcAmountVM.wAmount;
                BFTranDtlResult.wOutAmt = 0;
                BFTranDtlResult.wOutAmtHKD = 0;
            } else {
                BFTranDtlResult.wInAmt = 0;
                BFTranDtlResult.wInAmtHKD = 0;
                BFTranDtlResult.wOutAmt = UcAmountVM.wAmount;
            }

            BFTranDtlResult.wActionType = (DataType == "P") ? "" : "ADJ";
            BFTranDtlResult.wExpirePeriod = (DataType == "P") ? BFTranDtlResult.wExpirePeriod : "";
        }

        private string GetNextYearMth(string pCurYearMth) {
            DateTime _datetime = Convert.ToDateTime(pCurYearMth.Substring(0, 4) + "/" + pCurYearMth.Substring(4, 2) + "/01");
            _datetime = _datetime.AddMonths(1);

            return _datetime.ToString(ConstantString.STR_DATE_YEARMTH);
        }
        #endregion

    }
}
