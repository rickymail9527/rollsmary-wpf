using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    //頁面沒有被引用
    public class CapitalDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        #region private properties
        private IMarkerRepository __repository;
        private string __prevOperateRefNo = "";
        private string __prevBPlayRefNo = "";
        private string __prevFBPlayRefNo = "";
        private string __prevBPlayRemark = "";
        private string __prevForeignTourNo = "";

        private Decimal __prevHoldAmt = 0;
        private string __pUpdByActionCode = "";
        private string __pDepositor = "";
        private Int64 __pCustomerRid = 0;
        private bool __pBPlayCloseCheck = false;
        private bool __isTelb = false;
        private bool __isRefNoAutoGen;
        private string __CurrCode = LoginInfo.wCurrCode;
        #endregion private properties

        //Constructor
        public CapitalDtlViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CAPITALDTL;
            //@@ModuleTitle = Lang.typeCAPITALDTL_Core;

            base.TitleName = Lang.typeCAPITALDTL_Core;
            base.Set_ViewModel();
        }

        //TODO: from marker->creditdtl: Param.HelpKey is "M"
        public override void Preload() {

            var key = ' ';
            if (ParamIn.bData is GetCapitalTranResult) {
                CapitalTranData = ParamIn.bData as GetCapitalTranResult;
                key = CapitalTranData.wType;
            }

            if (LoginInfo.wLineGrp == "") {
                MonthRateEnabled = false;
            }
            //this.tbHeader.Text = (Param.HelpKey == "M") ? Lang.eCapitalTranMDtl : Lang.eCapitalTranHDtl;
            //this.Name = (Param.HelpKey == "M") ? "ePopupECapitalTranM" : "ePopupECapitalTranH";

            //if (Param.HelpKey != "M") {
            //    this.txtIssuseInterestDate.Visibility = Visibility.Collapsed;
            //    this.numDayIssueInterest.Visibility = Visibility.Collapsed;
            //    this.txtMonthRate.Visibility = Visibility.Collapsed;
            //    this.numMonthRate.Visibility = Visibility.Collapsed;
            //}

            //if (Param.HelpKey == "M")
            //    __SmsTemplateType = AcsSMSTemplateType.SMS_CAPITAL_M;
            //else if (Param.HelpKey == "H")
            //    __SmsTemplateType = AcsSMSTemplateType.SMS_CAPITAL_H;

            switch (PageActionType) {
                case ActionType.INSERT:
                    CapitalTranData = new GetCapitalTranResult() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                        wShift = LoginInfo.wInputShift[0],
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wOrgDate = DateTime.UtcNow.AddHours(8),
                        wTranType = "CS",
                        wAgentCodeIn = "",
                        wChipCode = "HKD",
                        wAmount = __prevHoldAmt,
                        wAmountHKD = 0,
                        wAmount_ToNewHKD = 0,
                        wAmount_ToNew = 0,
                        wType = key,
                        wTotSetAmtHKD = 0,
                        wTotSetAmt = 0,
                        wGrpTotAmt = 0,
                        wPrtPage = 0,
                        wPrtRow = 0,
                        wIsInternal = 'N',
                        wIsInterest = 'N',
                        wInterestYearMth = "N",
                        wStatus = 'O',
                        wRemark = __prevBPlayRemark,
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                        wRefNo = "",
                        wDepositor = "",
                        wDayIssueInterest = (Int16)DateTime.UtcNow.AddHours(8).Day,
                        wCustomerRowID = __pCustomerRid,
                        wIsIncludeCredit = 'Y',
                        wRate = 1,
                        wCurrCode = __CurrCode,
                        //wFxRate = ucAmount.ReSetFxRateForNewRecord(__CurrCode),
                        wBPlayRefNo = __prevBPlayRefNo,
                        wFBPlayRefNo = __prevFBPlayRefNo
                    };
                    UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    UcAmoutVM.IsEnabledwCurrCode = true;
                    UcAmoutVM.IsReadOnlywAmount = false;
                    __prevOperateRefNo = "";
                    break;
                case ActionType.EDIT:

                    if (CapitalTranData != null && !String.IsNullOrEmpty(CapitalTranData.wAgentCode)) {
                        UcAgentCodeVM.wAgentCode = CapitalTranData.wAgentCode;
                        UcAgentCodeVM.GetAgentCommand.Execute(null);
                        //UcCustomerListVM.wAgentCodeIn = CapitalTranData.wAgentCodeIn;//auto get
                        //UcCustomerListVM.GetCustomerCommand.Execute(null);
                        UcCompanyVM.wCompNo = CapitalTranData.wCompNo;
                        LoadCapitalTranReturn(CapitalTranData.wRefNo);
                        UcAmoutVM.IsEnabledwCurrCode = false;
                        UcAmoutVM.IsReadOnlywAmount = true;
                        WithdrawVibility = CapitalTranData.wTotalPendingAmount > 0 ? Visibility.Visible : Visibility.Collapsed;
                        __prevOperateRefNo = CapitalTranData.wOperateRefNo;
                        __prevFBPlayRefNo = CapitalTranData.wFBPlayRefNo;
                        __prevBPlayRefNo = CapitalTranData.wBPlayRefNo;
                    }
                    break;
                default:
                    break;
            }
            OperateRefNoVibility = CapitalTranData.wType == 'H' ? Visibility.Visible : Visibility.Collapsed;
            if (__prevBPlayRefNo != "") {
                OperateRefNoVibility = Visibility.Visible;
            }
            IsNew = PageActionType.HasFlag(ActionType.INSERT);

            if (CapitalTranData.wType == 'M')
                __isRefNoAutoGen = SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_CAPITALM_REFNO") == "Y";
            else if (CapitalTranData.wType == 'H')
                __isRefNoAutoGen = SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_CAPITALH_REFNO") == "Y";

            UcAmoutVM.wFxRate = CapitalTranData.wFxRate ?? 0;
            UcAmoutVM.wAmount = CapitalTranData.wAmount;
            UcAmoutVM.wAmountHKD = CapitalTranData.wAmountHKD ?? 0;
            //if (Param.Action == AcsPageAction.New) {
            //    tbRefNo.IsReadOnly = __isRefNoAutoGen;
            //}
            UcCustomerVM.wIsEnabled = IsNew;
            UcCustomerVM.wAgentCodeIn = CapitalTranData.wAgentCodeIn;
            UcCustomerVM.wCustCName = CapitalTranData.wDepositor;
            
            base.Preload();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetCapitalTranResult>(pListView);
        }

        #region Data Binding
        private UcCustomerViewModel __UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__UcCustomerVM == null) {
                    __UcCustomerVM = new UcCustomerViewModel();
                }
                return __UcCustomerVM;
            }
        }

        private UcCompanyViewModel __ucCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (__ucCompanyVM == null) {
                    __ucCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    __ucCompanyVM.IsShowDropDownComp = true;
                    __ucCompanyVM.IsShowAllCompany = true;
                    __ucCompanyVM.IsShowLocation = false;
                    __ucCompanyVM.IsShowCage = false;
                    __ucCompanyVM.IsShowCurrCode = false;
                }
                return __ucCompanyVM;
            }
        }

        private UcAgentViewModel __ucAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (__ucAgentCodeVM == null) {
                    __ucAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentCodeVM.PropertyChanged += __ucAgentCodeVM_PropertyChanged;
                }
                return __ucAgentCodeVM;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 5;
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private UcCustomerLstViewModel __UcCustomerListVM;
        public UcCustomerLstViewModel UcCustomerListVM {
            get {
                if (__UcCustomerListVM == null) {
                    __UcCustomerListVM = new UcCustomerLstViewModel();
                    __UcCustomerListVM.PropertyChanged += __UcCustomerListVM_PropertyChanged;
                }
                return __UcCustomerListVM;
            }
        }


        private UcPhotoViewModel __UcPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                if (__UcPhotoVM == null) {
                    __UcPhotoVM = new UcPhotoViewModel("", FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), true);
                    __UcPhotoVM.borderThickness = 0;
                }
                return __UcPhotoVM;
            }
        }

        private UcAmountViewModel _ucAmoutVM;
        public UcAmountViewModel UcAmoutVM {
            get {
                if (_ucAmoutVM == null) {
                    _ucAmoutVM = new UcAmountViewModel() ;
                    _ucAmoutVM.IsTenk = true;
                    _ucAmoutVM.wTxtFxRate = Lang.wCurrRate;
                    _ucAmoutVM.wTxtAmount = Lang.wCashChip;
                    _ucAmoutVM.wTxtAmountHKD = Lang.wCashChipHKD;
                }
                return _ucAmoutVM;
            }
        }

        private GetCapitalTranResult __CapitalTranData;
        public GetCapitalTranResult CapitalTranData { get { return __CapitalTranData; } set { Set(() => CapitalTranData, ref __CapitalTranData, value); } }

        private ObservableCollection<GetCapitalTranResult> __CapitalTranReturnList;
        public ObservableCollection<GetCapitalTranResult> CapitalTranReturnList {
            get { return __CapitalTranReturnList; }
            set { Set(() => CapitalTranReturnList, ref __CapitalTranReturnList, value); }
        }

        private bool __isNew;
        public bool IsNew { get { return __isNew; } set { Set(() => IsNew, ref __isNew, value); } }
        //btnWithdraw
        private Visibility __WithdrawVibility = Visibility.Collapsed;
        public Visibility WithdrawVibility { get { return __WithdrawVibility; } set { Set(() => WithdrawVibility, ref __WithdrawVibility, value); } }
        //numMonthRate
        private bool __MonthRateEnabled = true;
        public bool MonthRateEnabled { get { return __MonthRateEnabled; } set { Set(() => MonthRateEnabled, ref __MonthRateEnabled, value); } }
        //spOperateRefNo
        private Visibility __OperateRefNoVibility = Visibility.Collapsed;
        public Visibility OperateRefNoVibility { get { return __OperateRefNoVibility; } set { Set(() => OperateRefNoVibility, ref __OperateRefNoVibility, value); } }
        #endregion

        #region ICommand
        private RelayCommand<string> __RefNo_LostFocusCommand;
        public RelayCommand<string> RefNo_LostFocusCommand {
            get {
                if (__RefNo_LostFocusCommand == null) {
                    __RefNo_LostFocusCommand = new RelayCommand<string>((obj) => RefNo_LostFocus(obj));
                }
                return __RefNo_LostFocusCommand;
            }
        }

        private RelayCommand<string> __Depositor_LostFocusCommand;
        public RelayCommand<string> Depositor_LostFocusCommand {
            get {
                if (__Depositor_LostFocusCommand == null) {
                    __Depositor_LostFocusCommand = new RelayCommand<string>((obj) => Depositor_LostFocus(obj));
                }
                return __Depositor_LostFocusCommand;
            }
        }

        private RelayCommand<string> __OperateRefNo_LostFocusCommand;
        public RelayCommand<string> OperateRefNo_LostFocusCommand {
            get {
                if (__OperateRefNo_LostFocusCommand == null) {
                    __OperateRefNo_LostFocusCommand = new RelayCommand<string>((obj) => OperateRefNo_LostFocus(obj));
                }
                return __OperateRefNo_LostFocusCommand;
            }
        }

        private RelayCommand<string> __ForeignTourNo_LostFocusCommand;
        public RelayCommand<string> ForeignTourNo_LostFocusCommand {
            get {
                if (__ForeignTourNo_LostFocusCommand == null) {
                    __ForeignTourNo_LostFocusCommand = new RelayCommand<string>((obj) => ForeignTourNo_LostFocus(obj));
                }
                return __ForeignTourNo_LostFocusCommand;
            }
        }

        private RelayCommand<string> __BPlayRefNo_LostFocusCommand;
        public RelayCommand<string> BPlayRefNo_LostFocusCommand {
            get {
                if (__BPlayRefNo_LostFocusCommand == null) {
                    __BPlayRefNo_LostFocusCommand = new RelayCommand<string>((obj) => BPlayRefNo_LostFocus(obj));
                }
                return __BPlayRefNo_LostFocusCommand;
            }
        }

        private RelayCommand<GetCapitalTranResult> __WithDrawCommand;
        public RelayCommand<GetCapitalTranResult> WithDrawCommand {
            get {
                if (__WithDrawCommand == null) {
                    __WithDrawCommand = new RelayCommand<GetCapitalTranResult>((pRecord) => WithDraw(pRecord));
                }
                return __WithDrawCommand;
            }
        }


        #endregion

        #region Function
        private void WithDraw(GetCapitalTranResult pRecord) {

            CreatePopup(typeof(CapitalTranWithdrawView), ViewModelCode.CAPITALTRANWITHDRAW, new ModelBase() { bData = pRecord, bActionType = ActionType.INSERT }, true, ActionType.INSERT);

        }

        private async void OperateRefNo_LostFocus(string refno) {
            if (CapitalTranData == null || String.IsNullOrWhiteSpace(refno)) return;
            CapitalTranData.wOperateRefNo = refno.ToUpper();
            if (CapitalTranData.wOperateRefNo != "" && __prevOperateRefNo != CapitalTranData.wOperateRefNo) {

                CheckBindingOperateRefNoResultCollectionRp _rp = await __repository.CheckBindingOperateRefNo(CapitalTranData.wOperateRefNo, "H");
                if (_rp.msg == "OK") {
                    string _bindRefNo = "";
                    if (_rp.wLst.Where(q => q.wAlreadyBind == "Y").Count() > 0) {
                        foreach (CheckBindingOperateRefNoResult _rec in _rp.wLst.Where(q => q.wAlreadyBind == "Y").ToList()) {
                            _bindRefNo += _rec.wRefNo + ", ";
                        }
                        ShowMessage(DialogType.Information, Lang.txtOperateNoAlreadyBind + ": " + _bindRefNo);
                    }
                    else {
                        if (_rp.wLst.Where(q => q.wAlreadyBind == "").Count() > 0) {
                            CheckBindingOperateRefNoResult _rec = _rp.wLst.Where(q => q.wAlreadyBind == "").OrderByDescending(q => q.wOpSeqNo).FirstOrDefault();
                            UcAgentCodeVM.wAgentCodeIn = _rec.wAgentCodeIn;
                            UcAgentCodeVM.GetAgentCommand.Execute(null);
                            UcAmoutVM.wAmount = CapitalTranData.wAmount = _rec.wOpCapitalHKD ?? 0;
                            __prevOperateRefNo = CapitalTranData.wOperateRefNo;
                        }
                        else {
                            CapitalTranData.wOperateRefNo = "";
                            ShowMessage(DialogType.Information, Lang.txtMsgCannotFind + Lang.txtOperateRefNo);
                        }
                    }
                }
                else {
                    ShowMessage(DialogType.Information, _rp.msg);
                }

                CapitalTranData.wOperateRefNo = CapitalTranData.wFBPlayRefNo = CapitalTranData.wBPlayRefNo = "";
                __prevForeignTourNo = __prevBPlayRefNo = __prevFBPlayRefNo = "";
            }
        }
        private async void ForeignTourNo_LostFocus(string refno) {
            if (CapitalTranData == null || String.IsNullOrWhiteSpace(refno)) return;
            CapitalTranData.wForeignTourNo = refno.ToUpper();
            if (CapitalTranData.wForeignTourNo != "" && __prevForeignTourNo != CapitalTranData.wForeignTourNo) {
                CheckBindingForeignTourNoResultCollectionRp _rp = await __repository.CheckBindingForeignTourNo(CapitalTranData.wForeignTourNo, "H");
                if (_rp.msg == "OK") {
                    string _bindRefNo = "";
                    if (_rp.wLst.Where(q => q.wAlreadyBind == "Y").Count() > 0) {
                        foreach (CheckBindingForeignTourNoResult _rec in _rp.wLst.Where(q => q.wAlreadyBind == "Y").ToList()) {
                            _bindRefNo += _rec.wRefNo + ", ";
                        }
                        ShowMessage(DialogType.Information, Lang.txtOperateNoAlreadyBind + ": " + _bindRefNo);
                    }
                    else {
                        if (_rp.wLst.Where(q => q.wAlreadyBind == "").Count() > 0) {
                            CheckBindingForeignTourNoResult _rec = _rp.wLst.Where(q => q.wAlreadyBind == "").OrderByDescending(q => q.wFoSeqNo).FirstOrDefault();
                            UcAgentCodeVM.wAgentCodeIn = _rec.wAgentCodeIn;
                            UcAgentCodeVM.GetAgentCommand.Execute(null);
                            UcAmoutVM.wAmount = CapitalTranData.wAmount = _rec.wFoCapitalHKD ?? 0;
                            __prevForeignTourNo = CapitalTranData.wForeignTourNo;
                        }
                        else {
                            CapitalTranData.wForeignTourNo = "";
                            ShowMessage(DialogType.Information, Lang.txtMsgCannotFind + Lang.txtForeignTourNo);
                        }
                    }
                }
                else {
                    ShowMessage(DialogType.Information, _rp.msg);
                }

                CapitalTranData.wOperateRefNo = CapitalTranData.wFBPlayRefNo = CapitalTranData.wBPlayRefNo = "";
                __prevForeignTourNo = __prevBPlayRefNo = __prevFBPlayRefNo = "";
            }
        }
        private async void BPlayRefNo_LostFocus(string refno) {
            if (CapitalTranData == null || String.IsNullOrWhiteSpace(refno)) return;
            CapitalTranData.wBPlayRefNo = refno.ToUpper();
            if (CapitalTranData.wBPlayRefNo != "" && __prevBPlayRefNo != CapitalTranData.wBPlayRefNo) {
                CheckBindingBPlayRefNoResultCollectionRp _rp = await __repository.CheckBindingBPlayRefNo(CapitalTranData.wBPlayRefNo, "H");
                if (_rp.msg == "OK") {
                    string _bindRefNo = "";
                    if (_rp.wLst.Where(q => q.wAlreadyBind == "Y").Count() > 0) {
                        foreach (CheckBindingBPlayRefNoResult _rec in _rp.wLst.Where(q => q.wAlreadyBind == "Y").ToList()) {
                            _bindRefNo += _rec.wRefNo + ", ";
                        }
                        CapitalTranData.wBPlayRefNo = "";//Clean when Already Bind
                        ShowMessage(DialogType.Information, Lang.txtOperateNoAlreadyBind + ": " + _bindRefNo);
                    }
                    else {
                        if (_rp.wLst.Where(q => q.wAlreadyBind == "").Count() > 0) {
                            CheckBindingBPlayRefNoResult _rec = _rp.wLst.Where(q => q.wAlreadyBind == "").OrderByDescending(q => q.wBpSeqNo).FirstOrDefault();
                            UcAmoutVM.wAmount = CapitalTranData.wAmount = _rec.wBpCapitalHKD ?? 0;
                            __prevBPlayRefNo = CapitalTranData.wBPlayRefNo;
                        }
                        else {
                            CapitalTranData.wBPlayRefNo = "";
                            ShowMessage(DialogType.Information, Lang.txtMsgCannotFind + Lang.txtBPlayRefNo2);
                        }
                    }
                }
                else {
                    ShowMessage(DialogType.Information, _rp.msg);
                }

                CapitalTranData.wOperateRefNo = CapitalTranData.wFBPlayRefNo = CapitalTranData.wBPlayRefNo = "";
                __prevForeignTourNo = __prevBPlayRefNo = __prevFBPlayRefNo = "";
            }
        }

        private void Depositor_LostFocus(string depositor) {
            if (UcCustomerListVM != null && UcCustomerListVM.CustomerDataLst != null && UcCustomerListVM.CustomerDataLst.Count > 0) {
                var obj = UcCustomerListVM.CustomerDataLst.Where(x => x.wCustCName.ToUpper().Equals(depositor.ToUpper())).FirstOrDefault();
                if (obj != null) {
                    UcCustomerListVM.wCustSearchName = obj.wCustCName;
                    UcCustomerListVM.wCustCName = obj.wCustCName;
                }
            }
        }
        private async void RefNo_LostFocus(string refno) {
            try {
                if (CapitalTranData == null) return;
                IsBusy = true;

                GetCapitalTranWithSameRefNoRp _a = await __repository.GetCapitalTranWithSameRefNo(refno, CapitalTranData.RowID);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    ShowMessage(DialogType.Information, Lang.txtMsgInfoSameRefNo);
                    //AcsUtils.SetHelpMsg(MessageType.Warning, Lang.msgInfoSameRefNo, this);
                    CapitalTranData.wRefNo = "";
                }
            }
            finally {
                IsBusy = false;
            }
        }
        void __ucAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn" && UcAgentCodeVM.AgentData != null) {
                UcCustomerListVM.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                UcCustomerVM.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
            }
        }

        void __UcCustomerListVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wCustCName") {
                CapitalTranData.wDepositor = UcCustomerListVM.wCustCName;
                //if (UcCustomerListVM.SelectedCustData.wIsTelbet == "Y") {
                //    //tbDepositor.IsReadOnly = true;
                //}
                //else {
                //    //tbDepositor.IsReadOnly = false;
                //}
            }
        }
        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }
        public override bool Before_SaveCommand() {
            if (UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoAgentRequired);
                return false;
            }
            else if ((!__isRefNoAutoGen) && string.IsNullOrEmpty(CapitalTranData.wRefNo)) {
                ShowMessage(DialogType.Information, Lang.global_msgMissData);
                return false;
            }
            //else if (IsBusy == true) {
            //    //ShowMessage(DialogType.Information, Lang.msgInfoPlsWaitForChecking);
            //}
            //else if (Param.Action == AcsPageAction.New && ddsSameRefNo.DataView.Count > 0) {
            //    AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoSameRefNo, this);
            //}
            else if (UcAmoutVM.wAmount == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgMissData);
                return false;
                //AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgErrCannotBeZero, this);
            }
            else if (CapitalTranData.wDayIssueInterest == 0 || CapitalTranData.wDayIssueInterest == null) {
                ShowMessage(DialogType.Information, Lang.global_msgMissData);
                return false;
                //AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgErrDayIssueMissing, this);
            }
            //else if (string.IsNullOrEmpty(LoginInfo.wLineGrp) && __authByUserRID == null) {
            //  popupbyauth
            //}
            CapitalTranData.wCompNo = UcCompanyVM.wCompNo;
            CapitalTranData.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
            CapitalTranData.wAgentCode = UcAgentCodeVM.wAgentCode;
            CapitalTranData.wAgentCName = UcAgentCodeVM.wAgentCName;
            CapitalTranData.wAmount = UcAmoutVM.wAmount;
            CapitalTranData.wAmountHKD = UcAmoutVM.wAmountHKD;
            CapitalTranData.wFxRate = UcAmoutVM.wFxRate;
            CapitalTranData.wDepositor = string.IsNullOrEmpty(UcCustomerVM.wCustCName) ? CapitalTranData.wDepositor : UcCustomerVM.wCustCName;

            
            return base.Before_SaveCommand();
        }
        //private void EditData(GetCapitalTranResult pRecord) {
        //    Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { Data = pRecord, ActionType = ActionType.EDIT });
        //}
        void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (!String.IsNullOrWhiteSpace(CapitalTranData.wAgentCodeIn)) {
                        LoadCapitalTranReturn(CapitalTranData.wAgentCodeIn);
                    }

                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
            //    pLibraryName = typeof(CapitalTranWithdrawView).Module.Name,
            //    pNamespace = typeof(CapitalTranWithdrawView).FullName,
            //    pViewType = typeof(CapitalTranWithdrawView),
            //    pMenuFunctionCd = ViewModelCode.CAPITALTRANWITHDRAW,
            //    pParentTypeKey = TypeKey,
            //    pViewModelInitObject = pParam.Data,
            //    pActionType = pParam.ActionType,
            //    IsPopup = true,
            //    IsPopupButton = true
            //});
        }

        private async void LoadCapitalTranReturn(string pRefNo) {
            try {
                IsBusy = true;
                GetCapitalTranRt _rt = new GetCapitalTranRt();
                //AcsShared.ddsFilter(ddsCapitalTran, "wType", FilterOperator.IsEqualTo, null, "M");
                //AcsShared.ddsFilter(ddsCapitalTran, "wStatus", FilterOperator.IsEqualTo, null, "O");
                //AcsShared.ddsFilter(ddsCapitalTran, "wTranType", FilterOperator.IsEqualTo, null, "CS");
                _rt.pRefNo = pRefNo;
                _rt.pTranType = "R";

                GetCapitalTranRp _a = await __repository.GetCapitalTran(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    CapitalTranReturnList = new ObservableCollection<GetCapitalTranResult>(_a.wLst);
                    UcPagerVM.RecordCount = CapitalTranReturnList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                }
                else {
                    if (CapitalTranReturnList != null) {
                        CapitalTranReturnList.Clear();
                    }
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            finally {
                IsBusy = false;
            }
        }
        private async void SaveData() {
            if (this.PageActionType == ActionType.INSERT) {
                if (UcCustomerListVM.CustomerData == null) {
                    CapitalTranData.wCustomerRowID = 0;
                }
                else {
                    CapitalTranData.wCustomerRowID = UcCustomerListVM.CustomerData.RowID;
                }
            }
            else if (this.PageActionType == ActionType.EDIT) {
                CapitalTranData.wUpdBy = base.UpdateUserRid;
                CapitalTranData.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            //else if (this.PageActionType == ActionType.Print) {
            //}

            //TODO
        }

        #endregion
    }
}
