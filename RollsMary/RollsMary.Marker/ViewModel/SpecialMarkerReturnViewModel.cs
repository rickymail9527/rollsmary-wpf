using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
using RollsMary.Marker.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class SpecialMarkerReturnViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcAmountVM1 != null) {
                _UcAmountVM1.PropertyChanged -= _UcAmountVM1_PropertyChanged;
                _UcAmountVM1 = null;
            }
            if (_UcAmountVM2 != null) {
                _UcAmountVM2.PropertyChanged -= _UcAmountVM2_PropertyChanged;
                _UcAmountVM2 = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialMarkerReturnViewModel>(TypeKey);
        }

        private IMarkerRepository __repository;
        private bool __returnIOUPenaltyOnly = false;
        private GetSpecialIOUTran_ByRowIdResult _data = null;
        private List<GetAgentAuthByCodeInResult> _AuthLst = new List<GetAgentAuthByCodeInResult>();
        /// <summary>
        /// 如果保存Marker正常，但保存圖片失敗，並且Marker沒有返回RowID，則下次Save時僅更新Photo
        /// </summary>
        private bool __isOnlyUpdatePhoto = false;
        private decimal __MaxPendingAmount = 0;
        private decimal __MaxPenaltyAmount = 0;

        public double __tmpFixRate = 0.00;
        public double __tmpAmountF = 0.00;
        public double __tmpFixRateHKD = 0.00;
        public double __tmpAmount = 0.00;
        public double __tmpAmountHKD = 0.00;
        private bool __isSendSMS = false;
        public SpecialMarkerReturnViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPECIALMARKERRETURN_F;
            //@@ModuleTitle = Lang.typeChipAction_REPAYMENT;
            base.TitleName = Lang.typeChipAction_REPAYMENT;
            base.Set_ViewModel();
        }


        #region getter and setter

        private UcCustomerViewModel __UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__UcCustomerVM == null) {
                    __UcCustomerVM = new UcCustomerViewModel();
                }
                return __UcCustomerVM;
            }
        }

        //private DateTime? __wInputDate;
        //public DateTime? wInputDate { get { return __wInputDate; } set { Set(() => wInputDate, ref __wInputDate, value); } }

        private bool __IsBorrowerEdit;
        public bool IsBorrowerEdit { get { return __IsBorrowerEdit; } set { Set(() => IsBorrowerEdit, ref __IsBorrowerEdit, value); } }

        private bool __IsRealDateEdit = true;
        public bool IsRealDateEdit { get { return __IsRealDateEdit; } set { Set(() => IsRealDateEdit, ref __IsRealDateEdit, value); } }


        //cbReturnType
        private Visibility __VisReturnType;
        public Visibility VisReturnType { get { return __VisReturnType; } set { Set(() => VisReturnType, ref __VisReturnType, value); } }

        private Visibility __VisTxtTS;
        public Visibility VisTxtTS { get { return __VisTxtTS; } set { Set(() => VisTxtTS, ref __VisTxtTS, value); } }

        private Visibility __VisTxtCW;
        public Visibility VisTxtCW { get { return __VisTxtCW; } set { Set(() => VisTxtCW, ref __VisTxtCW, value); } }
        //spPenaltyRtn
        private Visibility __VisSpPenaltyRtn;
        public Visibility VisSpPenaltyRtn { get { return __VisSpPenaltyRtn; } set { Set(() => VisSpPenaltyRtn, ref __VisSpPenaltyRtn, value); } }
        //spTotSettleAmount
        private Visibility __VisSpTotSettleAmount;
        public Visibility VisSpTotSettleAmount { get { return __VisSpTotSettleAmount; } set { Set(() => VisSpTotSettleAmount, ref __VisSpTotSettleAmount, value); } }

        private Visibility __VisSpFxRateHKD;
        public Visibility VisSpFxRateHKD { get { return __VisSpFxRateHKD; } set { Set(() => VisSpFxRateHKD, ref __VisSpFxRateHKD, value); } }

        private Visibility __VisSpHKDAmount;
        public Visibility VisSpHKDAmount { get { return __VisSpHKDAmount; } set { Set(() => VisSpHKDAmount, ref __VisSpHKDAmount, value); } }

        private bool __IsAmountHKDEdit;
        public bool IsAmountHKDEdit { get { return __IsAmountHKDEdit; } set { Set(() => IsAmountHKDEdit, ref __IsAmountHKDEdit, value); } }

        private double _MaxAmountHKD = ConstantString.FloatMax;
        public double MaxAmountHKD { get { return _MaxAmountHKD; } set { Set(() => MaxAmountHKD, ref _MaxAmountHKD, value); } }

        private double _MinAmountHKD = ConstantString.FloatMin;
        public double MinAmountHKD { get { return _MinAmountHKD; } set { Set(() => MinAmountHKD, ref _MinAmountHKD, value); } }

        private UcAmountViewModel _UcAmountVM1;
        public UcAmountViewModel UcAmountVM1 {
            get {
                //Load when using control
                if (_UcAmountVM1 == null) {
                    _UcAmountVM1 = new UcAmountViewModel();
                    _UcAmountVM1.IsTenk = true;
                    _UcAmountVM1.wTxtCurrCode = Lang.txtReturnCurrency;
                    _UcAmountVM1.wTxtFxRate = Lang.wCurrRate;
                    _UcAmountVM1.wTxtAmount = Lang.wSumAmount;
                    _UcAmountVM1.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM1.PropertyChanged += _UcAmountVM1_PropertyChanged;
                }
                return _UcAmountVM1;
            }
        }



        private UcAmountViewModel _UcAmountVM2;
        public UcAmountViewModel UcAmountVM2 {
            get {
                //Load when using control
                if (_UcAmountVM2 == null) {
                    _UcAmountVM2 = new UcAmountViewModel();
                    _UcAmountVM2.IsTenk = true;
                    _UcAmountVM2.wTxtCurrCode = Lang.txtSettleCurrency;
                    _UcAmountVM2.wTxtFxRate = Lang.txtHKDFxRate;
                    _UcAmountVM2.wTxtAmount = Lang.wSumAmount;
                    _UcAmountVM2.wTxtAmountHKD = Lang.wPendingAmount;
                    _UcAmountVM2.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM2.IsEnabledwCurrCode = false;
                    _UcAmountVM2.PropertyChanged += _UcAmountVM2_PropertyChanged;
                }
                return _UcAmountVM2;
            }
        }

        private GetSpecialIOUTran_ByRowIdResult __SpecialIOUTranData;
        public GetSpecialIOUTran_ByRowIdResult SpecialIOUTranData { get { return __SpecialIOUTranData; } set { Set(() => SpecialIOUTranData, ref __SpecialIOUTranData, value); } }

        private decimal? __TotSettleAmount;
        public decimal? TotSettleAmount { get { return __TotSettleAmount; } set { Set(() => TotSettleAmount, ref __TotSettleAmount, value); } }

        private ObservableCollection<IOUSplitModel> __IOUSplitLst;
        public ObservableCollection<IOUSplitModel> IOUSplitLst {
            get { return __IOUSplitLst; }
            set { Set(() => IOUSplitLst, ref __IOUSplitLst, value); }
        }

        private decimal __wPenaltyRtnAmount;
        public decimal wPenaltyRtnAmount { get { return __wPenaltyRtnAmount; } set { Set(() => wPenaltyRtnAmount, ref __wPenaltyRtnAmount, value); } }

        public string wRefNo {
            get {
                if (IOUSplitLst != null) {
                    return string.Join(",", IOUSplitLst.Select(s => (string)s.wRefNo).ToList());
                } else if (SpecialIOUTranData != null) {
                    return SpecialIOUTranData.wRefNo;
                } else {
                    return "";
                }
            }
            set { }
        }

        private bool _IsSkipSpecialIOU;
        public bool IsSkipSpecialIOU {
            get { return _IsSkipSpecialIOU; }
            set {
                Set(() => IsSkipSpecialIOU, ref _IsSkipSpecialIOU, value);
            }
        }
        #endregion

        #region ICommands

        //AmountHKDCommand
        private ICommand __TotSettleAmount_LostFocusCommand;
        public ICommand TotSettleAmount_LostFocusCommand {
            get {
                if (__TotSettleAmount_LostFocusCommand == null) {
                    __TotSettleAmount_LostFocusCommand = new RelayCommand<string>((value) => TotSettleAmount_LostFocus(value));
                }
                return __TotSettleAmount_LostFocusCommand;
            }
        }

        private ICommand __EditAmountHKDCommand;
        public ICommand EditAmountHKDCommand {
            get {
                if (__EditAmountHKDCommand == null) {
                    __EditAmountHKDCommand = new RelayCommand(EditAmountHKDEnable);
                }
                return __EditAmountHKDCommand;
            }
        }

        #endregion

        #region public functions
        public override void Preload() {
            GenTransferGuid();
            FunctionCd = ViewModelCode.SPECIALMARKERRETURN_F;
            ////TitleName = Lang.typeMARKERRETURNDTL_Core;//還款
            this.TitleName = Lang.typeChipAction_REPAYMENT;
            //@@this.ModuleTitle = Lang.typeChipAction_REPAYMENT;
            if (ParamIn.bData != null) {
                _data = ParamIn.bData.CastWithPropertyNames<GetSpecialIOUTran_ByRowIdResult>();
                LoadData(_data.RowID);
            }


            base.Preload();
        }

        public override bool Before_SaveCommand() {
            SpecialIOUTranData.wCurDateTime = DateTime.UtcNow.AddHours(8);
            SpecialIOUTranData.wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault();
            SpecialIOUTranData.wCounter = LoginInfo.wCounter;
            SpecialIOUTranData.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;

            SpecialIOUTranData.wBorrower = string.IsNullOrEmpty(UcCustomerVM.wCustCName) ? _data.wBorrower : UcCustomerVM.wCustCName;

            if (SpecialIOUTranData.wSettleCurrCode == "HKD") {
                SpecialIOUTranData.wFxRateHKD = 1;
            }

            //SpecialIOUTranData.wAmountHKD = Convert.ToDecimal(numAmountHKD.Value * 10000);
            SpecialIOUTranData.wFxRateHKD = UcAmountVM2.wFxRate;
            SpecialIOUTranData.wAmount = UcAmountVM2.wAmount;

            SpecialIOUTranData.wCurrCode = UcAmountVM1.wCurrCode;
            SpecialIOUTranData.wFxRate = UcAmountVM1.wFxRate;
            SpecialIOUTranData.wAmountForeign = UcAmountVM1.wAmount;
            if (SpecialIOUTranData.wType == "C")
                SpecialIOUTranData.wAmountForeign = UcAmountVM2.wAmount;

            //SpecialIOUTranData.wPenaltyRtnAmount = Convert.ToDecimal(numPenaltyRtnAmount.Value * 10000);
            SpecialIOUTranData.wInputDateTime = DateTime.UtcNow.AddHours(8);

            SpecialIOUTranData.wSMSSelected = "N";
            SpecialIOUTranData.wLastSettleDate = SpecialIOUTranData.wLastSettleDate == null ? DateTime.Today : SpecialIOUTranData.wLastSettleDate;
            SpecialIOUTranData.wUpdBy = base.UpdateUserRid ?? 0;
            SpecialIOUTranData.wAuthBy = base.UpdateAuthRid ?? 0;
            SpecialIOUTranData.wUpdDt = DateTime.UtcNow.AddHours(8);

            if (!Validation()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override bool Before_SavePrintCommand() {
            if (!Validation()) {
                return false;
            }
            return base.Before_SavePrintCommand();
        }
        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_SavePrintCommand() {
            SaveData(true);
            base.Run_SavePrintCommand();
        }



        #endregion

        #region private functions

        private async void LoadData(long pRowID) {
            GetSpecialIOUTran_ByRowIdResult pData = null;
            GetSpecialIOUTran_ByRowIdRt _rt = new GetSpecialIOUTran_ByRowIdRt() { pRowId = pRowID };
            GetSpecialIOUTran_ByRowIdRp _rp = await __repository.GetSpecialIOUTran_ByRowId(_rt);
            if (_rp.msg == "OK") {
                pData = _rp.wLst;

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                return;
            }
            this._data = pData;

            LoadIOUTran_ByGuid(pData.wGuid);

            if ((_data.wCompNo != LoginInfo.wCompNo || (_data.wSettleCurrCode != LoginInfo.wCurrCode && LoginInfo.wIsMultCurrCode != "Y")) && _data.wType == "C") {                // 現金
                //AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoCannotEditOtherCompanyData);
                //btnCancel_Click(null, null);
                Run_CloseCommand();
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return;
            }
            if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU") == "Y")
                __isSendSMS = true;

            string _tranType = "";
            if (_data.wTranType == "IO")
                _tranType = "IR";
            else if (_data.wTranType == "SO")
                _tranType = "SR";
            else if (_data.wTranType == "CIO")
                _tranType = "CIR";
            else if (_data.wTranType == "TSO")
                _tranType = "TSR";
            else if (_data.wTranType == "CWO") {
                _tranType = "CWR";
                //cbReturnType.SelectedValue = "CW";
                _data.wReturnType = "CW";
            }

            if (_data.wType == "Y") {   // 營運
                //DisableSettleCurr();
                if (_data.wTranType.StartsWith("TS") || _data.wTranType.StartsWith("CW")) {
                    VisReturnType = System.Windows.Visibility.Collapsed;
                    if (_data.wTranType.StartsWith("TS")) {
                        _data.wReturnType = "TS";
                        VisTxtCW = System.Windows.Visibility.Collapsed;
                    } else if (_data.wTranType.StartsWith("CW")) {
                        _data.wReturnType = "CW";
                        VisTxtTS = System.Windows.Visibility.Collapsed;
                    }
                } else {
                    VisReturnType = System.Windows.Visibility.Visible;
                    VisTxtTS = System.Windows.Visibility.Collapsed;
                    VisTxtCW = System.Windows.Visibility.Collapsed;
                }
            } else if (_data.wType == "C") {   // 現金
                //this.Name = "PopupSpecialMarkerReturn_C";
                //spCurrCode.Visibility = Visibility.Collapsed;
                //lblNumAmountForeign.Visibility = Visibility.Collapsed;
                //numAmountForeign.Visibility = Visibility.Collapsed;
                ////spHkAmount.Visibility = Visibility.Collapsed;
                //lblNumPenaltyRtnAmount.Visibility = Visibility.Collapsed;
                //numPenaltyRtnAmount.Visibility = Visibility.Collapsed;
                //numAmountHKD.Visibility = Visibility.Visible;
                //lblNumAmount.Visibility = Visibility.Visible;
                //dpRealDate.IsEnabled = false;
                //cbReturnType.ItemsSource = null;
                //SpIOUReturnTypeOptLst _lst = new SpIOUReturnTypeOptLst();
                //_lst.Clear();
                //_lst.Add("", "  ");
                //_lst.Add("M", Lang.ReturnType_M);
                //_lst.Add("C", Lang.ReturnType_C);
                //_lst.Add("R", Lang.ReturnType_R);
                //_lst.Add("W", Lang.ReturnType_W);
                ////_lst.Add("TS", Lang.ReturnType_TS);
                //cbReturnType.ItemsSource = _lst;
            } else {  // 海外
                if (_data.wTranType.StartsWith("TS") || _data.wTranType.StartsWith("CW")) {
                    VisReturnType = Visibility.Collapsed;
                    if (_data.wTranType.StartsWith("TS")) {
                        _data.wReturnType = "TS";
                        VisTxtCW = System.Windows.Visibility.Collapsed;
                    }
                } else {
                    VisReturnType = System.Windows.Visibility.Visible;
                    VisTxtTS = System.Windows.Visibility.Collapsed;
                    VisTxtCW = System.Windows.Visibility.Collapsed;
                }
            }

            if (_tranType == "TSR" || _tranType == "CWR") {
                UcAmountVM1.MaxAmount = 0;
                UcAmountVM1.MinAmount = ConstantString.FloatMin;
                MaxAmountHKD = 0;
                MinAmountHKD = ConstantString.FloatMin;
                UcAmountVM2.MaxAmount = 0;
                UcAmountVM2.MinAmount = ConstantString.FloatMin;
            } else {
                MaxAmountHKD = ConstantString.FloatMax;
                MinAmountHKD = 0;
                UcAmountVM1.MaxAmount = ConstantString.FloatMax;
                UcAmountVM1.MinAmount = 0;
                UcAmountVM2.MaxAmount = ConstantString.FloatMax;
                UcAmountVM2.MinAmount = 0;
            }

            SpecialIOUTranData = new GetSpecialIOUTran_ByRowIdResult() {
                wRefNo = _data.wRefNo,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                wCounter = LoginInfo.wCounter,
                wOrgDate = _data.wOrgDate,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wCheckOutDateTime = DateTime.UtcNow.AddHours(8).Date,
                wLoanDateTime = DateTime.UtcNow.AddHours(8).Date,
                wBorrower = _data.wBorrower,
                wAgentCode = _data.wAgentCode,
                wAgentCName = _data.wAgentCName,
                wAgentCodeIn = _data.wAgentCodeIn,
                wAgentCodeInRoll = _data.wAgentCodeInRoll,
                wAgentStaff = _data.wAgentStaff,
                wGuarantorCodeIn = _data.wGuarantorCodeIn,
                //wSettleCurrCode = "HKD",
                //wFxRateHKD = 1,
                //wCurrCode = "HKD",
                wSettleCurrCode = _data.wSettleCurrCode,
                wFxRateHKD = _data.wSettleCurrCode == "HKD" ? 1 : _data.wFxRateHKD,
                //wAmountHKD = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmount ?? 0, 0),
                //wAmount = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmount ?? 0, 0),
                wAmount = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmount ?? 0, 0),
                //wAmountForeign = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmount ?? 0, 0),                  
                wAmountHKD = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmountHKD ?? 0, 0),
                wAmountForeign = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmount ?? 0, 0),
                wPenaltyRtnAmount = ((SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") ? _data.wPenaltyAmount ?? 0 : 0),
                wPendingAmount = _data.wPendingAmount,
                wPendingAmountHKD = _data.wPendingAmountHKD,
                wType = _data.wType,
                wSite = _data.wSite,
                wFxRate = _data.wFxRate,
                wRateType = _data.wRateType,
                wTranType = _tranType,
                wCreditDay = _data.wCreditDay,
                wCurrCode = _data.wSettleCurrCode,
                wIOUType = _data.wIOUType,
                wLastSettleDate = _data.wLastSettleDate,
                wTotSetAmt = 0,
                wTotSetAmtHKD = 0,
                wStatus = 'O',
                wIDNo = _data.wIDNo,
                wCustomerRowID = 0,
                wSettleCompNo = LoginInfo.wCompNo,
                wBadDebt = "N",
                wReturnType = _data.wReturnType,
                wOperateRefNo = _data.wOperateRefNo,
                wOperateStatus = _data.wOperateStatus,
                wBetLocation = _data.wBetLocation
            };
            //Foreign
            UcAmountVM1.wCurrCode = SpecialIOUTranData.wCurrCode;
            UcAmountVM1.wFxRate = SpecialIOUTranData.wFxRate ?? 0;
            UcAmountVM1.wAmount = SpecialIOUTranData.wAmountForeign ?? 0;
            UcAmountVM1.IsEnabledwCurrCode = false;

            UcAmountVM2.wCurrCode = SpecialIOUTranData.wSettleCurrCode;
            UcAmountVM2.wAmount = SpecialIOUTranData.wAmount ?? 0;

            UcCustomerVM.wAgentCodeIn = SpecialIOUTranData.wAgentCodeIn;
            UcCustomerVM.wCustCName = SpecialIOUTranData.wBorrower;
            TotSettleAmount = SpecialIOUTranData.wAmountHKD + SpecialIOUTranData.wPenaltyRtnAmount;

            VisSpPenaltyRtn = (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") ? Visibility.Visible : Visibility.Collapsed;
            VisSpTotSettleAmount = (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") ? Visibility.Visible : Visibility.Collapsed;
            if (SpecialIOUTranData.wPenaltyRtnAmount == 0) {
                VisSpPenaltyRtn = Visibility.Collapsed;
                VisSpTotSettleAmount = Visibility.Collapsed;
            }

            IsAmountHKDEdit = false;
            if (_data.wSettleCurrCode == "HKD")
                EnableHKDCurr(false);
            else
                EnableHKDCurr(true);

            LoadAuth();
            if (_data.wRateType == 'M') {//月Rate
                UcAmountVM1.IsMonthRate = true;
            }
            UcAmountVM1.wAmount = (_data.wAmount + _data.wPenaltyRtnAmount ?? 0);
        }

        private bool Validation() {
            return DoValidation(new Dictionary<string, bool>() {
                { string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wSumAmount), UcAmountVM1.wAmount == 0 && wPenaltyRtnAmount == 0},
                { Lang.global_msgInfoReturnTypeIsRequired, VisReturnType == System.Windows.Visibility.Visible && SpecialIOUTranData.wReturnType == null},
                { Lang.txtMsgInfoPlsInput + " " + Lang.txtReturnDateTime, SpecialIOUTranData.wCurDateTime == null},
                { Lang.global_msgBlock_CWO_TSO, (SpecialIOUTranData.wTranType == "TSR" || SpecialIOUTranData.wTranType == "CWR")},
                {Lang.global_msgErrOverSettleAmount, UcAmountVM1.wAmount > __MaxPendingAmount},
                {Lang.global_msgErrOverSettlePenaltyAmount, wPenaltyRtnAmount > __MaxPenaltyAmount}
                //{ Lang.global_msgErrOverSettleAmount, ValidateNumAmountAndNumAmountHKD(SpecialIOUTranData)}

            });
            /* if (SpecialIOUTranData.wAmount == 0 && SpecialIOUTranData.wAmountHKD == 0 && SpecialIOUTranData.wPenaltyRtnAmount == 0) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrCannotBeZero);
                ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeZero);
                return false;
            }
            else if (VisReturnType == System.Windows.Visibility.Visible && SpecialIOUTranData.wReturnType == null) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgInfoReturnTypeIsRequired);
                ShowMessage(DialogType.Error, Lang.global_msgInfoReturnTypeIsRequired);
                return false;
            }
            else if (SpecialIOUTranData.wCurDateTime == null) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgInfoPlsInput + " " + Lang.txtReturnDateTime);
                ShowMessage(DialogType.Error, Lang.txtMsgInfoPlsInput + " " + Lang.txtReturnDateTime);
                return false;
            }
            else if (!ValidateNumAmountAndNumAmountHKD(SpecialIOUTranData)) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrOverSettleAmount);
                ShowMessage(DialogType.Error, Lang.global_msgErrOverSettleAmount);
                return false;
            }
            else {
                //btnSave.IsEnabled = btnCancel.IsEnabled = false;
                //ctlBusy.IsBusy = true;
                //__updByActionCode = ucActionCode.BindingSubmitCode;
                //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.New);
            }*/
        }
        private void SaveData(bool pIsPrint = false) {
            GetSpecialIOUTran_ByRowIdResult _data = SpecialIOUTranData;
            _data.wCurDateTime = DateTime.UtcNow.AddHours(8);
            _data.wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault();
            _data.wCounter = LoginInfo.wCounter;
            _data.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
            //_data.wBorrower = string.IsNullOrEmpty(_data.wBorrower) ? ((vwSpecialIOUTran)Param.Key).wBorrower : _data.wBorrower;
            _data.wBorrower = string.IsNullOrEmpty(UcCustomerVM.wCustCName) ? SpecialIOUTranData.wBorrower : UcCustomerVM.wCustCName;
            //_data.wSettleCurrCode ="HKD";
            //_data.wFxRateHKD = 1;
            if (_data.wSettleCurrCode == "HKD") {
                _data.wFxRateHKD = 1;
            }

            _data.wAmountHKD = Convert.ToDecimal(SpecialIOUTranData.wAmount * SpecialIOUTranData.wFxRate);
            //_data.wAmount = Convert.ToDecimal(UcAmountVM2.wAmount);
            _data.wAmount = Convert.ToDecimal(UcAmountVM1.wAmount);
            _data.wAmountForeign = Convert.ToDecimal(UcAmountVM1.wAmount);
            if (_data.wType == "C")
                _data.wAmountForeign = Convert.ToDecimal(SpecialIOUTranData.wAmount.Value);

            _data.wPenaltyRtnAmount = Convert.ToDecimal(SpecialIOUTranData.wPenaltyRtnAmount.Value);
            _data.wInputDateTime = DateTime.UtcNow.AddHours(8);
            //_data.wAmountForeign = _data.wAmount * _data.wFxRate;
            _data.wSMSSelected = "N";
            _data.wLastSettleDate = _data.wLastSettleDate == null ? DateTime.Today : _data.wLastSettleDate;
            _data.wUpdBy = base.UpdateUserRid ?? 0;
            _data.wAuthBy = base.UpdateAuthRid ?? 0;
            _data.wUpdDt = DateTime.UtcNow.AddHours(8);

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wFuncCd = FunctionCd;
            pTM.wSkipSpecialIOU = IsSkipSpecialIOU ? 'Y' : 'N';
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            int _tmpDtlCount = 1;
            int _tmpTranID = 1;
            decimal _tmpRtnAmount = UcAmountVM1.wAmount;
            decimal _tmpRtnPenaltyAmount = wPenaltyRtnAmount;

            decimal _tmpRealRtnAmount = 0;
            decimal _tmpRealRtnPenaltyAmount = 0;

            //SendMessage
            if (LoginInfo.wIsCounter) {
                Func.SendMoniterMessage(new DualMonDataModel() {
                    wAgentCode = _data.wAgentCode,
                    wAgentCName = _data.wAgentCName,
                    wType = "IOU",
                    wTranType = _data.wTranType,
                    // wAmount = _data.wAmountHKD,
                    wAmount = _tmpRealRtnAmount + _tmpRealRtnPenaltyAmount,
                    wTotalAmount = (_data.wBorrower == _data.wAgentCName || _AuthLst.Where(q => q.wCName == _data.wBorrower).Any()) ? _data.wAgentSelfTotalAmount : null
                });
            }


            //Create
            #region "Create"
            foreach (var item in IOUSplitLst.OrderBy(o => o.RowID)) {

                if (_tmpRtnAmount > 0 || _tmpRtnPenaltyAmount > 0) {

                    _tmpRealRtnAmount = 0;
                    _tmpRealRtnPenaltyAmount = 0;

                    if (_tmpRtnAmount <= item.wPendingAmount) {
                        _tmpRealRtnAmount = _tmpRtnAmount;
                    } else {
                        _tmpRealRtnAmount = item.wPendingAmount;
                    }

                    if (_tmpRtnPenaltyAmount <= item.wPenaltyAmount) {
                        _tmpRealRtnPenaltyAmount = _tmpRtnPenaltyAmount;
                    } else {
                        _tmpRealRtnPenaltyAmount = item.wPenaltyAmount;
                    }

                    _tmpRtnAmount = _tmpRtnAmount - _tmpRealRtnAmount;
                    _tmpRtnPenaltyAmount = _tmpRtnPenaltyAmount - _tmpRealRtnPenaltyAmount;

                    if (_tmpRealRtnAmount + _tmpRealRtnPenaltyAmount > 0) {

                        //Gen FROM Record
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _tmpTranID,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.FROM,
                            wTransferType = TransferType.CASH,
                            RowID = _data.RowID,
                            wAgentCodeIn = _data.wAgentCodeIn,
                            wType = "",
                            wCompNo = _data.wCompNo,
                            wCageCodeIn = _data.wCageCodeIn,
                            wCounter = _data.wCounter,
                            //wAmount = _data.wAmount ?? 0,
                            wAmount = _tmpRealRtnAmount + _tmpRealRtnPenaltyAmount,
                            wCurrCode = _data.wCurrCode,
                            wFxRate = _data.wFxRate ?? 0,
                            wRefNo = "",
                            wRemark = _data.wRemark,
                            wFxRateToHKD = _data.wFxRateHKD ?? 0,
                            wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                        });
                        _tmpDtlCount++;

                        //Gen To Record
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _tmpTranID,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.TO,
                            wTransferType = TransferType.SPIOU,
                            RowID = 0,
                            wAgentCodeIn = _data.wAgentCodeIn,
                            wType = _data.wType,
                            wCompNo = _data.wCompNo,
                            wCageCodeIn = _data.wCageCodeIn,
                            wCounter = _data.wCounter,
                            //wAmount = _data.wAmount ?? 0,
                            wAmount = _tmpRealRtnAmount,
                            wPenalty = _tmpRealRtnPenaltyAmount,
                            wCurrCode = _data.wCurrCode,
                            wFxRate = _data.wFxRate ?? 0,
                            //wRefNo = _data.wRefNo,
                            wRefNo = item.wRefNo,
                            wRemark = _data.wRemark,
                            wFxRateToHKD = _data.wFxRateHKD ?? 0,
                            IOUDtl = new IOUTranDtl() {
                                DtlID = _tmpDtlCount,
                                wReturnType = _data.wReturnType,
                                wTranType = _data.wTranType,
                                wCreditDay = _data.wCreditDay,
                                wPenaltyRate = _data.wPenaltyRate,
                                wOperateRefNo = _data.wOperateRefNo,
                                wForeignTourNo = _data.wForeignTourNo,
                                wSettleCurrCode = _data.wSettleCurrCode,
                                wFxRateHKD = _data.wFxRateHKD ?? 1,
                                wBetLocation = _data.wBetLocation,
                                wAmountForeign = _data.wAmountForeign ?? 0,
                                wRateType = _data.wRateType,
                                wCreditAgentCodeIn = item.wAgentCodeIn,
                                wRollSource = item.wRollSource,
                            },
                            wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                        });

                        _tmpDtlCount++;
                        _tmpTranID++;

                    }
                }

            }
            #endregion

            pTCM.pTM = pTM;
            if (__isOnlyUpdatePhoto) {
                Save_Image(_data.wCustomerRowID.ToString());
                Run_CloseCommand(true);
                return;
            }
            bool _RtnResult = Set_Transfer(ref pTCM, true);
            if (_RtnResult) {
                Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                __isOnlyUpdatePhoto = true;
                long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == _data.wTranType).FirstOrDefault().RowID ?? -1;
                if (_tempRowId > 0) {
                    ParamIn.bRowID = _tempRowId;
                    ParamIn.bActionType = ActionType.UPDATE;
                } else {
                    __isOnlyUpdatePhoto = true;
                }

                if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                    if (!__isOnlyUpdatePhoto) {
                        LoadData(_tempRowId);
                    }
                    //Save Image
                    string _customerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == _data.wTranType).FirstOrDefault().wCustomerRID.ToString();
                    SpecialIOUTranData.wCustomerRowID = pTCM.TransferCentreResult.Where(x => x.wTranType == _data.wTranType).FirstOrDefault().wCustomerRID;
                    Save_Image(_customerRID);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }

                if (pIsPrint) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                    //Print(_tempRowId);
                } else {
                    Run_CloseCommand(_RtnResult);
                }

            }

        }

        //comment out because need to popup multi print window
        //public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
        //    //Run_CloseCommand();
        //}

        private async void Print(long pRowID) {
            BaseSinglePrint(pRowID, TransferType.SPIOU.ToString());
            //GetSpecialIOUTran_ByRowIdResult pData = null;
            //GetSpecialIOUTran_ByRowIdRt _rt = new GetSpecialIOUTran_ByRowIdRt() { pRowId = pRowID };
            //GetSpecialIOUTran_ByRowIdRp _rp = await __repository.GetSpecialIOUTran_ByRowId(_rt);
            //if (_rp.msg == "OK" && _rp.wLst!=null)
            //{
            //    pData = _rp.wLst;
            //    pData.wIOUType = "SPIOU";
            //    pData.wTxtPenaltyM = "";
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrHasNoDataToPrint);
            //}
            //if (pData == null) {
            //    Run_CloseCommand();
            //    return;
            //}
            //var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //    RowID = -1,
            //    wCompGroupID = LoginInfo.wCompGroupID,
            //    wCompNo = LoginInfo.wCompNo,
            //    wLineGrp = LoginInfo.wLineGrp,
            //    wTableName = "Marker_Return",
            //    wSource = pData,
            //    wPrinterName = LoginInfo.wPrinterIOU
            //};
            //CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //            new ModelBase() { bData = printObj });
        }


        private void Save_Image(string pCustomerRID) {
            if (UcCustomerVM.UcPhotoVM.SaveFile(pCustomerRID)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //Run_CloseCommand();
            }
        }
        private void TotSettleAmount_LostFocus(string text) {
            if (SpecialIOUTranData == null) return;
            var value = Convert.ToDouble(text);
            if (__tmpAmountHKD != value) {
                __tmpAmountHKD = value;
                ValidateNumAmountAndNumAmountHKD(SpecialIOUTranData);
            }
            TotSettleAmount = SpecialIOUTranData.wAmountHKD + SpecialIOUTranData.wPenaltyRtnAmount;

        }
        private bool ValidateNumAmountAndNumAmountHKD(GetSpecialIOUTran_ByRowIdResult _data) {
            return UcAmountVM1.wAmount > _data.wPendingAmount;
        }

        private void calcwAmount(string sender) {
            //if (SpecialIOUTranData == null) return;
            //if (UcAmountVM2.wCurrCode != null && UcAmountVM1.wCurrCode != null) {
            //    if (UcAmountVM2.wCurrCode == UcAmountVM1.wCurrCode) {
            //        if (sender != "numFxRate")
            //            if (sender != "numAmount")
            //                UcAmountVM1.wFxRate = 1;
            //    }
            //    //if currency code  = HKD,
            //    if (UcAmountVM2.wCurrCode == "HKD") {
            //        SpecialIOUTranData.wFxRateHKD = UcAmountVM1.wFxRate;
            //        if (sender != "numAmount") //do not set numAmount if numAmount changed, numAmountHKD <= numAmount
            //            UcAmountVM2.wAmount = UcAmountVM1.wAmount * UcAmountVM1.wFxRate;
            //        SpecialIOUTranData.wAmountHKD = UcAmountVM2.wAmount;
            //        EnableHKDCurr(false);
            //    } else { //not HKD settlecurrcode
            //        EnableHKDCurr(true);

            //        if (sender != "numAmount")
            //            UcAmountVM2.wAmount = (UcAmountVM1.wAmount * UcAmountVM1.wFxRate);
            //        SpecialIOUTranData.wAmountHKD = (UcAmountVM2.wAmount * UcAmountVM2.wFxRate);
            //    }
            //    ValidateNumAmountAndNumAmountHKD(SpecialIOUTranData);
            //    __tmpAmountF = Convert.ToDouble(UcAmountVM1.wAmount);
            //    __tmpFixRate = Convert.ToDouble(UcAmountVM1.wFxRate);
            //    __tmpAmount = Convert.ToDouble(UcAmountVM2.wAmount);
            //    __tmpFixRateHKD = Convert.ToDouble(UcAmountVM2.wFxRate);
            //}
        }
        //amountForeign
        void _UcAmountVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAmount":
                    calcwAmount("numAmountForeign");
                    TotSettleAmount = SpecialIOUTranData.wAmountHKD + SpecialIOUTranData.wPenaltyRtnAmount;
                    break;
                case "wFxRate":
                    calcwAmount("numFxRate");
                    break;
                default:
                    break;
            }
        }
        void _UcAmountVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAmount":
                    calcwAmount("numAmount");
                    TotSettleAmount = SpecialIOUTranData.wAmountHKD + SpecialIOUTranData.wPenaltyRtnAmount;
                    break;
                case "wFxRate":
                    calcwAmount("numFxRateHKD");
                    break;
                default:
                    break;
            }
        }
        private void EnableHKDCurr(bool pShow = false) {
            if (!pShow) {
                //txtCurrRateHKD.Visibility = System.Windows.Visibility.Collapsed;
                VisSpHKDAmount = System.Windows.Visibility.Collapsed;
            } else {
                //txtCurrRateHKD.Visibility = System.Windows.Visibility.Visible;
                VisSpHKDAmount = System.Windows.Visibility.Visible;
            }
        }

        private void EditAmountHKDEnable() {
            IsAmountHKDEdit = !IsAmountHKDEdit;
        }

        private async void LoadAuth() {
            GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = SpecialIOUTranData.wAgentCodeIn, pType = "IOU" };
            GetAgentAuthByCodeInRp _rp = await __repository.GetAgentAuthByCodeIn(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                _AuthLst = _rp.wLst.ToList();
            }
        }

        private async void LoadIOUTran_ByGuid(string pGuid) {

            GetIOUTran_ByGuidRp _rp = await __repository.GetIOUTran_ByGuidAsync(new GetIOUTran_ByGuidRt() { pGuid = pGuid });
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    IOUSplitLst = new ObservableCollection<IOUSplitModel>();
                    foreach (var item in _rp.wLst) {
                        IOUSplitLst.Add(new IOUSplitModel() {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCode_Display = item.wAgentCode_Display,
                            RowID = item.RowID,
                            wRefNo = item.wRefNo,
                            wAmount = item.wAmount,
                            wPendingAmount = item.wPendingAmount,
                            wPenaltyRtnAmount = item.wPenaltyRtnAmount,
                            wPenaltyAmount = item.wPenaltyAmount,
                            wTranType = item.wTranType,
                            wRollSource = item.wRollSource,
                            wContractNo = item.wContractNo,
                            wCreditDay = item.wCreditDay,
                            wPenaltyRate = item.wPenaltyRate,
                            wBadDebt = item.wBadDebt,

                            wConditionType = item.wConditionType
                        });

                        wPenaltyRtnAmount = item.wTTLPenalty;
                        UcAmountVM1.wAmount = item.wTTLPendingAmount;

                        __MaxPendingAmount = item.wTTLPendingAmount;
                        __MaxPenaltyAmount = item.wTTLPenalty;

                        RaisePropertyChanged("wRefNo");
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }
        #endregion
    }
}
