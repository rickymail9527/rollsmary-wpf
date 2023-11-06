using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using System.Xml.Serialization;

namespace RollsMary.Settlement.ViewModel {
    public class SettleInstantV3ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcCustomerVM != null) {
                _UcCustomerVM.Cleanup();
            }

            if (__UcAgentVM != null) {
                __UcAgentVM.Cleanup();
            }

            if (_YearMonthVM != null) {
                _YearMonthVM.Cleanup();
            }

            if (__ucMthEndFxRateVM != null) {
                __ucMthEndFxRateVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleInstantV2ViewModel>(TypeKey);
        }

        private long __customerRid = 0;
        private SettlementRepository _repository = new SettlementRepository();
        private string __curYearMth = "";
        private decimal? __minRolling = 0;
        private string __rtnStatus;
        private long __updByUserRid;
        private bool _isAgentHavePoint = false;
        private bool __HaveProgram = false;

        public SettleInstantV3ViewModel() {
            AgentVM.wAgentCodeText = Lang.txtCustomInstantCard;
            AgentBPlayVM.wAgentCodeText = Lang.txtInstantCardBPlay;

            __rtnStatus = "OK";
        }

        #region getter and setter
        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { wIsEnabled = false, VisAgentCodeText = Visibility.Collapsed };
                }
                return __UcAgentVM;
            }
        }

        private UcYearMthViewModel _YearMonthVM;
        public UcYearMthViewModel YearMonthVM {
            get {
                if (_YearMonthVM == null) {
                    _YearMonthVM = new UcYearMthViewModel();
                }
                return _YearMonthVM;
            }
        }

        private UcCustomerViewModel _UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcCustomerViewModel();
                }

                return _UcCustomerVM;
            }
        }

        private UcMthEndFxRateViewModel __ucMthEndFxRateVM;
        public UcMthEndFxRateViewModel UcMthEndFxRateVM {
            get { return __ucMthEndFxRateVM; }
            set { Set(() => UcMthEndFxRateVM, ref __ucMthEndFxRateVM, value); }
        }

        private ObservableCollection<GetSettleInstantPointExpenseResult> __AgentCommByDrinkGrpLst;
        public ObservableCollection<GetSettleInstantPointExpenseResult> AgentCommByDrinkGrpLst {
            get { return __AgentCommByDrinkGrpLst; }
            set { Set(() => AgentCommByDrinkGrpLst, ref __AgentCommByDrinkGrpLst, value); }
        }

        private ObservableCollection<GetSettleInstantRollingV3Result> __SettleInstantInfoLst;
        public ObservableCollection<GetSettleInstantRollingV3Result> SettleInstantInfoLst {
            get { return __SettleInstantInfoLst; }
            set {
                Set(() => SettleInstantInfoLst, ref __SettleInstantInfoLst, value);
            }
        }

        private ObservableCollection<InstantRollingModelV2> _SettleInstantInfoModel;
        public ObservableCollection<InstantRollingModelV2> SettleInstantInfoModel {
            get { return _SettleInstantInfoModel; }
            set {
                Set(() => SettleInstantInfoModel, ref _SettleInstantInfoModel, value);
            }
        }


        //Card List
        //1. 即出咭戶口
        private GetSettleInstantCardSetLst_ByAgentResult __InstantCommCard;
        public GetSettleInstantCardSetLst_ByAgentResult InstantCommCard {
            get { return __InstantCommCard; }
            set {
                Set(() => InstantCommCard, ref __InstantCommCard, value);
            }
        }

        //2.好E投即出咭戶口
        private GetSettleInstantCardSetLst_ByAgentResult __EasyBetInstantCard;
        public GetSettleInstantCardSetLst_ByAgentResult EasyBetInstantCard {
            get { return __EasyBetInstantCard; }
            set {
                Set(() => EasyBetInstantCard, ref __EasyBetInstantCard, value);
            }
        }

        //3. 即出會員消費咭戶口
        private GetSettleInstantCardSetLst_ByAgentResult __InstantExpCard;
        public GetSettleInstantCardSetLst_ByAgentResult InstantExpCard {
            get { return __InstantExpCard; }
            set {
                Set(() => InstantExpCard, ref __InstantExpCard, value);
            }
        }

        //4. 即出久前消費咭戶口
        private GetSettleInstantCardSetLst_ByAgentResult __InstantBFExpCard;
        public GetSettleInstantCardSetLst_ByAgentResult InstantBFExpCard {
            get { return __InstantBFExpCard; }
            set {
                Set(() => InstantBFExpCard, ref __InstantBFExpCard, value);
            }
        }

        //5.自訂即出咭戶口
        private UcAgentViewModel _AgentVM;
        public UcAgentViewModel AgentVM {
            get {
                if (_AgentVM == null) {
                    _AgentVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _AgentVM;
            }
        }

        //6.B數即出咭戶口
        private UcAgentViewModel _AgentBPlayVM;
        public UcAgentViewModel AgentBPlayVM {
            get {
                if (_AgentBPlayVM == null) {
                    _AgentBPlayVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _AgentBPlayVM;
            }
        }

        private bool __IsMonSettle;
        public bool IsMonSettle {
            get { return __IsMonSettle; }
            set { Set(() => IsMonSettle, ref __IsMonSettle, value); }
        }

        private bool __IsHavePoint;
        public bool IsHavePoint {
            get { return __IsHavePoint; }
            set { Set(() => IsHavePoint, ref __IsHavePoint, value); }
        }

        private bool __Is_ExpenseInfo_Busy;
        public bool Is_ExpenseInfo_Busy {
            get { return __Is_ExpenseInfo_Busy; }
            set { Set(() => Is_ExpenseInfo_Busy, ref __Is_ExpenseInfo_Busy, value); }
        }

        private bool __Is_CardInfo_Busy;
        public bool Is_CardInfo_Busy {
            get { return __Is_CardInfo_Busy; }
            set { Set(() => Is_CardInfo_Busy, ref __Is_CardInfo_Busy, value); }
        }

        private bool __Is_RollingInfo_Busy;
        public bool Is_RollingInfo_Busy {
            get { return __Is_RollingInfo_Busy; }
            set { Set(() => Is_RollingInfo_Busy, ref __Is_RollingInfo_Busy, value); }
        }

        private bool __IsEnableMonSettle;
        public bool IsEnableMthSettle {
            get { return __IsEnableMonSettle; }
            set {
                Set(() => IsEnableMthSettle, ref __IsEnableMonSettle, value);
                RaisePropertyChanged("IsEnableMonSettle");
            }
        }

        private bool __IsEnableHavePoint;
        public bool IsEnableHavePoint {
            get { return __IsEnableHavePoint; }
            set {
                Set(() => IsEnableHavePoint, ref __IsEnableHavePoint, value);
                RaisePropertyChanged("IsEnableHavePoint");
            }
        }

        private bool __IsSysEnableMonSettle = SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V3_MI", "") == "Y";

        private ObservableCollection<Option> _DeductExpenseOptLst;
        public ObservableCollection<Option> DeductExpenseOptLst {
            get { return _DeductExpenseOptLst; }
            set {
                Set(() => DeductExpenseOptLst, ref _DeductExpenseOptLst, value);
            }
        }

        private string _DeductExpenseOpt;
        public string DeductExpenseOpt { get { return _DeductExpenseOpt; } set { Set(() => DeductExpenseOpt, ref _DeductExpenseOpt, value); } }

        private string __HideColumns;

        public string HideColumns {
            get { return __HideColumns; }
            set {
                Set(() => HideColumns, ref __HideColumns, value);
                RaisePropertyChanged("HideColumns");
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle { get { return __wHeaderTitle; } set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); } }

        private double _wGlobalPointFxRate;
        public double wGlobalPointFxRate {
            get { return _wGlobalPointFxRate; }
            set { Set(() => wGlobalPointFxRate, ref _wGlobalPointFxRate, value); }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set { Set(() => wRemark, ref _wRemark, value); }
        }
        #endregion

        #region public method
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEINSTANT_V3;
            TitleName = Lang.typeSETTLEINSTANT_V3_Core;
            wHeaderTitle = Lang.typeSETTLEINSTANT_V3_Core;

            base.Set_ViewModel();
        }

        public override void Run_SearchCommand() {
            base.Run_SearchCommand();
            LoadAgentCommByDrinkGrp();
            LoadSettleInstantInfo();
            //LoadSettleInstantRollingInfo();
            LoadCurrFxRate();

            ChangeIsHavePoint(IsHavePoint ? "Y" : "N");
            ChangeIsMonSettle(IsMonSettle ? "Y" : "N");
        }

        public override bool Before_SavePrintCommand() {
            if (__rtnStatus != "OK") {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            }
            else if (__curYearMth != YearMonthVM.YearMth) {
                MessageBox.Show(Lang.txtHasPeriodUpdate);
                return false;
            }
            else if (SettleInstantInfoLst == null || SettleInstantInfoLst.Count == 0) {
                MessageBox.Show(Lang.txtNoRolling, Lang.txtError, MessageBoxButton.OK);
                return false;
            }
            else if (UcMthEndFxRateVM.MthEndFxRateLst != null && UcMthEndFxRateVM.MthEndFxRateLst.Count() > 0) {
                DataList<Base.BaseService.GetMthEndFxRateResult> _CurrList = UcMthEndFxRateVM.MthEndFxRateLst;
                foreach (Base.BaseService.GetMthEndFxRateResult _data in _CurrList) {
                    if (_data.wFxRateDaily <= 0 || _data.wFxRateDivideDaily <= 0 || (_data.wFxRateDaily == 1 && _data.wFxRateDivideDaily == 1) && _data.wCurrCode != _data.wToCurrCode) {
                        MessageBox.Show(Lang.txtInvalidFxRate + ":" + _data.wCurrCode + "-->" + _data.wToCurrCode, Lang.txtError, MessageBoxButton.OK);
                        return false;
                    }
                }
            }
            else if (string.IsNullOrEmpty(UcCustomerVM.wCustCName) && string.IsNullOrEmpty(UcAgentVM.wAgentCName)) {
                MessageBox.Show(MsgLang.err_CUSTCNAME_EMPTY, Lang.txtError, MessageBoxButton.OK);
                return false;
            }
            else if (UcMthEndFxRateVM.MthEndFxRateLst == null || UcMthEndFxRateVM.MthEndFxRateLst.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.txtInvalidFxRate + Lang.global_txtPreparing);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override bool Before_PreviewCommand() {
            this.UpdateInstantInfo();

            if (UcMthEndFxRateVM.MthEndFxRateLst == null || UcMthEndFxRateVM.MthEndFxRateLst.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.txtInvalidFxRate + Lang.global_txtPreparing);
                return false;
            }

            return base.Before_PreviewCommand();
        }

        public override void Run_SavePrintCommand() {
            this.UpdateInstantInfo();
            base.Run_SaveCommand();
            ProcessAction();
        }

        public override void Preload() {
            LoadAgent(() => {
                LoadAgentCommByDrinkGrp();
                LoadSettleInstantInfo();
                LoadCurrFxRate();
            });
            LoadDeductExpenseOptLst();
            DeductExpenseOpt = "3";
            base.Preload();
        }
        #endregion

        #region ICommand
        private ICommand __ChangeIsMonSettleCommand;
        public ICommand ChangeIsMonSettleCommand {
            get {
                if (__ChangeIsMonSettleCommand == null) {
                    __ChangeIsMonSettleCommand = new RelayCommand<string>((param) => ChangeIsMonSettle(param));
                }
                return __ChangeIsMonSettleCommand;
            }
        }

        private ICommand __ChangeIsHavePointCommand;
        public ICommand ChangeIsHavePointCommand {
            get {
                if (__ChangeIsHavePointCommand == null) {
                    __ChangeIsHavePointCommand = new RelayCommand<string>((param) => ChangeIsHavePoint(param));
                }
                return __ChangeIsHavePointCommand;
            }
        }

        private ICommand _CheckAllCommand;
        public ICommand CheckAllCommand {
            get {
                if (_CheckAllCommand == null) {
                    _CheckAllCommand = new RelayCommand(() => OnCheckAllCommand());
                }
                return _CheckAllCommand;
            }
        }

        private ICommand _UncheckAllCommand;
        public ICommand UncheckAllCommand {
            get {
                if (_UncheckAllCommand == null) {
                    _UncheckAllCommand = new RelayCommand(() => OnUnCheckAllCommand());
                }
                return _UncheckAllCommand;
            }
        }

        public override void Run_PreviewCommand() {
            base.Run_PreviewCommand();
            string _instantCardCodeIn = this.AgentVM.wAgentCodeIn ?? string.Empty;

            if (_instantCardCodeIn != "") {
                // 2023-06-19 Osborn fix InstantBFExpCard or InstantExpCard is null
                var checkCode = "";
                if (InstantBFExpCard !=null) {
                    checkCode += _instantCardCodeIn == InstantBFExpCard.wInstantCodeIn ? "1" : "0";
                }
                else {
                    checkCode += "0";
                }
                if (InstantExpCard != null) {
                    checkCode += _instantCardCodeIn == InstantExpCard.wInstantCodeIn ? "1" : "0";
                }
                else {
                    checkCode += "0";
                }
                if (checkCode != "00") {
                    MessageBox.Show(Lang.txtInstantCommCard + Lang.txtError);
                    return;
                }
                //if (_instantCardCodeIn == InstantBFExpCard.wInstantCodeIn || _instantCardCodeIn == InstantExpCard.wInstantCodeIn) {
                //    MessageBox.Show(Lang.txtInstantCommCard + Lang.txtError);
                //    return;
                //}
            }

            int _deductExpOpt = 3;
            decimal? _totRolling = 0;

            if (SettleInstantInfoLst != null) {
                foreach (var e in SettleInstantInfoLst) {
                    if (e.wConfirm) {
                        _totRolling += e.w_TotalRoll;
                    }
                }
            }

            if (__minRolling > _totRolling || _totRolling <= 0) {
                ShowMessage(DialogType.Information, Lang.txtRollingTotal + Lang.msgErrNotSufficient);
                return;
            }
            if (AgentCommByDrinkGrpLst != null && AgentCommByDrinkGrpLst.Count > 0) {
                _deductExpOpt = Convert.ToInt16(DeductExpenseOpt);
            }
            ///
            /// Report V3:
            ///

            IsBusy = true;

            string _strExtend;
            string _strReportName;
            _strReportName = "rSettleTranInstantV3";

            _strExtend = "";
            _strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pDate={3}&pShift={4}&pYearMth={5}&pAgentCodeIns={6}&pLineGrp={7}&pMode={8}&pUpdBy={9}&" +
                                       "pDeductExpOpt={10}&pInstantCardCodeIn={11}&pWatermark={12}&pLocationGrp={13}&pGlobalPointFxRate={14}&" +
                                       "pCounter={15}&pSettleType={16}&pHavePoint={17}&pCurrLst={18}&pCommLst={19}&pLangCode={20}&pGuid={21}",
                                       _strReportName, LoginInfo.wCompNo, LoginInfo.wCageCodeIn, (LoginInfo.wInputDate == null) ? "" : ((DateTime)LoginInfo.wInputDate).ToString(ConstantString.STR_DATETIME),
                                       LoginInfo.wInputShift, __curYearMth, UcAgentVM.wAgentCodeIn, LoginInfo.wLineGrp,
                                       "V",
                                       LoginInfo.wUserRid, _deductExpOpt, _instantCardCodeIn, "PREVIEW",
                                       LoginInfo.wCompLocationGrp, Convert.ToDecimal(wGlobalPointFxRate),
                                       LoginInfo.wCounter, IsMonSettle ? "MI" : "I", IsHavePoint ? "Y" : "N",
                                       SerializeCurrListXML(),
                                       SerializeObj_CompCurrencyLstXML(),
                                       LoginInfo.wPrintoutLang,
                                       SettleInstantInfoLst.FirstOrDefault().wGuid
                                       );
            //AcsShared.Call_ActiveReport(_strExtend);
            Call_ActiveReport(_strExtend, base.FunctionCd);

            IsBusy = false;
        }
        #endregion

        #region private method
        private void LoadDeductExpenseOptLst() {
            List<Option> _temp = new List<Option>();
            _temp.Add(new Option() { Key = "0", Title = Lang.txtShareExpOnly });
            _temp.Add(new Option() { Key = "1", Title = Lang.txtNonShareExpOnly });
            _temp.Add(new Option() { Key = "3", Title = Lang.txtAll });
            _temp.Add(new Option() { Key = "9", Title = Lang.global_txtUnSelectAll });
            DeductExpenseOptLst = new ObservableCollection<Option>(_temp.OrderBy(e => e.Key));
        }

        private async void LoadAgent(Action Loaded) {
            var pRt = new GetAgentByCodeInRt() {
                pAgentCodeIn = ParamIn.bAgentCodeIn
            };
            var rp = await _repository.GetAgentByCodeIn(pRt);
            if (rp.msg == "OK" && rp.wLst != null) {
                var data = rp.wLst.FirstOrDefault();
                string yearMth = ParamIn.bData as string;
                SetData(data, yearMth, string.IsNullOrEmpty(LoginInfo.wIsOverseaLocation) ? "N" : LoginInfo.wIsOverseaLocation);
                if (Loaded != null) Loaded();
            }
        }

        private void SetData(object data, string pPeriodCodeIn, string pIsOverseaLocation) {

            UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            YearMonthVM.CompNo = LoginInfo.wCompNo;
            YearMonthVM.BindingYearMth = pPeriodCodeIn;
            UcCustomerVM.wIsEnabled = true;
            UcCustomerVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            AgentBPlayVM.wIsEnabled = false;
            /*
                Index No.

                9 ~ 11 = 轉碼數 (股本，IOU，公司)
                15,17,19 = 佣金率 (股本，IOU，公司)
                14,16,18,20,22 = 積分率(ALL)

            */

            HideColumns = "9,10,11,15,17,19,14,16,18,20,22";
        }

        private async void LoadAgentCommByDrinkGrp() {
            Is_ExpenseInfo_Busy = true;

            GetSettleInstantPointExpenseRt pRt = new GetSettleInstantPointExpenseRt() {
                pYearMth = YearMonthVM.YearMth,
                pAgentCodeIn = ParamIn.bAgentCodeIn,
                pLocationGrp = ""
            };
            var rp = await _repository.GetSettleInstantPointExpense(pRt);

            if (rp.wLst != null && rp.wLst.Count() > 0) {
                AgentCommByDrinkGrpLst = new ObservableCollection<GetSettleInstantPointExpenseResult>(rp.wLst);
            }

            Is_ExpenseInfo_Busy = false;
        }

        private async void LoadSettleInstantRollingInfo() {

            Is_RollingInfo_Busy = true;

            GetSettleInstantRollingV3Rt pRt = new GetSettleInstantRollingV3Rt() {
                pCompNo = LoginInfo.wCompNo,
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pDate = LoginInfo.wInputDate,
                pShift = Convert.ToChar(LoginInfo.wInputShift),
                pYearMth = YearMonthVM.YearMth,
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                pLineGrp = LoginInfo.wLineGrp,
                pUpdBy = LoginInfo.wUserRid,
                pLocationGrp = LoginInfo.wCompLocationGrp,
                pSettleType = IsMonSettle ? "MI" : "I",
            };

            var rp = await _repository.GetSettleInstantRollingV3(pRt);
            __minRolling = 0;
            SettleInstantInfoLst = null;
            if (rp.wLst != null && rp.wLst.Count() > 0) {
                SettleInstantInfoLst = new ObservableCollection<GetSettleInstantRollingV3Result>(rp.wLst);
                SettleInstantInfoModel = SetInstantRollingModel(rp.wLst.ToList());
                var _data = rp.wLst.First();
                __minRolling = _data.wMinRolling;
                __rtnStatus = _data.wRtnStatus;

                if (_data.wRtnStatus != "OK") {
                    goto skipCheckHandle;
                }

                if (LoginInfo.wIsOverseaLocation == "Y") {
                    wGlobalPointFxRate = (double)_data.wGlobalPointFxRateToLocal;
                }
                else {
                    wGlobalPointFxRate = 1;
                }
                string _sRtnStatusDesc = _data.wRtnSettleTran;
                // Show Instant Settle Information
                if (_sRtnStatusDesc == "EARLY PAID") {
                    _sRtnStatusDesc = "(" + Lang.txtEarlyInstant + ")";
                }
                else
                    _sRtnStatusDesc = "";
                //
                string __yearmth = _data.wYearMth;

skipCheckHandle:
                if (_data.wRtnStatus != "OK") {
                    if (_data.wRtnStatus.Trim() == "Missing Exchange Rate of Currency") {
                        ShowMessage(DialogType.Information, Lang.txtNoSettingWithCurrency);
                    }
                    else {
                        ShowMessage(DialogType.Information, _data.wRtnStatus);
                    }
                    Set_CommandEnable(CommandLst.PreviewCommand, false);
                }
            }

            Is_RollingInfo_Busy = false;

            if (__HaveProgram) {
                if (MessageBox.Show(Lang.msg_ToProgramExchange, Lang.msgAskConfirm, MessageBoxButton.YesNo) == MessageBoxResult.Yes) {
                    CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.ProgramManagementCefView", ViewModelCode.SUNERP_PROGRAMMANAGEMENT, new ModelBase() { });
                }
            }
        }

        private async void LoadSettleInstantInfo() {
            Is_CardInfo_Busy = true;

            GetSettleInstantCardSetLst_ByAgentRt pCRt = new GetSettleInstantCardSetLst_ByAgentRt() {
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                pLocationGrp = LoginInfo.wCompLocationGrp,
                pSettleType = "",
            };

            __curYearMth = YearMonthVM.YearMth;
            var cRp = await _repository.GetSettleInstantCardSetLst_ByAgent(pCRt);
            if (cRp.wLst != null && cRp.wLst.Count() > 0) {
                InstantCommCard = cRp.wLst.Where(c => c.wType == "INST_CARD").FirstOrDefault();
                EasyBetInstantCard = cRp.wLst.Where(c => c.wType == "EASYBET_CARD").FirstOrDefault();
                InstantExpCard = cRp.wLst.Where(c => c.wType == "EXP_CARD2").FirstOrDefault();
                AgentBPlayVM.wAgentCodeIn = cRp.wLst.Where(c => c.wType == "BPLAY_CARD").FirstOrDefault().wInstantCodeIn;
                InstantBFExpCard = cRp.wLst.Where(c => c.wType == "BFEXP_CARD").FirstOrDefault();

                IsEnableMthSettle = cRp.wLst.Where(c => c.wType == "MTH_INSTANT").Select(s => s.wValue).FirstOrDefault() == "Y" ? true : false;
                IsMonSettle = IsEnableMthSettle;
                _isAgentHavePoint = cRp.wLst.Where(c => c.wType == "HAVE_POINT").Select(s => s.wValue).FirstOrDefault() == "Y" ? true : false;
                IsEnableHavePoint = _isAgentHavePoint;
                IsHavePoint = _isAgentHavePoint;
                //IsEnableHavePoint = false;
                __HaveProgram = cRp.wLst.Where(c => c.wType == "HAVE_PROGRAM").Select(s => s.wValue).FirstOrDefault() == "Y" ? true : false;

                if (cRp.wLst.Where(c => c.wType == "INST_CARD" && c.wLevel > 0).Count() > 0)
                    AgentVM.wAgentCodeIn = cRp.wLst.Where(c => c.wType == "INST_CARD" && c.wLevel > 0).FirstOrDefault().wInstantCodeIn;

                LoadSettleInstantRollingInfo();
            }

            Is_CardInfo_Busy = false;
        }

        private void LoadCurrFxRate() {
            if (UcMthEndFxRateVM == null) {
                UcMthEndFxRateVM = new UcMthEndFxRateViewModel() {
                    wType = MthEndFxRateType.INSTANT_SETTLE.ToString(),
                    wCurrCode = "",
                    HideColumns = "2,4",
                    ListViewHeight = 200,
                    VisYearMth = Visibility.Collapsed,
                    VisComboCurrency = Visibility.Collapsed,
                    VisSeachBtn = Visibility.Collapsed
                };
            }
            UcMthEndFxRateVM.IsEnableEdit = false;
            UcMthEndFxRateVM.wYear = YearMonthVM.YearMth.Substring(0, 4);
            UcMthEndFxRateVM.wMonth = YearMonthVM.YearMth.Substring(4, 2);
            UcMthEndFxRateVM.SearchCmd();
        }

        private void ChangeIsMonSettle(string param) {
            if (__IsSysEnableMonSettle) {
                if (param == "Y") {
                    HideColumns = "14,16,18,20,22";
                    IsEnableHavePoint = _isAgentHavePoint;
                }
                else {
                    IsHavePoint = false;
                    HideColumns = "9,10,11,15,17,19,14,16,18,20,22";
                    IsEnableHavePoint = false;
                }

                LoadSettleInstantRollingInfo();
            }
            else {
                IsHavePoint = false;
                IsEnableHavePoint = false;
            }
        }

        private void ChangeIsHavePoint(string param) {
            if (__IsSysEnableMonSettle) {
                if (param == "Y") {
                    HideColumns = "";
                }
                else {
                    HideColumns = "14,16,18,20,22";
                }
            }
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                }
                else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            }
            catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            }
            catch (Exception ex) {
                throw ex;
            }
        }

        public string SerializeCurrListXML() {
            List<eCurrLst> _pLst = new List<eCurrLst>();
            DataList<Base.BaseService.GetMthEndFxRateResult> _Lst = UcMthEndFxRateVM.MthEndFxRateLst;
            foreach (Base.BaseService.GetMthEndFxRateResult _data in _Lst) {
                _pLst.Add(new eCurrLst() {
                    wTableType = "",
                    wCurr = _data.wCurrCode,
                    wFxRate = _data.wFxRate,
                    wFxRateDivide = _data.wFxRateDivide,
                    wFxRateDaily = _data.wFxRateDaily,//OP#17554 即出管理->[UI] 加入結算貨幣(公司匯率)
                    wFxRateDivideDaily = _data.wFxRateDivideDaily,
                    wToCurr = _data.wToCurrCode
                });
            }

            XmlAttributeOverrides or = new XmlAttributeOverrides();
            or.Add(typeof(eCurrLst), new XmlAttributes {
                XmlType = new XmlTypeAttribute("Curr")
            });

            XmlSerializer _s = new XmlSerializer(typeof(List<eCurrLst>), or, Type.EmptyTypes, new XmlRootAttribute("CurrList"), "");
            XmlSerializerNamespaces ns = new XmlSerializerNamespaces();

            //Add an empty namespace and empty value
            ns.Add("", "");
            StringWriter stringWriter = new StringWriter();
            _s.Serialize(stringWriter, _pLst, ns);
            string serializedXML = stringWriter.ToString();
            serializedXML = serializedXML.Replace("<?xml version=\"1.0\" encoding=\"utf-16\"?>", "");
            return serializedXML;
        }

        public string SerializeObj_CompCurrencyLstXML() {
            List<SettleCommRateLstV3> _pLst = new List<SettleCommRateLstV3>();
            foreach (var _data in SettleInstantInfoLst) {
                if (_data.wConfirm) {
                    _pLst.Add(new SettleCommRateLstV3() {
                        wShowType = _data.wShowType_Display,
                        wCompNo = (int)_data.wCompNo,
                        wChipCode = _data.wChipCode,
                        wPlayType = _data.wPlayType,
                        wCurrCode = _data.wCurrCode,
                        wCommRate_C = _data.wCommRate_C,
                        wCommRate_S = IsEnableMthSettle ? _data.wCommRate_S : 0,
                        wCommRate_CI = IsEnableMthSettle ? _data.wCommRate_CI : 0,
                        wCommRate_I = IsEnableMthSettle ? _data.wCommRate_I : 0,
                        wCommRate_MI = _data.wCommRate_MI,
                        wDrinkRate_C = __IsEnableHavePoint ? _data.wDrinkRate_C : 0,
                        wDrinkRate_S = __IsEnableHavePoint ? _data.wDrinkRate_S : 0,
                        wDrinkRate_I = __IsEnableHavePoint ? _data.wDrinkRate_I : 0,
                        wDrinkRate_CI = __IsEnableHavePoint ? _data.wDrinkRate_CI : 0,
                        wDrinkRate_MI = __IsEnableHavePoint ? _data.wDrinkRate_MI : 0,
                        wSettleCurrCode = _data.wSettleCurrCode, //OP#17554 即出管理->[UI] 加入結算貨幣(公司匯率)
                        wRefNo = _data.wRefNo
                    });
                }
            }

            XmlAttributeOverrides or = new XmlAttributeOverrides();
            or.Add(typeof(SettleCommRateLstV3), new XmlAttributes {
                XmlType = new XmlTypeAttribute("CommSet")
            });

            XmlSerializer _s = new XmlSerializer(typeof(List<SettleCommRateLstV3>), or, Type.EmptyTypes, new XmlRootAttribute("CommSetLst"), "");
            XmlSerializerNamespaces ns = new XmlSerializerNamespaces();

            //Add an empty namespace and empty value
            ns.Add("", "");
            StringWriter stringWriter = new StringWriter();
            _s.Serialize(stringWriter, _pLst, ns);
            string serializedXML = stringWriter.ToString();
            serializedXML = serializedXML.Replace("<?xml version=\"1.0\" encoding=\"utf-16\"?>", "");
            return serializedXML;
        }

        private async void ProcessAction() {
            string _instantCardCodeIn = AgentVM.wAgentCodeIn ?? string.Empty;
            string _instantCardCodeInBPlay = AgentBPlayVM.wAgentCodeIn ?? string.Empty;
            if (_instantCardCodeIn != "") {
                if (_instantCardCodeIn == InstantBFExpCard.wInstantCodeIn || _instantCardCodeIn == InstantExpCard.wInstantCodeIn) {
                    MessageBox.Show(Lang.txtInstantCommCard + Lang.txtError);
                    return;
                }
            }
            else if ((base.UpdateUserRid ?? 0) == 0) {
                MessageBox.Show(Lang.global_msgEmptyUsr);
                return;
            }

            IsBusy = true;

            string _shareExp = "0";
            string _nonshareExp = "0";
            int _deductExpOpt = 3;
            decimal? _totRolling = 0;
            decimal? _shareExpAmt = 0;
            decimal? _nonshareExpAmt = 0;
            decimal? _totRollingBPlay = 0;

            __updByUserRid = base.UpdateUserRid ?? 0;
            if (__customerRid == 0) {
                var _sStatus = await SetUpdateCustomerForSettleTranInstant();
            }

            if (SettleInstantInfoLst != null && SettleInstantInfoLst.Count > 0) {
                foreach (var e in SettleInstantInfoLst) {
                    if (e.wConfirm) {
                        _totRolling += e.w_TotalRoll;
                    }
                }

                if (__minRolling > _totRolling || _totRolling <= 0) {
                    IsBusy = false;
                    ShowMessage(DialogType.Information, Lang.txtRollingTotal + Lang.msgErrNotSufficient);
                    return;
                }

                _deductExpOpt = Convert.ToInt16(DeductExpenseOpt);

                if (UcCustomerVM.wCustomerRID != null) {
                    __customerRid = UcCustomerVM.wCustomerRID ?? 0;
                }

                if (__customerRid == 0) {
                    ShowMessage(DialogType.Error, Lang.global_txtCustomerGroup_ST + " - " + Lang.global_msgInfoNotFound);
                    IsBusy = false;
                    return;
                }
                else if ((_shareExp == "0" && _shareExpAmt > 0) || (_nonshareExp == "0" && _nonshareExpAmt > 0)) {
                    if (MessageBox.Show(Lang.txtConfirmNotDeductExpense + "?", "", MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                        IsBusy = false;
                        return;
                    }
                }

                SetSettleInstantInfo(
                    LoginInfo.wCompNo,
                    LoginInfo.wCageCodeIn,
                    LoginInfo.wInputDate,
                    LoginInfo.wInputShift,
                    __curYearMth,
                    UcAgentVM.wAgentCodeIn,
                    LoginInfo.wLineGrp,
                    "D",
                    "Y",
                    "",
                    "",
                    base.UpdateUserRid ?? 0,
                    _deductExpOpt,
                    _instantCardCodeIn,
                    LoginInfo.wCompLocationGrp,
                    Convert.ToDecimal(wGlobalPointFxRate),
                    __customerRid,
                    base.UpdateAuthRid ?? 0,
                    LoginInfo.wCounter,
                    wRemark,
                    IsMonSettle ? "MI" : "I",
                    IsHavePoint ? "Y" : "N",
                    SerializeCurrListXML(),
                    SerializeObj_CompCurrencyLstXML(),
                    SettleInstantInfoLst.FirstOrDefault().wGuid
                    );
            }
            else {
                IsBusy = false;
                ShowMessage(DialogType.Information, Lang.txtError + " - Expected");
                return;
            }
        }

        private async void SetSettleInstantInfo(
            int? pCompNo,
            string pCageCodeIn,
            DateTime? pDate,
            string pShift,
            string pYearMth,
            string pAgentCodeIn,
            string pLineGrp,
            string pShowType,
            string pCreateRec,
            string pMode,
            string pSettleTranNo,
            long? pUpdBy,
            int pDeductExpOpt,
            string pInstantCardCodeIn,
            string pLocationGrp,
            decimal pGlobalPointFxRate,
            long? pCustomerRid,
            long? pAuthBy,
            string pCounter,
            string pRemark,
            string pSettleType,
            string pHavePoint,
            string pCurrLst,
            string pCommLst,
            string pGuid
            ) {
            var pRt = new SetSettleInstantV3Rt() {
                pCompNo = pCompNo,
                pCageCodeIn = pCageCodeIn,
                pDate = pDate,
                pShift = pShift,
                pYearMth = pYearMth,
                pAgentCodeIn = pAgentCodeIn,
                pLineGrp = pLineGrp,
                pShowType = pShowType,
                pCreateRec = pCreateRec,
                pMode = pMode,
                pSettleTranNo = pSettleTranNo,
                pUpdBy = pUpdBy,
                pDeductExpOpt = pDeductExpOpt,
                pInstantCardCodeIn = pInstantCardCodeIn,
                pLocationGrp = pLocationGrp,
                pGlobalPointFxRate = pGlobalPointFxRate,
                pCustomerRid = pCustomerRid,
                pAuthBy = pAuthBy,
                pCounter = pCounter,
                pRemark = pRemark,
                pSettleType = pSettleType,
                pHavePoint = pHavePoint,
                pCurrLst = pCurrLst,
                pCommLst = pCommLst,
                pGuid = pGuid,
            };
            var rp = await _repository.SetSettleInstantV3(pRt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.cbConfirmSettleTran + Lang.msgErrFail + ":" + rp.msg);
                IsBusy = false;
            }
            else {
                if (rp.wLst.Count() > 0) {
                    if (rp.wLst.FirstOrDefault().wRtnStatus == "OK") {
                        string _SettleTranNo = rp.wLst.FirstOrDefault().wRtnSettleTran;

                        //send sms
                        GetSettleTranInstantBySettleTranNo(_SettleTranNo, pYearMth, pUpdBy);
                        IsBusy = false;
                        Run_CloseCommand(true);
                    }
                    else {
                        if (rp.wLst.FirstOrDefault().wRtnStatus.Contains("NO COMMISSION"))
                            ShowMessage(DialogType.Error, Lang.txtError + ":" + Lang.txtCommNotEnoughPaidExpense);
                        else if (string.IsNullOrEmpty(rp.wLst.FirstOrDefault().wRtnStatus))
                            ShowMessage(DialogType.Error, Lang.txtError + ": (Unexptected) No Error Message Return");
                        else
                            ShowMessage(DialogType.Information, rp.wLst.FirstOrDefault().wRtnStatus);

                        IsBusy = false;
                    }
                }
                else {
                    IsBusy = false;
                    ShowMessage(DialogType.Error, Lang.txtError);
                }
            }
        }

        private async void GetSettleTranInstantBySettleTranNo(string pSettleTranNo, string pYearMth, long? pUpdBy) {
            var pRt = new GetSettleTranInstantBySettleTranNoRt() {
                pSettleTranNo = pSettleTranNo
            };

            //SendTransferSMS(pSettleTranNo);

            var rp = await _repository.GetSettleTranInstantBySettleTranNo(pRt);
            var s = new RollsMary.Base.Model.SMSPreviewModel();

            List<object> _smsResultList = new List<object>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.pSettleTranNo = pSettleTranNo;
            _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            //支出即出佣SMS
            _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.pSettleTranNo = pSettleTranNo;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO;
            smsModelList.Add(_smsModel);

            BaseSetSMS(smsModelList);

            IsBusy = false;

            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;
            string _strExtend;
            string strReportName;
            _strExtend = "";
            strReportName = "rSettleTranInstantV3";

            _strExtend = string.Format("pReport={0}&pYearMth={1}&pLineGrp={2}&pSettleTranNo={3}&pLocationGrp={4}&pUpdBy={5}&pIsConfirm=Y&pLangCode={6}",
                                     strReportName, pYearMth, LoginInfo.wLineGrp, pSettleTranNo, LoginInfo.wCompLocationGrp, pUpdBy, LoginInfo.wPrintoutLang);
            Call_ActiveReport(_strExtend, base.FunctionCd);

            Run_SearchCommand();
        }

        private async Task<int> SetUpdateCustomerForSettleTranInstant() {
            int _rtn = 0;
            var pRt = new SetUpdateCustomerForSettleTranInstantRt() {
                wCustomerCName = (!string.IsNullOrEmpty(UcCustomerVM.wCustCName)) ? UcCustomerVM.wCustCName : UcAgentVM.wAgentCName,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wCompNo = LoginInfo.wCompNo,
                wIDNo = string.Empty,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8)
            };
            var rp = await _repository.SetUpdateCustomerForSettleTranInstant(pRt);
            if (rp.msg == "OK") {
                __customerRid = rp.wNewRow;
            }
            _rtn = 1;
            return _rtn;
        }

        private async void SendTransferSMS(string pSettleTranNo) {
            var pRt = new GetSettleInstant_ChipTranGuidRt() {
                pSettleTranNo = pSettleTranNo
            };
            var rp = await _repository.GetSettleInstant_ChipTranGuid(pRt);
            List<GetSettleInstant_ChipTranGuidResult> _GuidList = rp.wLst.ToList();

            foreach (GetSettleInstant_ChipTranGuidResult GuidData in _GuidList) {
                SendExchangeSMS(GuidData.wGuid, "SettleInstant");
            }
        }

        private void OnCheckAllCommand() {
            if (SettleInstantInfoModel != null) {
                foreach (var e in SettleInstantInfoModel) {
                    if (e.w_TotalRoll > 0 && e.wRtnStatus == "OK") {
                        e.wConfirm = true;
                    }
                }

                this.UpdateInstantInfo();
            }
        }
        private void OnUnCheckAllCommand() {
            if (SettleInstantInfoModel != null) {
                foreach (var e in SettleInstantInfoModel) {
                    if (e.w_TotalRoll > 0 && e.wRtnStatus == "OK") {
                        e.wConfirm = false;
                    }
                }

                this.UpdateInstantInfo();
            }
        }

        private ObservableCollection<InstantRollingModelV2> SetInstantRollingModel(List<GetSettleInstantRollingV3Result> pRollingLst) {

            var _rollingQuery = from item in pRollingLst
                                group item by new {
                                    item.wAgentCodeIn,
                                    item.wCompCName,
                                    item.wCompNo,
                                    item.wShowType_Display,
                                    item.wCurrCode,
                                    item.wSettleCurrCode,
                                    item.wChipCode,
                                    item.wPlayType,
                                    item.wPlayTypeDesc,
                                    item.wCommRate_C,
                                    item.wCommRate_S,
                                    item.wCommRate_I,
                                    item.wCommRate_CI,
                                    item.wCommRate_MI,
                                    item.wDrinkRate_C,
                                    item.wDrinkRate_S,
                                    item.wDrinkRate_I,
                                    item.wDrinkRate_CI,
                                    item.wDrinkRate_MI,
                                    item.wRtnStatus
                                } into x
                                select new InstantRollingModelV2 {
                                    wCompCName = x.Key.wCompCName,
                                    wCompNo = x.Key.wCompNo,
                                    wShowType_Display = x.Key.wShowType_Display,
                                    wCurrCode = x.Key.wCurrCode,
                                    wSettleCurrCode = x.Key.wSettleCurrCode,
                                    wChipCode = x.Key.wChipCode,
                                    wPlayType = x.Key.wPlayType,
                                    wPlayTypeDesc = x.Key.wPlayTypeDesc,
                                    w_TotalRoll = x.Sum(q => q.w_TotalRoll),
                                    wC_Roll = x.Sum(q => q.wC_Roll),
                                    wS_Roll = x.Sum(q => q.wS_Roll),
                                    wI_Roll = x.Sum(q => q.wI_Roll),
                                    wCI_Roll = x.Sum(q => q.wCI_Roll),
                                    wMI_Roll = x.Sum(q => q.wMI_Roll),
                                    wCommRate_C = x.Key.wCommRate_C,
                                    wCommRate_S = x.Key.wCommRate_S,
                                    wCommRate_I = x.Key.wCommRate_I,
                                    wCommRate_CI = x.Key.wCommRate_CI,
                                    wCommRate_MI = x.Key.wCommRate_MI,
                                    wDrinkRate_C = x.Key.wDrinkRate_C,
                                    wDrinkRate_S = x.Key.wDrinkRate_S,
                                    wDrinkRate_I = x.Key.wDrinkRate_I,
                                    wDrinkRate_CI = x.Key.wDrinkRate_CI,
                                    wDrinkRate_MI = x.Key.wDrinkRate_MI,
                                    wRefNoLst = x.Select(s => s.wRefNo).ToList(),
                                    wRtnStatus = x.Key.wRtnStatus
                                };

            return new ObservableCollection<InstantRollingModelV2>(_rollingQuery);
        }

        private void UpdateInstantInfo() {
            //SettleInstantInfoLst
            foreach (InstantRollingModelV2 _model in SettleInstantInfoModel) {

                List<GetSettleInstantRollingV3Result> results = (from p in SettleInstantInfoLst
                                                                 where p.wCompNo == _model.wCompNo
                                                                 && p.wShowType_Display == _model.wShowType_Display
                                                                 && p.wCurrCode == _model.wCurrCode
                                                                 && p.wSettleCurrCode == _model.wSettleCurrCode
                                                                 && p.wChipCode == _model.wChipCode
                                                                 && p.wPlayType == _model.wPlayType
                                                                 && (_model.wRefNoLst == null || _model.wRefNoLst.Contains(p.wRefNo))

                                                                 select p).ToList();

                foreach (GetSettleInstantRollingV3Result _rolling in results) {
                    _rolling.wConfirm = _model.wConfirm;

                    _rolling.wCommRate_C = _model.wCommRate_C;
                    _rolling.wCommRate_S = _model.wCommRate_S;
                    _rolling.wCommRate_I = _model.wCommRate_I;
                    _rolling.wCommRate_CI = _model.wCommRate_CI;
                    _rolling.wCommRate_MI = _model.wCommRate_MI;

                    _rolling.wDrinkRate_C = _model.wDrinkRate_C;
                    _rolling.wDrinkRate_S = _model.wDrinkRate_S;
                    _rolling.wDrinkRate_I = _model.wDrinkRate_I;
                    _rolling.wDrinkRate_CI = _model.wDrinkRate_CI;
                    _rolling.wDrinkRate_MI = _model.wDrinkRate_MI;
                }

            }
        }
        #endregion
    }
}
