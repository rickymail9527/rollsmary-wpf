using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class RemittanceTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemittanceTranDtlViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository = new OthersRepository();
        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.REMITTANCETRANDTL;
            ModuleTitle = Lang.typeREMITTANCETRANDTL_Core; ;
            SetDtlTitleName(Lang.typeREMITTANCETRANDTL_Core);

            base.Set_ViewModel();
        }

        public override void Preload() {
            CurrOptLst = Share.Global.OptionLst.CurrCodeLst.Options.ToList();
            CurrOptLst.Insert(0, new Option { Key = "", Title = Lang.statusPlsSelect });

            SelectedTranType = "CS";
            LoadData();
            base.Preload();
        }

        #region getter and setter
        private GetRemittanceTran_ByRowIDResult _RemittanceTranResult;
        public GetRemittanceTran_ByRowIDResult RemittanceTranResult {
            get { return _RemittanceTranResult; }
            set { Set(() => RemittanceTranResult, ref _RemittanceTranResult, value); }
        }

        private string _AmtUnit = Lang.global_txtTenk;
        public string AmtUnit {
            get { return _AmtUnit; }
            set { Set(() => AmtUnit, ref _AmtUnit, value); }
        }


        private string _AmtUnit_Fee = "";
        public string AmtUnit_Fee {
            get { return _AmtUnit_Fee; }
            set { Set(() => AmtUnit_Fee, ref _AmtUnit_Fee, value); }
        }

        private string _AmtNoFeeUnit = "";
        public string AmtNoFeeUnit {
            get { return _AmtNoFeeUnit; }
            set { Set(() => AmtNoFeeUnit, ref _AmtNoFeeUnit, value); }
        }

        private decimal _TrasferredAmtNoFee;
        public decimal TrasferredAmtNoFee {
            get { return _TrasferredAmtNoFee; }
            set { Set(() => TrasferredAmtNoFee, ref _TrasferredAmtNoFee, value); }
        }

        private string _DeductedTransferredAmt = "";
        public string DeductedTransferredAmt {
            get { return _DeductedTransferredAmt; }
            set { Set(() => DeductedTransferredAmt, ref _DeductedTransferredAmt, value); }
        }

        private string _FromCurrCode = "*";
        public string FromCurrCode {
            get { return _FromCurrCode; }
            set {
                Set(() => FromCurrCode, ref _FromCurrCode, value);

                genAmtUnit_Fee();

                if (RemittanceTranResult != null) {
                    if (CurrencyRateDataList != null && CurrencyRateDataList.Where(q => q.wCurrCode == FromCurrCode && q.wToCurrCode == ToCurrCode).Any()) {
                        CurrencyModel _currCurrencyRate = CurrencyRateDataList.Where(q => q.wCurrCode == FromCurrCode && q.wToCurrCode == ToCurrCode).FirstOrDefault();
                        RemittanceTranResult.wFromFxRate = _currCurrencyRate.wFxRate ?? 0;
                        RemittanceTranResult.wFromFxRateDiv = _currCurrencyRate.wFxRateDivide ?? 0;
                    } else if (FromCurrCode == ToCurrCode) {
                        RemittanceTranResult.wFromFxRate = 1;
                        RemittanceTranResult.wFromFxRateDiv = 1;
                    } else {
                        RemittanceTranResult.wFromFxRate = 0;
                        RemittanceTranResult.wFromFxRateDiv = 0;
                    }
                    SetHandlingRateByCurrency();
                    CalAmount();
                }

                UcAmountVM.wCurrCode = FromCurrCode;
                SetHandlingRateByCurrency();
            }
        }

        private string _ToCurrCode = "*";
        public string ToCurrCode {
            get { return _ToCurrCode; }
            set {
                Set(() => ToCurrCode, ref _ToCurrCode, value);

                genAmtUnit_Fee();

                if (RemittanceTranResult != null) {
                    if (CurrencyRateDataList != null && CurrencyRateDataList.Where(q => q.wCurrCode == FromCurrCode && q.wToCurrCode == ToCurrCode).Any()) {
                        CurrencyModel _currCurrencyRate = CurrencyRateDataList.Where(q => q.wCurrCode == FromCurrCode && q.wToCurrCode == ToCurrCode).FirstOrDefault();
                        RemittanceTranResult.wFromFxRate = _currCurrencyRate.wFxRate ?? 0;
                        RemittanceTranResult.wFromFxRateDiv = _currCurrencyRate.wFxRateDivide ?? 0;
                    } else if (FromCurrCode == ToCurrCode) {
                        RemittanceTranResult.wFromFxRate = 1;
                        RemittanceTranResult.wFromFxRateDiv = 1;
                    } else {
                        RemittanceTranResult.wFromFxRate = 0;
                        RemittanceTranResult.wFromFxRateDiv = 0;
                    }
                    SetHandlingRateByCurrency();
                    CalAmount();
                }
                SetHandlingRateByCurrency();
            }
        }

        private List<Option> __currOptLst;

        public List<Option> CurrOptLst {
            get { return __currOptLst; }
            set {
                Set(() => CurrOptLst, ref __currOptLst, value);
            }
        }

        private string _wStore;
        public string wStore {
            get { return _wStore; }
            set {
                Set(() => wStore, ref _wStore, value);
            }
        }

        private string _wLocation;
        public string wLocation {
            get { return _wLocation; }
            set {
                Set(() => wLocation, ref _wLocation, value);
            }
        }

        private string _wSysRemark = string.Empty;
        public string wSysRemark {
            get { return _wSysRemark; }
            set { Set(() => wSysRemark, ref _wSysRemark, value); }
        }

        private string _wRemark = string.Empty;
        public string wRemark {
            get { return _wRemark; }
            set { Set(() => wRemark, ref _wRemark, value); }
        }

        private string _SelectedTranType;
        public string SelectedTranType {
            get { return _SelectedTranType; }
            set {
                Set(() => SelectedTranType, ref _SelectedTranType, value);
                genDeductedTransferredAmt();
                genAmtUnit_Fee();
                CalAmount();
                CalHandlingAmt();
            }
        }

        private decimal? __HandlingAmt;
        public decimal? HandlingAmt {
            get { return __HandlingAmt; }
            set {
                Set(() => HandlingAmt, ref __HandlingAmt, value);
                //RemittanceTranResult.wHandlingAmt = (HandlingAmt <= 0) ? 0 : HandlingAmt;
            }
        }

        private char _ActionType = 'I';

        private bool _editable = true;
        public bool Editable {
            get { return _editable; }
            set { Set(() => Editable, ref _editable, value); }
        }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = true;
                    __UcCompanyVM.IsShowAllLocation = false;
                    __UcCompanyVM.IsShowAllCompany = false;
                    __UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    __UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
                    __UcCompanyVM.wLocation = LoginInfo.wLocation;
                    __UcCompanyVM.PropertyChanged += __UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
            }
        }

        private UcAmountViewModel _UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel() {
                        VisCurrCode = System.Windows.Visibility.Visible,
                        wTxtAmount = Lang.global_txtAmount,
                        IsTenk = true,
                        IsEnabledwCurrCode = false,
                        IsReadOnlywFxRate = true,
                        wTxtFxRate = Lang.wCurrRate,
                        IsShowAllCurr = true
                    };
                    _UcAmountVM.PropertyChanged += __UcAmountVM_PropertyChanged;

                }
                return _UcAmountVM;
            }
            set { Set(() => UcAmountVM, ref _UcAmountVM, value); }
        }

        private UcDeptCommunicationViewModel _UcDeptCommunicationVM;
        public UcDeptCommunicationViewModel UcDeptCommunicationVM {
            get {
                if (_UcDeptCommunicationVM == null) {
                    _UcDeptCommunicationVM = new UcDeptCommunicationViewModel();
                    _UcDeptCommunicationVM.pFunctionCd = ViewModelCode.REMITTANCETRANDTL;
                    _UcDeptCommunicationVM.pMessage = "";

                    _UcDeptCommunicationVM.PropertyChanged += __UcDeptCommunicationVM_PropertyChanged;

                }
                return _UcDeptCommunicationVM;
            }
            set { Set(() => UcDeptCommunicationVM, ref _UcDeptCommunicationVM, value); }
        }

        private void __UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                //case "wCompNo":
                //case "SelectedLocation":
                //    UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
                //    UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
                //    break;

                default:
                    break;
            }
        }

        private void __UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                case "wAmount":
                    UcAmountVM.wFxRate = 0; // trigger the AmtHKD re-calculation

                    if (__AllowUCAmountHandling)
                        CalHandlingAmt();
                    break;

            }
        }

        private void __UcDeptCommunicationVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                default:
                    break;
            }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private DateTime? _wInputDate = DateTime.UtcNow.AddHours(8);
        public DateTime? wInputDate {
            get { return _wInputDate; }
            set {
                Set(() => wInputDate, ref _wInputDate, value);
            }
        }

        private ObservableCollection<CurrencyModel> __currencyRateDataList;
        public ObservableCollection<CurrencyModel> CurrencyRateDataList {
            get {
                return __currencyRateDataList;
            }
            set {
                Set(() => CurrencyRateDataList, ref __currencyRateDataList, value);
            }
        }

        private bool __HandlingFeeEnable = false;
        public bool HandlingFeeEnable {
            get {
                return __HandlingFeeEnable;
            }
            set {
                Set(() => HandlingFeeEnable, ref __HandlingFeeEnable, value);
            }
        }

        private bool __CompNoEnable = false;
        public bool CompNoEnable {
            get {
                return __CompNoEnable;
            }
            set {
                Set(() => CompNoEnable, ref __CompNoEnable, value);
            }
        }

        private bool __AllowUCAmountHandling = false;
        #endregion

        #region command function
        public override bool Before_SaveCommand() {
            if (!Validation()) return false;
            return base.Before_SaveCommand();
        }

        private bool Validation() {

            if (RemittanceTranResult == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
                        {string.Format(Lang.global_msgInfoFieldInputMissing,UcAgentCdVM.wAgentCodeText), UcAgentCdVM.wAgentCodeIn==null},
                        {string.Format(Lang.global_msgErrFieldCannotBeZero,UcAmountVM.wTxtAmount),UcAmountVM.wAmount==0  },
                        {string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wFromFxRate + " " + Lang.wFromFxRateDiv),RemittanceTranResult.wFromFxRate == 0 && RemittanceTranResult.wFromFxRateDiv == 0  },
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wTranType) ,string.IsNullOrEmpty(SelectedTranType)},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wStore) ,string.IsNullOrEmpty(wStore)},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wLocation) ,string.IsNullOrEmpty(UcCompanyVM.wLocation)},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wComp) , UcCompanyVM.wCompNo == 0},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wFromCurrCode) ,string.IsNullOrEmpty(FromCurrCode)},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wToCurrCode) ,string.IsNullOrEmpty(ToCurrCode)},
                    });
        }

        public override void Run_SaveCommand() {
            switch (ParamIn.bActionType) {
                case ActionType.INSERT:
                    _ActionType = 'I';
                    RemittanceTranResult.RowID = 0;
                    break;
                case ActionType.EDIT:
                    _ActionType = 'U';
                    RemittanceTranResult.RowID = ((EditRemittanceTranMessage)ParamIn).RowId;
                    break;
            }
            if (Editable == true) {
                SaveData();
            } else if (!String.IsNullOrWhiteSpace(UcDeptCommunicationVM.pMessage)) {
                SaveRemark(((EditRemittanceTranMessage)ParamIn).RowId);
            } else {
                base.Run_CloseCommand();
            }

            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
            //    return false;
            //}

            if (Editable == false)
                return false;

            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            _ActionType = 'D';
            RemittanceTranResult.RowID = ((EditRemittanceTranMessage)ParamIn).RowId;
            SaveData();
            base.Run_DelCommand();
        }
        #endregion

        #region command
        private ICommand _txtBox_LostFocusCommmand;
        public ICommand txtBox_LostFocusCommmand {
            get { return _txtBox_LostFocusCommmand ?? (_txtBox_LostFocusCommmand = new RelayCommand(CalAmount)); }
        }

        private ICommand _txtBoxFxRate_LostFocusCommmand;
        public ICommand txtBoxFxRate_LostFocusCommmand {
            get { return _txtBoxFxRate_LostFocusCommmand ?? (_txtBoxFxRate_LostFocusCommmand = new RelayCommand(FxRateCalAmount)); }
        }

        private ICommand _txtBoxFxDivRate_LostFocusCommmand;
        public ICommand txtBoxFxDivRate_LostFocusCommmand {
            get { return _txtBoxFxDivRate_LostFocusCommmand ?? (_txtBoxFxDivRate_LostFocusCommmand = new RelayCommand(FxRateDivCalAmount)); }
        }

        private ICommand _txtBoxHandlingRate_LostFocusCommmand;
        public ICommand txtBoxHandlingRate_LostFocusCommmand {
            get { return _txtBoxHandlingRate_LostFocusCommmand ?? (_txtBoxHandlingRate_LostFocusCommmand = new RelayCommand(CalHandlingAmt)); }
        }

        private ICommand _tbTrasferredAmt_LostFocusCommmand;
        public ICommand tbTrasferredAmt_LostFocusCommmand {
            get { return _tbTrasferredAmt_LostFocusCommmand ?? (_tbTrasferredAmt_LostFocusCommmand = new RelayCommand(TrasferredAmtChangedHandler)); }
        }

        private ICommand _tbTrasferredAmtNoFee_LostFocusCommmand;
        public ICommand tbTrasferredAmtNoFee_LostFocusCommmand {
            get { return _tbTrasferredAmtNoFee_LostFocusCommmand ?? (_tbTrasferredAmtNoFee_LostFocusCommmand = new RelayCommand(TrasferredAmtNoFeeChangedHandler)); }
        }
        #endregion

        #region function
        private async void LoadData() {
            ParamOut = new ModelBase() {
                bFunctionCd = ParamIn.bFunctionCd,
                bData = new { HideCol = ParamIn.bFunctionCd == "REMITTANCETRAN_EXLST" ? false : true }
            };
            //GetCurrencyRateRp _u = await _repository.GetCurrencyRate("", "", DateTime.UtcNow.AddHours(8).Date, "", "", "", int.MaxValue, 1);
            //if (_u.msg == "OK") {
            //    if (_u.wRecordCount > 0) {
            //        CurrencyRateDataList = new ObservableCollection<GetCurrencyRateResult>(_u.wLst);
            //    }
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            //}
            Editable = ((EditRemittanceTranMessage)ParamIn).Editable;
            UcDeptCommunicationVM.pRefRid = (ParamIn == null) ? -1 : ((EditRemittanceTranMessage)ParamIn).RowId;

            CurrencyRateDataList = new ObservableCollection<CurrencyModel>(SysInfo.CurrencyList);

            GetRemittanceTran_ByRowIDRp _c = await _repository.GetRemittanceTran_ByRowId((ParamIn == null) ? -1 : ((EditRemittanceTranMessage)ParamIn).RowId);
            RemittanceTranResult = _c.wLst;
            if (RemittanceTranResult != null) {
                var _tmpRate = RemittanceTranResult.wHandlingRate;

                UcCompanyVM.wIsEnabled = false;
                UcCompanyVM.wLocation = RemittanceTranResult.wLocation;
                UcCompanyVM.wCompNo = RemittanceTranResult.wCompNo;
                UcCompanyVM.wCageCodeIn = RemittanceTranResult.wCageCodeIn;

                UcAgentCdVM.wAgentCodeIn = RemittanceTranResult.wAgentCodeIn;
                UcAgentCdVM.wAgentCode = RemittanceTranResult.wAgentCode;

                decimal _wFromFxRate = RemittanceTranResult.wFromFxRate;
                decimal _wFromFxRateDiv = RemittanceTranResult.wFromFxRateDiv;
                FromCurrCode = RemittanceTranResult.wFromCurrCode;
                ToCurrCode = RemittanceTranResult.wToCurrCode;
                UcAmountVM.wAmount = RemittanceTranResult.wAmount;
                RemittanceTranResult.wFromFxRate = _wFromFxRate;
                RemittanceTranResult.wFromFxRateDiv = _wFromFxRateDiv;
                HandlingAmt = RemittanceTranResult.wHandlingAmt;
                SelectedTranType = RemittanceTranResult.wTranType;
                wInputDate = RemittanceTranResult.wInputDate;

                wStore = RemittanceTranResult.wStore;

                RemittanceTranResult.wHandlingRate = _tmpRate;

                wRemark = RemittanceTranResult.wRemark;
                wSysRemark = RemittanceTranResult.wSysRemark;

                if (RemittanceTranResult.wExchangeStatus == 'Y')
                    Editable = false;

                Set_CommandEnable(CommandLst.DelCommand, Editable);
            } else {
                CompNoEnable = true;
                RemittanceTranResult = new GetRemittanceTran_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8).Date,
                    wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wHandlingRate = 0,
                    wHandlingAmt = 0,
                    wIsVoid = 'N',
                    wExchangeStatus = 'N'
                };
                FromCurrCode = "";
                ToCurrCode = "";
                Set_CommandEnable(CommandLst.DelCommand, false);//新增的时候删除按钮不可用
            }

            __AllowUCAmountHandling = true;
        }

        private async void SaveData() {
            RemittanceTranResult.wCompNo = UcCompanyVM.wCompNo;
            RemittanceTranResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
            RemittanceTranResult.wUpdBy = base.UpdateUserRid ?? 0;
            RemittanceTranResult.wAuthBy = base.UpdateAuthRid ?? 0;
            RemittanceTranResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            RemittanceTranResult.wAgentCode = UcAgentCdVM.wAgentCode;
            RemittanceTranResult.wAmount = UcAmountVM.wAmount;
            RemittanceTranResult.wFromCurrCode = FromCurrCode;
            RemittanceTranResult.wToCurrCode = ToCurrCode;
            RemittanceTranResult.wTranType = SelectedTranType;
            RemittanceTranResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            RemittanceTranResult.wInputDate = wInputDate ?? DateTime.UtcNow.AddHours(8).Date;
            RemittanceTranResult.wStore = wStore;
            RemittanceTranResult.wLocation = UcCompanyVM.wLocation;
            RemittanceTranResult.wSysRemark = wSysRemark;
            RemittanceTranResult.wRemark = wRemark;
            RemittanceTranResult.wHandlingAmt = (HandlingAmt <= 0) ? 0 : HandlingAmt;

            SetBaseRp _rtn = await _repository.SetRemittanceTran(new List<GetRemittanceTran_ByRowIDResult>() { RemittanceTranResult }, _ActionType);
            if (_rtn.msg == "OK") {
                if (!String.IsNullOrWhiteSpace(UcDeptCommunicationVM.pMessage)) {
                    SaveRemark(_rtn.ReturnRowID);
                }
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void SaveRemark(long RowID) {
            if (UcDeptCommunicationVM.pRefRid == -1) {
                UcDeptCommunicationVM.pRefRid = RowID;
                GetRemittanceTran_ByRowIDRp _tran = await _repository.GetRemittanceTran_ByRowId(RowID);

                if (_tran.msg == "OK" && _tran.wLst != null) {
                    UcDeptCommunicationVM.pRefNo = _tran.wLst.wRefNo;
                }
            } else {
                UcDeptCommunicationVM.pRefNo = RemittanceTranResult.wRefNo;
            }

            UcDeptCommunicationVM.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            UcDeptCommunicationVM.pUpdatedUsrRid = base.UpdateUserRid ?? 0;

            var _rtn = await UcDeptCommunicationVM.SaveMessage();

            if (Editable == false) {
                if (_rtn == true) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail);
                }
            }
        }




        private void genDeductedTransferredAmt() {
            if (SelectedTranType == "CS") {
                DeductedTransferredAmt = string.Format(Lang.txtDeductedTransferredAmt, Lang.ChipTranTranTypeCS);
            } else {
                DeductedTransferredAmt = string.Format(Lang.txtDeductedTransferredAmt, Lang.ChipTranTranTypeCR);
            }
        }

        private void genAmtUnit_Fee() {
            string _currNameFrom = (SysInfo.CurrencyList.Where(q => q.wCurrCode == FromCurrCode).FirstOrDefault() == null ? string.Empty : SysInfo.CurrencyList.Where(q => q.wCurrCode == FromCurrCode).FirstOrDefault().wCName);
            string _currNameTo = (SysInfo.CurrencyList.Where(q => q.wCurrCode == ToCurrCode).FirstOrDefault() == null ? string.Empty : SysInfo.CurrencyList.Where(q => q.wCurrCode == ToCurrCode).FirstOrDefault().wCName);

            AmtNoFeeUnit = Lang.global_txtTenk + " " + _currNameTo;
            AmtUnit_Fee = (SelectedTranType == "CS" ? _currNameTo : _currNameFrom);
            AmtUnit = Lang.global_txtTenk + " " + (SelectedTranType == "CS" ? _currNameTo : _currNameFrom);

            genRemark();
        }

        private void CalAmount() {
            if (RemittanceTranResult != null && (RemittanceTranResult.wFromFxRate != 0 || RemittanceTranResult.wFromFxRateDiv != 0) && UcAmountVM.wAmount != 0) {
                if (RemittanceTranResult.wFromFxRate != 0)
                    TrasferredAmtNoFee = (UcAmountVM.wAmount * RemittanceTranResult.wFromFxRate);
                else if (RemittanceTranResult.wFromFxRateDiv != 0)
                    TrasferredAmtNoFee = (UcAmountVM.wAmount / (RemittanceTranResult.wFromFxRateDiv == 0 ? 1 : RemittanceTranResult.wFromFxRateDiv));
                //if (RemittanceTranResult.wHandlingRate != 0) {
                //    HandlingAmt = (decimal)(RemittanceTranResult.wHandlingRate / (decimal)100.0 * TrasferredAmtNoFee);
                //}
                modifyTrasferredAmt();
            }

            genRemark();
        }

        private void CalHandlingAmt() {
            if (RemittanceTranResult != null) {
                if (UcAmountVM.wAmount != 0) {
                    if (RemittanceTranResult.wFromFxRate != 0)
                        TrasferredAmtNoFee = (UcAmountVM.wAmount * RemittanceTranResult.wFromFxRate);
                    else if (RemittanceTranResult.wFromFxRateDiv != 0)
                        TrasferredAmtNoFee = (UcAmountVM.wAmount / (RemittanceTranResult.wFromFxRateDiv == 0 ? 1 : RemittanceTranResult.wFromFxRateDiv));
                    if (RemittanceTranResult.wHandlingRate != 0) {
                        modifyHandlingAmt();
                    }
                }
                modifyTrasferredAmt();
            }

            genRemark();
        }

        private void FxRateCalAmount() {
            //if (RemittanceTranResult.wFromFxRate == 0 && RemittanceTranResult.wFromFxRateDiv == 0)
            //    RemittanceTranResult.wFromFxRate = 1;
            CalAmount();
        }

        private void FxRateDivCalAmount() {
            //if (RemittanceTranResult.wFromFxRate == 0 && RemittanceTranResult.wFromFxRateDiv == 0)
            //    RemittanceTranResult.wFromFxRateDiv = 1;
            CalAmount();
        }

        private void SetHandlingRateByCurrency() {
            if (RemittanceTranResult != null) {
                if (ToCurrCode == FromCurrCode) {
                    RemittanceTranResult.wHandlingRate = (decimal)0.2;

                    if (ToCurrCode == "CNY" && FromCurrCode == "CNY") {
                        RemittanceTranResult.wHandlingRate = (decimal)0.3;
                    }

                    modifyHandlingAmt();
                    HandlingFeeEnable = true;
                } else {
                    RemittanceTranResult.wHandlingRate = Decimal.Zero;
                    HandlingAmt = Decimal.Zero;
                    HandlingFeeEnable = true; // Temp Change to true
                }
            }
        }

        private void TrasferredAmtChangedHandler() {
            __AllowUCAmountHandling = false;

            // prevent infinite looping by checking if the "wTrasferredAmt" is changed by trigger or manual
            bool _isTriggerManual = (SelectedTranType == "CS") ? (TrasferredAmtNoFee - HandlingAmt) != RemittanceTranResult.wTrasferredAmt : (UcAmountVM.wAmount + HandlingAmt) != RemittanceTranResult.wTrasferredAmt;

            if (RemittanceTranResult != null && _isTriggerManual) {
                if (RemittanceTranResult.wFromFxRate != 0) {
                    UcAmountVM.wAmount = Math.Ceiling((RemittanceTranResult.wTrasferredAmt / RemittanceTranResult.wFromFxRate) + (HandlingAmt ?? 0));
                } else if (RemittanceTranResult.wFromFxRateDiv != 0) {
                    UcAmountVM.wAmount = Math.Ceiling((RemittanceTranResult.wTrasferredAmt * RemittanceTranResult.wFromFxRateDiv) + (HandlingAmt ?? 0));
                }

                if (UcAmountVM.wAmount != 0) {
                    if (RemittanceTranResult.wFromFxRate != 0)
                        TrasferredAmtNoFee = (UcAmountVM.wAmount * RemittanceTranResult.wFromFxRate);
                    else if (RemittanceTranResult.wFromFxRateDiv != 0)
                        TrasferredAmtNoFee = (UcAmountVM.wAmount / (RemittanceTranResult.wFromFxRateDiv == 0 ? 1 : RemittanceTranResult.wFromFxRateDiv));
                }
            }
            __AllowUCAmountHandling = true;
        }
        private void TrasferredAmtNoFeeChangedHandler() {
            __AllowUCAmountHandling = false;
            if (RemittanceTranResult != null) {
                if (RemittanceTranResult.wFromFxRate != 0) {
                    UcAmountVM.wAmount = Math.Ceiling(TrasferredAmtNoFee / RemittanceTranResult.wFromFxRate);
                } else if (RemittanceTranResult.wFromFxRateDiv != 0) {
                    UcAmountVM.wAmount = Math.Ceiling(TrasferredAmtNoFee * RemittanceTranResult.wFromFxRateDiv);
                }

                modifyTrasferredAmt();
                CalHandlingAmt();
            }

            genRemark();
            __AllowUCAmountHandling = true;
        }

        private void modifyHandlingAmt() {
            if (SelectedTranType == "CS") {
                HandlingAmt = (decimal)(RemittanceTranResult.wHandlingRate / (decimal)100.0 * TrasferredAmtNoFee);
            } else {
                HandlingAmt = (RemittanceTranResult.wHandlingRate / (decimal)100.0) * UcAmountVM.wAmount;
            }
        }

        private void modifyTrasferredAmt() {
            if (SelectedTranType == "CS") {
                RemittanceTranResult.wTrasferredAmt = TrasferredAmtNoFee - (HandlingAmt ?? 0);
            } else {
                RemittanceTranResult.wTrasferredAmt = UcAmountVM.wAmount + (HandlingAmt ?? 0);
            }

            //由於要控制小數點后兩位數，直接前臺顯示的話會有問題，所以這裡直接做處理
            //if (RemittanceTranResult.wTrasferredAmt % 100 == 50) {
            //    RemittanceTranResult.wTrasferredAmt = RemittanceTranResult.wTrasferredAmt - RemittanceTranResult.wTrasferredAmt % 100;
            //}
        }

        private void genRemark() {
            if (RemittanceTranResult == null) return;

            string _currNameFrom = (SysInfo.CurrencyList.Where(q => q.wCurrCode == FromCurrCode).FirstOrDefault() == null ? string.Empty : SysInfo.CurrencyList.Where(q => q.wCurrCode == FromCurrCode).FirstOrDefault().wCName);
            string _currNameTo = (SysInfo.CurrencyList.Where(q => q.wCurrCode == ToCurrCode).FirstOrDefault() == null ? string.Empty : SysInfo.CurrencyList.Where(q => q.wCurrCode == ToCurrCode).FirstOrDefault().wCName);

            StringBuilder _remark = new StringBuilder();

            if (SelectedTranType == "CS") {
                _remark.Append(string.Concat(   //"100萬美金"
                                                string.Format("{0:#,##0.####}", (UcAmountVM.wAmount / (decimal)10000.0)),
                                                Lang.global_txtTenk,
                                                _currNameFrom
                               ));
                _remark.Append(string.Concat(   //",匯率7.8"
                                                ", ",
                                                Lang.txtRate,
                                                string.Format("{0:#,##0.####}", RemittanceTranResult.wFromFxRate == 0 ? RemittanceTranResult.wFromFxRateDiv : RemittanceTranResult.wFromFxRate)
                               ));

                if (HandlingAmt > 0) {
                    _remark.Append(string.Concat(   //",扣除手續費3.9萬港幣"
                                                    ", ",
                                                    Lang.txtDeductedFee,
                                                    string.Format("{0:#,##0.##}", HandlingAmt),
                                                    _currNameTo
                                   ));
                }
            } else {
                _remark.Append(string.Concat(   //"100萬美金"
                                                string.Format("{0:#,##0.####}", (TrasferredAmtNoFee / (decimal)10000.0)),
                                                Lang.global_txtTenk,
                                                _currNameTo
                               ));
                _remark.Append(string.Concat(   //",匯率7.8"
                                                ", ",
                                                Lang.txtRate,
                                                string.Format("{0:#,##0.####}", RemittanceTranResult.wFromFxRate == 0 ? RemittanceTranResult.wFromFxRateDiv : RemittanceTranResult.wFromFxRate)
                               ));

                if (HandlingAmt > 0) {
                    _remark.Append(string.Concat(   //",扣除手續費3.9萬港幣"
                                                    ", ",
                                                    Lang.txtDeductedFee,
                                                    string.Format("{0:#,##0.##}", HandlingAmt),
                                                    _currNameFrom
                                   ));
                }
            }

            wRemark = _remark.ToString();
        }
        #endregion
    }
}
