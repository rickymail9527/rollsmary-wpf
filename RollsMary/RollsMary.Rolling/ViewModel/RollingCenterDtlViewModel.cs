using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View.Popup;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel {
    public class RollingCenterDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            if (_UcCompanyVM != null) {

                _UcCompanyVM.Cleanup();
            }
            if (_UcAgentVM != null) {
                _UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                _UcAgentVM.Cleanup();
            }
            if (_UcDateShiftVM != null) {

                _UcDateShiftVM.Cleanup();
            }

            if (__UcNationVM != null) {
                __UcNationVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingCenterDtlViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();

        private string __Guid = "";
        private string __GuidType = "CRL"; // CRL | BRL | TRL |TBR
        private string _ProvinceCode_Org = "";
        private string _CountyCode_Org = "";
        private string _CityCode_Org = "";
        private bool __bInputBtnClicked = true;

        //用於記錄Hit中的黑名單
        private List<BlackListMatchModel> __blackListMatchList = new List<BlackListMatchModel>();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLCENTERDTL;

            this.TitleName = "";
            base.Set_ViewModel();


        }


        #region getter & setting
        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {

            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    //_UcAgentVM.isUseCardCode = true;
                    //_UcAgentVM.IsShowAgentRemark = false; //2019-08-30 R#61962,OP#31790,[ATA/BTA] 加入提示
                    _UcAgentVM.IncludeTerminate = "I";      // OP#42411
                    _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "AgentData") {

                String _ucAgentVM_AgentData_wAgentCodeIn = UcAgentVM.AgentData == null ? "" : UcAgentVM.AgentData.wAgentCodeIn;

                Reset();
                UcCustomerVM.wAgentCodeIn = _ucAgentVM_AgentData_wAgentCodeIn;

                if (!string.IsNullOrEmpty(_ucAgentVM_AgentData_wAgentCodeIn)) {
                    LoadProgramCentreAgent(_ucAgentVM_AgentData_wAgentCodeIn);
                    wIsSkipNation = 'N';
                    _ProvinceCode_Org = "";
                    _CountyCode_Org = "";
                    _CityCode_Org = "";
                    //UcNationVM.StartAddressList = new AddressList {
                    //    CountryCode = string.Empty,
                    //    CityCode = string.Empty,
                    //    CountyCode = string.Empty,
                    //    ProvinceCode = string.Empty
                    //};
                    //UcNationVM.VisDetail = Visibility.Collapsed;


                    if (UcAgentVM.AgentData != null && IsSysEnableNationVM) {
                        if (UcAgentVM.AgentData.wIsOtherLineGrp == 'Y') {
                            IsEnableNationVM = false;
                            IsNationVMVisibility = Visibility.Collapsed;
                        } else {
                            IsEnableNationVM = true;
                            IsNationVMVisibility = Visibility.Visible;
                        }

                        if (IsSysEnableNationVM && IsEnableNationVM) {
                            LoadAgentExt(UcAgentVM.AgentData.wAgentCodeIn);
                        }
                    }

                    if (UcAgentVM.AgentData != null) {
                        GetRollingCentreSpecialRatioCheck(UcAgentVM.AgentData.wAgentCodeIn);
                        wIsHiddenPlay = 'N';                        
                        IsEnableHiddenPlay = true; // 20210930,所有戶口適用 // UcAgentVM.AgentData.wIsDirectCreditAcc == 'Y'//OP#44927,保密玩只限有"直接授信" LABEL戶口
                    }

                } else {
                    //UcNationVM.StartAddressList = new AddressList {
                    //    CountryCode = string.Empty,
                    //    CityCode = string.Empty,
                    //    CountyCode = string.Empty,
                    //    ProvinceCode = string.Empty
                    //};
                    //UcNationVM.VisDetail = Visibility.Collapsed;

                    UcNationVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
                    wIsSkipNation = 'N';
                }
                //個人化 (OP#30229, 股東下線設定 附屬功能) 帪房出碼電話通知 符合條件時 增加紅色文字提示
                LoadAgentProfileConditionSet(UcAgentVM.AgentData == null ? null : UcAgentVM.AgentData.wAgentCodeIn);
                LoadAgentProfileOverdueMarkerSet(UcAgentVM.AgentData == null ? null : UcAgentVM.AgentData.wAgentCodeIn);
                //2020-02-19 填寫戶口當戶口為黑名單時需要彈出提示並顯示
                if (UcAgentVM.wIsEnabled && UcAgentVM.AgentData != null) {
                    LoadBlackListInfoByMatchKey(_UcCompanyVM.wCompNo, new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn } }, true);
                }
            }




        }

        private bool __IsBeforeMarkerNotify = false;
        public bool IsBeforeMarkerNotify {
            get {
                return __IsBeforeMarkerNotify;
            }
            set {
                Set(() => IsBeforeMarkerNotify, ref __IsBeforeMarkerNotify, value);
            }
        }

        private bool __IsCashInRolling = false;
        public bool IsCashInRolling {
            get {
                return __IsCashInRolling;
            }
            set {
                Set(() => IsCashInRolling, ref __IsCashInRolling, value);
            }
        }

        private bool __VisIsViewMode = false;
        public bool VisIsViewMode {
            get { return __VisIsViewMode; }
            set { Set(() => VisIsViewMode, ref __VisIsViewMode, value); }
        }

        private bool _isEnableChipCode = false;
        public bool isEnableChipCode {
            get { return _isEnableChipCode; }
            set { Set(() => isEnableChipCode, ref _isEnableChipCode, value); }
        }

        private bool _isEnableCurrCode = false;
        public bool isEnableCurrCode {
            get { return _isEnableCurrCode; }
            set { Set(() => isEnableCurrCode, ref _isEnableCurrCode, value); }
        }

        private bool _IsEnablePlayType = true;
        public bool IsEnablePlayType {
            get { return _IsEnablePlayType; }
            set {
                Set(() => IsEnablePlayType, ref _IsEnablePlayType, value);
            }
        }

        private bool _IsEnableRollCombo = true;
        public bool IsEnableRollCombo {
            get { return _IsEnableRollCombo; }
            set {
                Set(() => IsEnableRollCombo, ref _IsEnableRollCombo, value);
            }
        }

        private bool _IsEnableHiddenPlay = true;
        public bool IsEnableHiddenPlay {
            get { return _IsEnableHiddenPlay; }
            set {
                Set(() => IsEnableHiddenPlay, ref _IsEnableHiddenPlay, value);
            }
        }

        private Visibility _VisPlayType = Visibility.Collapsed;
        public Visibility VisPlayType {
            get { return _VisPlayType; }
            set { Set(() => VisPlayType, ref _VisPlayType, value); }
        }

        private bool _VisICRSource = true;
        public bool VisICRSource {
            get { return _VisICRSource; }
            set { Set(() => VisICRSource, ref _VisICRSource, value); }
        }

        private Visibility _VisSettleCurrCode = Visibility.Collapsed;
        public Visibility VisSettleCurrCode {
            get { return _VisSettleCurrCode; }
            set { Set(() => VisSettleCurrCode, ref _VisSettleCurrCode, value); }
        }

        private decimal _wTotalRollingAmt = 0;
        public decimal wTotalRollingAmt {
            get { return _wTotalRollingAmt; }
            set {
                Set(() => wTotalRollingAmt, ref _wTotalRollingAmt, value);
            }
        }


        //現金 + 現金碼
        private decimal _wDrawAmount = 0;
        public decimal wDrawAmount {
            get { return _wDrawAmount; }
            set {
                Set(() => wDrawAmount, ref _wDrawAmount, value);
                SetAmount();
            }
        }

        private decimal _wDrawCashAmount = 0;
        public decimal wDrawCashAmount {
            get { return _wDrawCashAmount; }
            set {
                Set(() => wDrawCashAmount, ref _wDrawCashAmount, value);
                wDrawAmount = wDrawCashAmount + wDrawChipAmount;
            }
        }

        private decimal _wDrawChipAmount = 0;
        public decimal wDrawChipAmount {
            get { return _wDrawChipAmount; }
            set {
                Set(() => wDrawChipAmount, ref _wDrawChipAmount, value);
                wDrawAmount = wDrawCashAmount + wDrawChipAmount;
            }
        }

        private decimal _wDrawNNChipAmount = 0;
        public decimal wDrawNNChipAmount {
            get { return _wDrawNNChipAmount; }
            set {
                Set(() => wDrawNNChipAmount, ref _wDrawNNChipAmount, value);
            }
        }

        private decimal _wDrawPokerChipAmount = 0;
        public decimal wDrawPokerChipAmount {
            get { return _wDrawPokerChipAmount; }
            set {
                Set(() => wDrawPokerChipAmount, ref _wDrawPokerChipAmount, value);
            }
        }

        //------------------------------------------------------------------------//

        private decimal _wTotalSourceAmt = 0;
        public decimal wTotalSourceAmt {
            get { return _wTotalSourceAmt; }
            set {
                Set(() => wTotalSourceAmt, ref _wTotalSourceAmt, value);
            }
        }

        private decimal _wRollTotalSourceAmt = 0;
        public decimal wRollTotalSourceAmt {
            get { return _wRollTotalSourceAmt; }
            set {
                Set(() => wRollTotalSourceAmt, ref _wRollTotalSourceAmt, value);
            }
        }

        private decimal _wSourceAmt = 0;
        public decimal wSourceAmt {
            get { return _wSourceAmt; }
            set {
                Set(() => wSourceAmt, ref _wSourceAmt, value);
            }
        }

        private decimal _wRollSourceAmt = 0;
        public decimal wRollSourceAmt {
            get { return _wRollSourceAmt; }
            set {
                Set(() => wRollSourceAmt, ref _wRollSourceAmt, value);
            }
        }



        //------------------------------------------------------------------------//

        //本金金額
        private decimal _wCashAmt = 0;
        public decimal wCashAmt {
            get { return _wCashAmt; }
            set {
                Set(() => wCashAmt, ref _wCashAmt, value);
            }
        }

        private decimal _wCapitalAmt = 0;
        public decimal wCapitalAmt {
            get { return _wCapitalAmt; }
            set {
                Set(() => wCapitalAmt, ref _wCapitalAmt, value);
            }
        }

        private decimal _wIOUAmt = 0;
        public decimal wIOUAmt {
            get { return _wIOUAmt; }
            set {
                Set(() => wIOUAmt, ref _wIOUAmt, value);
            }
        }

        private decimal _wCIOUAmt = 0;
        public decimal wCIOUAmt {
            get { return _wCIOUAmt; }
            set {
                Set(() => wCIOUAmt, ref _wCIOUAmt, value);
            }
        }

        private decimal _wMIOUAmt = 0;
        public decimal wMIOUAmt {
            get { return _wMIOUAmt; }
            set {
                Set(() => wMIOUAmt, ref _wMIOUAmt, value);
            }
        }

        //轉碼金額
        private decimal _wRollCashAmt = 0;
        public decimal wRollCashAmt {
            get { return _wRollCashAmt; }
            set {
                Set(() => wRollCashAmt, ref _wRollCashAmt, value);
            }
        }

        private decimal _wRollCapitalAmt = 0;
        public decimal wRollCapitalAmt {
            get { return _wRollCapitalAmt; }
            set {
                Set(() => wRollCapitalAmt, ref _wRollCapitalAmt, value);
            }
        }

        private decimal _wRollIOUAmt = 0;
        public decimal wRollIOUAmt {
            get { return _wRollIOUAmt; }
            set {
                Set(() => wRollIOUAmt, ref _wRollIOUAmt, value);
            }
        }

        private decimal _wRollCIOUAmt = 0;
        public decimal wRollCIOUAmt {
            get { return _wRollCIOUAmt; }
            set {
                Set(() => wRollCIOUAmt, ref _wRollCIOUAmt, value);
            }
        }

        private decimal _wRollMIOUAmt = 0;
        public decimal wRollMIOUAmt {
            get { return _wRollMIOUAmt; }
            set {
                Set(() => wRollMIOUAmt, ref _wRollMIOUAmt, value);
            }
        }

        //------------------------------------------------------------------------//

        //總本金 比例
        private decimal _wTotalCashAmt = 0;
        public decimal wTotalCashAmt {
            get { return _wTotalCashAmt; }
            set {
                Set(() => wTotalCashAmt, ref _wTotalCashAmt, value);
            }
        }

        private decimal _wTotalCapitalAmt = 0;
        public decimal wTotalCapitalAmt {
            get { return _wTotalCapitalAmt; }
            set {
                Set(() => wTotalCapitalAmt, ref _wTotalCapitalAmt, value);
            }
        }

        private decimal _wTotalIOUAmt = 0;
        public decimal wTotalIOUAmt {
            get { return _wTotalIOUAmt; }
            set {
                Set(() => wTotalIOUAmt, ref _wTotalIOUAmt, value);
            }
        }

        private decimal _wTotalCIOUAmt = 0;
        public decimal wTotalCIOUAmt {
            get { return _wTotalCIOUAmt; }
            set {
                Set(() => wTotalCIOUAmt, ref _wTotalCIOUAmt, value);
            }
        }

        private decimal _wTotalMIOUAmt = 0;
        public decimal wTotalMIOUAmt {
            get { return _wTotalMIOUAmt; }
            set {
                Set(() => wTotalMIOUAmt, ref _wTotalMIOUAmt, value);
            }
        }

        //總轉碼 比例
        private decimal _wRollTotalCashAmt = 0;
        public decimal wRollTotalCashAmt {
            get { return _wRollTotalCashAmt; }
            set {
                Set(() => wRollTotalCashAmt, ref _wRollTotalCashAmt, value);
            }
        }

        private decimal _wRollTotalCapitalAmt = 0;
        public decimal wRollTotalCapitalAmt {
            get { return _wRollTotalCapitalAmt; }
            set {
                Set(() => wRollTotalCapitalAmt, ref _wRollTotalCapitalAmt, value);
            }
        }

        private decimal _wRollTotalIOUAmt = 0;
        public decimal wRollTotalIOUAmt {
            get { return _wRollTotalIOUAmt; }
            set {
                Set(() => wRollTotalIOUAmt, ref _wRollTotalIOUAmt, value);
            }
        }

        private decimal _wRollTotalCIOUAmt = 0;
        public decimal wRollTotalCIOUAmt {
            get { return _wRollTotalCIOUAmt; }
            set {
                Set(() => wRollTotalCIOUAmt, ref _wRollTotalCIOUAmt, value);
            }
        }

        private decimal _wRollTotalMIOUAmt = 0;
        public decimal wRollTotalMIOUAmt {
            get { return _wRollTotalMIOUAmt; }
            set {
                Set(() => wRollTotalMIOUAmt, ref _wRollTotalMIOUAmt, value);
            }
        }

        //------------------------------------------------------------------------//

        public decimal wRemainBalance {
            get { return wRollSourceAmt - wTotalRollingAmt; }
        }

        private char _wSetType;
        public char wSetType {
            get { return _wSetType; }
            set {
                Set(() => wSetType, ref _wSetType, value);
            }
        }

        private decimal _TtlRolling = 0;
        public decimal TtlRolling {
            get { return _TtlRolling; }
            set {
                Set(() => TtlRolling, ref _TtlRolling, value);
            }
        }

        private decimal _InputChip = 0;
        public decimal InputChip {
            get { return _InputChip; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputChip, ref _InputChip, value);

            }
        }

        private decimal _InputIOU = 0;
        public decimal InputIOU {
            get { return _InputIOU; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputIOU, ref _InputIOU, value);
            }
        }

        private decimal _InputHoldStore = 0;
        public decimal InputHoldStore {
            get { return _InputHoldStore; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputHoldStore, ref _InputHoldStore, value);
            }
        }

        private decimal _InputHoldComm = 0;
        public decimal InputHoldComm {
            get { return _InputHoldComm; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputHoldComm, ref _InputHoldComm, value);
            }
        }

        private decimal _InputTimely = 0;
        public decimal InputTimely {
            get { return _InputTimely; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputTimely, ref _InputTimely, value);
            }
        }

        private decimal _InputHoldMAXIOU = 0;
        public decimal InputHoldMAXIOU {
            get { return _InputHoldMAXIOU; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputHoldMAXIOU, ref _InputHoldMAXIOU, value);
            }
        }

        private decimal _InputCash = 0;
        public decimal InputCash {
            get { return _InputCash; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputCash, ref _InputCash, value);
            }
        }

        private decimal _InputCashChip = 0;
        public decimal InputCashChip {
            get { return _InputCashChip; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputCashChip, ref _InputCashChip, value);
            }
        }

        private decimal _InputNNChip = 0;
        public decimal InputNNChip {
            get { return _InputNNChip; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputNNChip, ref _InputNNChip, value);
            }
        }

        private decimal _InputPokerChip = 0;
        public decimal InputPokerChip {
            get { return _InputPokerChip; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => InputPokerChip, ref _InputPokerChip, value);
            }
        }

        private List<Share.Models.Option> __RateTypeOptions;
        public List<Share.Models.Option> RateTypeOptions {
            get {
                return __RateTypeOptions;
            }

            set {
                Set(() => RateTypeOptions, ref __RateTypeOptions, value);
            }
        }

        private List<Option> _wRollRefNoType;
        public List<Option> wRollRefNoType {
            get {
                return _wRollRefNoType;
            }
            set {
                Set(() => wRollRefNoType, ref _wRollRefNoType, value);
            }
        }


        private string _wSettleCurrCode = "";
        public string wSettleCurrCode {
            get { return _wSettleCurrCode; }
            set {
                Set(() => wSettleCurrCode, ref _wSettleCurrCode, value);

                wMthRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSettleCurrCode).Select(s => s.wFxRate_Mth).FirstOrDefault() ?? wMthRate;
            }
        }

        private string _wViewTitle;
        public string wViewTitle {
            get { return _wViewTitle; }
            set {
                Set(() => wViewTitle, ref _wViewTitle, value);
            }
        }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyVM.IsShowComp = true;
                    _UcCompanyVM.wIsEnabled = false;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateShiftViewModel _UcDateShiftVM;
        public UcDateShiftViewModel UcDateShiftVM {
            get {
                if (_UcDateShiftVM == null) {
                    _UcDateShiftVM = new UcDateShiftViewModel();
                    _UcDateShiftVM.wShift = LoginInfo.wInputShift;
                    _UcDateShiftVM.wDate = LoginInfo.wInputDate;
                }
                return _UcDateShiftVM;
            }
        }


        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
                wMthRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSettleCurrCode).Select(s => s.wFxRate_Mth).FirstOrDefault() ?? wMthRate;

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wChipCode Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private string _wChipCode;
        public string wChipCode {
            get { return _wChipCode; }
            set {
                Set(() => wChipCode, ref _wChipCode, value);

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wChipCode Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }


        private RollComboModel _SelectedRollCombo;
        public RollComboModel SelectedRollCombo {
            get { return _SelectedRollCombo; }
            set {
                Set(() => SelectedRollCombo, ref _SelectedRollCombo, value);
                if (value != null) {
                    wCurrCode = value.wCurrCode;
                    wChipCode = value.wChipCode;
                }
            }
        }

        private List<CurrencyModel> _SettleCurrCodeList;
        public List<CurrencyModel> SettleCurrCodeList {
            get {

                if (RollComboLst.Where(q => q.wRollCombo == wRollCombo).Any()) {
                    SelectedRollCombo = RollComboLst.Where(q => q.wRollCombo == wRollCombo && q.wPlayType == (wPlayType ?? "")).FirstOrDefault();

                    if (SysInfo.RollCombo != null && !string.IsNullOrEmpty(wRollCombo)) {
                        string[] wSettleCurrCodeList = SysInfo.RollCombo.Where(r => r.wRollCombo == wRollCombo).FirstOrDefault().wSettleCurrCode.Split(',');

                        if (RateType == 'M') {
                            _SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode) && x.wCurrCode != _wCurrCode).ToList();
                        } else {
                            _SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode)).ToList();
                        }

                    }

                    RaisePropertyChanged("UcCompanyCurrVM");
                    RaisePropertyChanged("wChipCode");

                }

                return _SettleCurrCodeList;

                //return _SettleCurrCodeList;
            }

            //set {
            //    Set(() => SettleCurrCodeList, ref _SettleCurrCodeList, value);
            //}
        }

        private UcCustomerViewModel _UcCustomerVM;

        public UcCustomerViewModel UcCustomerVM {
            get {
                //Load when using control
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcCustomerViewModel();
                    _UcCustomerVM.PropertyChanged -= _UcCustomerVM_PropertyChanged;
                    _UcCustomerVM.PropertyChanged += _UcCustomerVM_PropertyChanged;
                }
                return _UcCustomerVM;
            }

        }

        private string __wShowType = "";
        public string wShowType {
            get { return __wShowType; }
            set {


                Set(() => wShowType, ref __wShowType, value);
                RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == UcCompanyVM.wCompNo && q.wShowType == wShowType && q.wPlayType == wPlayType).ToList();

            }
        }

        private string _wBPlayRefNo;
        public string wBPlayRefNo {
            get { return _wBPlayRefNo; }
            set {
                Set(() => wBPlayRefNo, ref _wBPlayRefNo, value);
                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");


                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wBPlayRefNo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                string.Concat("\r\n Log wBPlayRefNo : ", wBPlayRefNo) +
                "\r\n"
                );

            }
        }

        private string _wPlayType;
        public string wPlayType {
            get { return _wPlayType == null ? "" : _wPlayType; }
            set {
                Set(() => wPlayType, ref _wPlayType, value);
                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");
                //RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == UcCompanyVM.wCompNo && q.wShowType == (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B") && q.wPlayType == wPlayType).ToList();
                //wRollCombo = (wRollCombo == null) ? ((RollComboLst == null) ? null : RollComboLst.Select(s => s.wRollCombo).FirstOrDefault()) : wRollCombo;
            }
        }

        private string _wRollCombo = "";
        public string wRollCombo {
            get { return _wRollCombo; }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);

                RaisePropertyChanged("SettleCurrCodeList");

                if (IsEnableSettleCurrCode && SettleCurrCodeList != null) {
                    if (SettleCurrCodeList.Where(q => q.wCurrCode == _wCurrCode).Count() > 0) {
                        wSettleCurrCode = _wCurrCode;
                    } else {
                        wSettleCurrCode = "";
                    }
                }
                RaisePropertyChanged("wSettleCurrCode");

                //if (RollComboLst.Where(q => q.wRollCombo == wRollCombo).Any()) {
                //    SelectedRollCombo = RollComboLst.Where(q => q.wRollCombo == wRollCombo && q.wPlayType == (wPlayType ?? "")).FirstOrDefault();

                //    //mRollCombo, wSettleCurrCode, 韓人揀果個交易貨幣要睇返呢個feild

                //    if (SysInfo.RollCombo != null && !string.IsNullOrEmpty(wRollCombo)) {
                //        string[] wSettleCurrCodeList = SysInfo.RollCombo.Where(r => r.wRollCombo == wRollCombo).FirstOrDefault().wSettleCurrCode.Split(',');
                //        SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode)).ToList();
                //    }

                //    RaisePropertyChanged("UcCompanyCurrVM");
                //    RaisePropertyChanged("wChipCode");
                //    RaisePropertyChanged("SettleCurrCodeList");


                //    if (IsEnableSettleCurrCode) {
                //        wSettleCurrCode = _wCurrCode;
                //    }
                //    RaisePropertyChanged("wSettleCurrCode");

                //}

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wRollCombo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private bool _IsSavePrint = false;
        public bool IsSavePrint { get { return _IsSavePrint; } set { Set(() => IsSavePrint, ref _IsSavePrint, value); } }


        private char _wIsSkipNation = 'N';
        public char wIsSkipNation {
            get { return _wIsSkipNation; }
            set {
                Set(() => wIsSkipNation, ref _wIsSkipNation, value);
            }
        }

        private char _wIsOneToOneProgram = 'N';
        public char wIsOneToOneProgram {
            get { return _wIsOneToOneProgram; }
            set {
                Set(() => wIsOneToOneProgram, ref _wIsOneToOneProgram, value);
            }
        }


        private char _wIsHiddenPlay = 'N';
        public char wIsHiddenPlay {
            get { return _wIsHiddenPlay; }
            set {
                Set(() => wIsHiddenPlay, ref _wIsHiddenPlay, value);
            }
        }

        public string _wRemark = "";
        public string wRemark {
            get { return _wRemark; }
            set {
                Set(() => wRemark, ref _wRemark, value);
            }
        }

        public string _wIDNo = "";
        public string wIDNo {
            get { return _wIDNo; }
            set {
                Set(() => wIDNo, ref _wIDNo, value);
            }
        }


        private decimal _wMthRate = 1;
        public decimal wMthRate {
            get { return RateType == 'D' ? 1 : _wMthRate; }
            set {
                Set(() => wMthRate, ref _wMthRate, value);
            }
        }

        private char _RateType = 'D';
        public char RateType {
            get { return _RateType; }
            set {
                Set(() => RateType, ref _RateType, value);
                AllowWithDraw = (RateType == 'D');
                VisICRSource = (RateType == 'D');
                VisSettleCurrCode = RateType == 'M' ? Visibility.Visible : Visibility.Collapsed;

                RaisePropertyChanged("SettleCurrCodeList");

                if (IsEnableSettleCurrCode && SettleCurrCodeList != null) {
                    if (SettleCurrCodeList.Where(q => q.wCurrCode == _wCurrCode).Count() > 0) {
                        wSettleCurrCode = _wCurrCode;
                    } else {
                        wSettleCurrCode = "";
                    }
                }
                RaisePropertyChanged("wSettleCurrCode");
            }
        }

        private bool _AllowWithDraw = true;
        public bool AllowWithDraw {
            get { return _AllowWithDraw; }
            set {
                Set(() => AllowWithDraw, ref _AllowWithDraw, value);
            }
        }

        private string _curBatchGuid = "";
        public string curBatchGuid {
            get { return _curBatchGuid; }
            set {
                Set(() => curBatchGuid, ref _curBatchGuid, value);
            }
        }

        private string __wRefNo = "";
        public string wRefNo {
            get { return __wRefNo; }
            set {
                Set(() => wRefNo, ref __wRefNo, value);
                RaisePropertyChanged("VisPoker");
            }
        }

        private bool _SpecialRatioCheck = false;
        public bool SpecialRatioCheck {
            get { return _SpecialRatioCheck; }
            set {
                Set(() => SpecialRatioCheck, ref _SpecialRatioCheck, value);
            }
        }

        private string _agentStaffName;
        public string agentStaffName {
            get { return _agentStaffName; }
            set {
                Set(() => agentStaffName, ref _agentStaffName, value);
            }
        }

        private UcNationViewModel __UcNationVM;
        public UcNationViewModel UcNationVM {
            get {
                if (__UcNationVM == null) {
                    __UcNationVM = new UcNationViewModel();
                    __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                    __UcNationVM.IsEnableNation = false;
                }
                return __UcNationVM;
            }
        }

        private void UcNationVMCountry_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "EnteredCountry") {
                if (UcNationVM.EnteredCountry != null && AgentExtResult != null) {
                    if (UcNationVM.EnteredCountry.wCountryCode != "CHN") {
                        //AgentExtResult.wProvinceCode = "";
                        //AgentExtResult.wProvinceDesc = "";
                        AgentExtResult.wCityCode = "";
                        AgentExtResult.wCityDesc = "";
                        AgentExtResult.wCountyCode = "";
                        AgentExtResult.wCountyDesc = "";
                        AgentExtResult.wStreetCode = "";
                        AgentExtResult.wStreetDesc = "";
                    }
                }
            }

        }

        private GetAgentExtByAgentCodeIn_RollingResult _agentExtResult;
        public GetAgentExtByAgentCodeIn_RollingResult AgentExtResult {
            get {
                return _agentExtResult;
            }
            set {
                Set(() => AgentExtResult, ref _agentExtResult, value);
            }

        }
        private List<RollComboModel> _RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo).Distinct().ToList();
        public List<RollComboModel> RollComboLst {
            get {
                //_ManilaCompRollComboLst = SysInfo.ManilaCompRollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wShowType == (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B")).ToList();
                return _RollComboLst;
            }
            set {
                Set(() => RollComboLst, ref _RollComboLst, value);
            }
        }

        public bool _IsSysEnableNationVM = false;
        public bool IsSysEnableNationVM {
            get { return _IsSysEnableNationVM; }
            set {
                Set(() => IsSysEnableNationVM, ref _IsSysEnableNationVM, value);
            }
        }

        public bool _IsEnableNationVM = false;
        public bool IsEnableNationVM {
            get { return _IsEnableNationVM; }
            set {
                Set(() => IsEnableNationVM, ref _IsEnableNationVM, value);
            }
        }

        public bool _IsEnableAgentInfo = true;
        public bool IsEnableAgentInfo {
            get { return _IsEnableAgentInfo; }
            set {
                Set(() => IsEnableAgentInfo, ref _IsEnableAgentInfo, value);
            }
        }

        private bool _IsAllSelectRollModeComp;
        public bool IsAllSelectRollModeComp {
            get { return _IsAllSelectRollModeComp; }
            set {
                Set(() => IsAllSelectRollModeComp, ref _IsAllSelectRollModeComp, value);
            }
        }


        public Visibility _IsNationVMVisibility = Visibility.Visible;
        public Visibility IsNationVMVisibility {
            get { return _IsNationVMVisibility; }
            set {
                Set(() => IsNationVMVisibility, ref _IsNationVMVisibility, value);
            }
        }



        public List<ChipModel> ChipCodeResult {
            get {
                return SysInfo.ChipList.Where(q => LoginInfo.wChipCodeAvailable.Contains(q.wChipCode) && q.wCompNo == LoginInfo.wCompNo).ToList();
            }
            set { }
        }

        public List<CurrencyModel> CurrCodeResult {
            get {
                return SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();
            }
            set { }
        }

        private Visibility _ShowCRAmt = Visibility.Visible;
        public Visibility ShowCRAmt {
            get {
                return _ShowCRAmt;
            }
            set {
                Set(() => ShowCRAmt, ref _ShowCRAmt, value);
            }

        }

        private Visibility _ShowCRRecord = Visibility.Collapsed;
        public Visibility ShowCRRecord {
            get {
                return _ShowCRRecord;
            }
            set {
                Set(() => ShowCRRecord, ref _ShowCRRecord, value);
            }

        }

        private Visibility _VisEditForm = Visibility.Visible;
        public Visibility VisEditForm {
            get {
                return _VisEditForm;
            }
            set {
                Set(() => VisEditForm, ref _VisEditForm, value);
            }

        }

        private Visibility _VisCardDtl = Visibility.Collapsed;
        public Visibility VisCardDtl {
            get {
                return _VisCardDtl;
            }
            set {
                Set(() => VisCardDtl, ref _VisCardDtl, value);
            }

        }

        private Visibility _VisHistoryDtl = Visibility.Collapsed;
        public Visibility VisHistoryDtl {
            get {
                return _VisHistoryDtl;
            }
            set {
                Set(() => VisHistoryDtl, ref _VisHistoryDtl, value);
            }

        }


        private Visibility _VisExchangeCurr = Visibility.Collapsed;
        public Visibility VisExchangeCurr {
            get {
                return _VisExchangeCurr;
            }
            set {
                Set(() => VisExchangeCurr, ref _VisExchangeCurr, value);
            }

        }

        private bool _VisRtnPoker = false;
        public bool VisRtnPoker {
            get {
                return _VisRtnPoker;
            }
            set {
                Set(() => VisRtnPoker, ref _VisRtnPoker, value);
            }

        }

        public bool VisPoker {
            get {
                if (string.IsNullOrEmpty(wRefNo)) {
                    return false;
                } else {
                    return wRefNo.First() == 'P';
                }

            }

        }

        public bool VisRelatedOutstandingLog {
            get {
                return SysInfo.mSysTable.Where(w => w.wItemCode == "ROLLINGCENTRE_POP_RO").Select(s => s.wValue).FirstOrDefault() == "Y";
            }

        }

        private string _TypeCR = "CASH";
        public string TypeCR {
            get {
                return _TypeCR;
            }
            set {
                Set(() => TypeCR, ref _TypeCR, value);
                if (TypeCR == "ECHIP_B") {
                    ShowCRAmt = Visibility.Collapsed;
                    ShowCRRecord = Visibility.Visible;
                } else {
                    ShowCRAmt = Visibility.Visible;
                    ShowCRRecord = Visibility.Collapsed;
                }
            }
        }

        private bool _HadReturnCurr = false;

        public bool HadReturnCurr {
            get {
                return _HadReturnCurr;
            }
            set {
                Set(() => HadReturnCurr, ref _HadReturnCurr, value);
            }
        }


        private bool _IsEnableTypeCR = true;
        public bool IsEnableTypeCR {
            get {
                return _IsEnableTypeCR;
            }
            set {
                Set(() => IsEnableTypeCR, ref _IsEnableTypeCR, value);
            }

        }

        private string _wHistoryTitle = "";
        public string wHistoryTitle {
            get {
                return _wHistoryTitle;
            }
            set {
                Set(() => wHistoryTitle, ref _wHistoryTitle, value);
            }

        }


        private string _rtbPrintContenttxt;
        public string rtbPrintContenttxt {
            get { return _rtbPrintContenttxt; }
            set {
                Set(() => rtbPrintContenttxt, ref _rtbPrintContenttxt, value);
            }
        }

        private RichTextBox _rtbPrintContent;
        public RichTextBox rtbPrintContent {
            get { return _rtbPrintContent; }
            set {
                Set(() => rtbPrintContent, ref _rtbPrintContent, value);
            }
        }

        private DataList<GetRollingCentreInfoResult> _GetRollingCentreAgentInfoLst;
        public DataList<GetRollingCentreInfoResult> GetRollingCentreAgentInfoLst {
            get {
                if (_GetRollingCentreAgentInfoLst == null)
                    _GetRollingCentreAgentInfoLst = new DataList<GetRollingCentreInfoResult>();
                return _GetRollingCentreAgentInfoLst;
            }
            set {
                Set(() => GetRollingCentreAgentInfoLst, ref _GetRollingCentreAgentInfoLst, value);
            }

        }

        //FULL Data
        private List<GetRollingCenterSourceHistoryResult> _GetRollingCenterSourceHistoryRst;
        public List<GetRollingCenterSourceHistoryResult> GetRollingCenterSourceHistoryRst {
            get {
                if (_GetRollingCenterSourceHistoryRst == null)
                    _GetRollingCenterSourceHistoryRst = new List<GetRollingCenterSourceHistoryResult>();
                return _GetRollingCenterSourceHistoryRst;
            }
            set {
                Set(() => GetRollingCenterSourceHistoryRst, ref _GetRollingCenterSourceHistoryRst, value);
                if (GetRollingCenterSourceHistoryRst.Where(q => new string[] { "RTN_ECHIP_B_L", "RTN_ECHIP_B_W" }.Contains(q.wType) && q.wStatus == 'C').Count() > 0
                    && GetRollingCentreAgentInfoLst.FirstOrDefault().wCurDateTime > DateTime.Now.AddDays(-7)) {
                    HadReturnCurr = true;
                } else {
                    HadReturnCurr = false;
                }
            }

        }

        private List<GetRollingCenterSourceHistoryResult> _HistoryDtlLst;
        public List<GetRollingCenterSourceHistoryResult> HistoryDtlLst {
            get {
                if (_HistoryDtlLst == null)
                    _HistoryDtlLst = new List<GetRollingCenterSourceHistoryResult>();
                return _HistoryDtlLst;
            }
            set {
                Set(() => HistoryDtlLst, ref _HistoryDtlLst, value);
            }

        }


        //綜合理財
        private List<GetRollingCenterSourceHistoryModel> _GetRollingCenterLst_CR;
        public List<GetRollingCenterSourceHistoryModel> GetRollingCenterLst_CR {
            get {
                if (_GetRollingCenterLst_CR == null)
                    _GetRollingCenterLst_CR = new List<GetRollingCenterSourceHistoryModel>();
                return _GetRollingCenterLst_CR;
            }
            set {
                Set(() => GetRollingCenterLst_CR, ref _GetRollingCenterLst_CR, value);
            }

        }

        private GetRollingCenterSourceHistoryModel _SelectedGetRollingCenterLst_CR;
        public GetRollingCenterSourceHistoryModel SelectedGetRollingCenterLst_CR {
            get {
                return _SelectedGetRollingCenterLst_CR;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_CR, ref _SelectedGetRollingCenterLst_CR, value);

                if (value != null && value != new GetRollingCenterSourceHistoryModel()) {
                    SelectedGetRollingCenterLst_CHIPI = null;
                    SelectedGetRollingCenterLst_IOU = null;
                    SelectedGetRollingCenterLst_FOU = null;
                    selectedRollCard = null;

                    LoadHistoryDtlByType("CASH", value);
                    HideColumns = "0";
                }

            }

        }

        //存單
        private List<GetRollingCenterSourceHistoryICR_RollingCardResult> _GetRollingCenterLst_CHIPI;
        public List<GetRollingCenterSourceHistoryICR_RollingCardResult> GetRollingCenterLst_CHIPI {
            get {
                if (_GetRollingCenterLst_CHIPI == null)
                    _GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryICR_RollingCardResult>();
                return _GetRollingCenterLst_CHIPI;
            }
            set {
                Set(() => GetRollingCenterLst_CHIPI, ref _GetRollingCenterLst_CHIPI, value);
            }

        }

        private GetRollingCenterSourceHistoryICR_RollingCardResult _SelectedGetRollingCenterLst_CHIPI;
        public GetRollingCenterSourceHistoryICR_RollingCardResult SelectedGetRollingCenterLst_CHIPI {
            get {
                return _SelectedGetRollingCenterLst_CHIPI;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_CHIPI, ref _SelectedGetRollingCenterLst_CHIPI, value);

                if (value != null) {
                    SelectedGetRollingCenterLst_CR = null;
                    SelectedGetRollingCenterLst_IOU = null;
                    SelectedGetRollingCenterLst_FOU = null;
                    selectedRollCard = null;
                }
            }

        }

        //借貸單  
        private List<GetRollingCenterSourceHistoryResult> _GetRollingCenterLst_IOU;
        public List<GetRollingCenterSourceHistoryResult> GetRollingCenterLst_IOU {
            get {
                if (_GetRollingCenterLst_IOU == null)
                    _GetRollingCenterLst_IOU = new List<GetRollingCenterSourceHistoryResult>();
                return _GetRollingCenterLst_IOU;
            }
            set {
                Set(() => GetRollingCenterLst_IOU, ref _GetRollingCenterLst_IOU, value);

            }

        }

        private GetRollingCenterSourceHistoryResult _SelectedGetRollingCenterLst_IOU;
        public GetRollingCenterSourceHistoryResult SelectedGetRollingCenterLst_IOU {
            get {
                return _SelectedGetRollingCenterLst_IOU;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_IOU, ref _SelectedGetRollingCenterLst_IOU, value);

                if (value != null && value != new GetRollingCenterSourceHistoryResult()) {
                    SelectedGetRollingCenterLst_CR = null;
                    SelectedGetRollingCenterLst_CHIPI = null;
                    SelectedGetRollingCenterLst_FOU = null;
                    selectedRollCard = null;

                    LoadHistoryDtlByType("EIOU", value);
                    HideColumns = "";
                }
            }

        }

        //凍結存款
        private List<GetRollingCenterSourceHistoryResult> _GetRollingCenterLst_FIOU;
        public List<GetRollingCenterSourceHistoryResult> GetRollingCenterLst_FIOU {
            get {
                if (_GetRollingCenterLst_FIOU == null)
                    _GetRollingCenterLst_FIOU = new List<GetRollingCenterSourceHistoryResult>();
                return _GetRollingCenterLst_FIOU;
            }
            set {
                Set(() => GetRollingCenterLst_FIOU, ref _GetRollingCenterLst_FIOU, value);
            }

        }

        private GetRollingCenterSourceHistoryResult _SelectedGetRollingCenterLst_FOU;
        public GetRollingCenterSourceHistoryResult SelectedGetRollingCenterLst_FOU {
            get {
                return _SelectedGetRollingCenterLst_FOU;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_FOU, ref _SelectedGetRollingCenterLst_FOU, value);

                if (value != null && value != new GetRollingCenterSourceHistoryResult()) {
                    SelectedGetRollingCenterLst_CR = null;
                    SelectedGetRollingCenterLst_CHIPI = null;
                    SelectedGetRollingCenterLst_IOU = null;
                    selectedRollCard = null;

                    LoadHistoryDtlByType("FIOU", value);
                    HideColumns = "";
                }
            }

        }


        //轉碼卡
        private List<GetRollingCenterSourceHistoryModel> _GetRollingCenterSourceHistory_RollingCardLst;
        public List<GetRollingCenterSourceHistoryModel> GetRollingCenterSourceHistory_RollingCardLst {
            get {
                if (_GetRollingCenterSourceHistory_RollingCardLst == null) {
                    _GetRollingCenterSourceHistory_RollingCardLst = new List<GetRollingCenterSourceHistoryModel>();

                }
                return _GetRollingCenterSourceHistory_RollingCardLst;
            }

            set {
                Set(() => GetRollingCenterSourceHistory_RollingCardLst, ref _GetRollingCenterSourceHistory_RollingCardLst, value);

                if (value != null) {
                    TtlRolling = value.Sum(s => s.wRolling);
                }
            }
        }

        private GetRollingCenterSourceHistoryModel _selectedRollCard;
        public GetRollingCenterSourceHistoryModel selectedRollCard {
            get { return _selectedRollCard; }
            set {
                //wRollCombo = value.wChipCode + "|" + value.wCurrCode;
                //if (selectedRollTran == value) return;

                // if (value != null && value != _selectedRollCard) {
                Set(() => selectedRollCard, ref _selectedRollCard, value);

                if (value != null) {
                    VisHistoryDtl = Visibility.Collapsed;
                    VisEditForm = Visibility.Collapsed;
                    VisCardDtl = Visibility.Visible;

                    SelectedGetRollingCenterLst_CR = null;
                    SelectedGetRollingCenterLst_CHIPI = null;
                    SelectedGetRollingCenterLst_IOU = null;
                    SelectedGetRollingCenterLst_FOU = null;

                    GetRollTranDtlListData(value.wTranNo);
                    LoadRollingCentreInOut(_curBatchGuid, value.wTranNo);
                    SelectedCardCode = value.wCardCode;
                }
                // }
            }
        }

        //轉碼明細
        private ObservableCollection<GetRollTranDtlByTranNoResult> _RollingTranDtlData;
        public ObservableCollection<GetRollTranDtlByTranNoResult> RollingTranDtlData {
            get { return _RollingTranDtlData; }
            set { Set(() => RollingTranDtlData, ref _RollingTranDtlData, value); }
        }

        //轉碼卡
        private DataList<GetRollTranDtlByTranNoResult> _CardListData;
        public DataList<GetRollTranDtlByTranNoResult> CardListData {
            get {
                if (_CardListData == null)
                    _CardListData = new DataList<GetRollTranDtlByTranNoResult>();
                return _CardListData;
            }
            set {
                Set(() => CardListData, ref _CardListData, value);

            }
        }

        private GetRollTranDtlByTranNoResult _SelectedCardData;
        public GetRollTranDtlByTranNoResult SelectedCardData {
            get {
                if (_SelectedCardData == null)
                    _SelectedCardData = new GetRollTranDtlByTranNoResult();

                return _SelectedCardData;
            }
            set {

                Set(() => SelectedCardData, ref _SelectedCardData, value);
                if (SelectedCardData != null) {
                    SelectedCardData.PropertyChanged -= SelectedCardData_PropertyChanged;
                    SelectedCardData.PropertyChanged += SelectedCardData_PropertyChanged;

                }

            }
        }

        private int totalProgramCentres;
        private List<GetProgramCentreAgentResult> _ProgramCentreAgentLst;
        public List<GetProgramCentreAgentResult> ProgramCentreAgentLst {
            get {
                return _ProgramCentreAgentLst;
            }

            set {
                Set(() => ProgramCentreAgentLst, ref _ProgramCentreAgentLst, value);
                if (value != null && totalProgramCentres > 1) {
                    AgentHaveProgramCentreVisibility = Visibility.Visible;
                } else {
                    AgentHaveProgramCentreVisibility = Visibility.Hidden;
                }
            }
        }

        private Visibility _AgentHaveProgramCentreVisibility = Visibility.Hidden;
        public Visibility AgentHaveProgramCentreVisibility {
            get {
                return _AgentHaveProgramCentreVisibility;
            }

            set {
                Set(() => AgentHaveProgramCentreVisibility, ref _AgentHaveProgramCentreVisibility, value);
            }
        }

        //資金來源
        private DataList<GetRollingCenterSourceHistoryModel> _ChipTranLst;
        public DataList<GetRollingCenterSourceHistoryModel> ChipTranLst {
            get {
                if (_ChipTranLst == null)
                    _ChipTranLst = new DataList<GetRollingCenterSourceHistoryModel>();
                return _ChipTranLst;
            }
            set {
                Set(() => ChipTranLst, ref _ChipTranLst, value);
            }

        }

        private DataList<GetRollingCenterSourceHistoryResult> _IOULst;
        public DataList<GetRollingCenterSourceHistoryResult> IOULst {
            get {
                if (_IOULst == null)
                    _IOULst = new DataList<GetRollingCenterSourceHistoryResult>();
                return _IOULst;
            }
            set {
                Set(() => IOULst, ref _IOULst, value);
            }

        }

        //貨幣還原
        private ObservableCollection<GetRollingCentreExchangeCurrResult> __RollingCentreExchangeCurrData = new ObservableCollection<GetRollingCentreExchangeCurrResult>();
        public ObservableCollection<GetRollingCentreExchangeCurrResult> RollingCentreExchangeCurrData { get { return __RollingCentreExchangeCurrData; } set { Set(() => RollingCentreExchangeCurrData, ref __RollingCentreExchangeCurrData, value); } }


        //轉碼比例
        private ObservableCollection<GetRollingCentreRatioResult> __RollingCentreRatio = new ObservableCollection<GetRollingCentreRatioResult>();
        public ObservableCollection<GetRollingCentreRatioResult> RollingCentreRatio { get { return __RollingCentreRatio; } set { Set(() => RollingCentreRatio, ref __RollingCentreRatio, value); } }

        //水錢K錢
        private ObservableCollection<GetRollingCentreInOutResult> __RollingCentreInOut = new ObservableCollection<GetRollingCentreInOutResult>();
        public ObservableCollection<GetRollingCentreInOutResult> RollingCentreInOut { get { return __RollingCentreInOut; } set { Set(() => RollingCentreInOut, ref __RollingCentreInOut, value); } }

        //關聯戶口LOG
        private AgentRelatedOutstandingLogModel __AgentRelatedOutstandingLogData = new AgentRelatedOutstandingLogModel();
        public AgentRelatedOutstandingLogModel AgentRelatedOutstandingLogData {
            get { return __AgentRelatedOutstandingLogData; }
            set { Set(() => AgentRelatedOutstandingLogData, ref __AgentRelatedOutstandingLogData, value); }
        }


        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private string _HideColumns;
        public string HideColumns { get { return _HideColumns; } set { Set(() => HideColumns, ref _HideColumns, value); } }

        private bool _IsBusy3;
        public bool IsBusy3 { get { return _IsBusy3; } set { Set(() => IsBusy3, ref _IsBusy3, value); } }

        private bool _IsBusy4;
        public bool IsBusy4 { get { return _IsBusy4; } set { Set(() => IsBusy4, ref _IsBusy4, value); } }

        private bool _IsBusy5;
        public bool IsBusy5 { get { return _IsBusy5; } set { Set(() => IsBusy5, ref _IsBusy5, value); } }


        private bool _IsBusy6;
        public bool IsBusy6 { get { return _IsBusy6; } set { Set(() => IsBusy6, ref _IsBusy6, value); } }

        private string _SelectedCardCode;
        public string SelectedCardCode { get { return _SelectedCardCode; } set { Set(() => SelectedCardCode, ref _SelectedCardCode, value); } }

        public bool _IsEnableSettleCurrCode = false;
        public bool IsEnableSettleCurrCode {
            get { return _IsEnableSettleCurrCode; }
            set {
                Set(() => IsEnableSettleCurrCode, ref _IsEnableSettleCurrCode, value);
            }
        }

        private bool __wIsRollingCentreExchangeCurrDataSelectedAll = false;
        public bool wIsRollingCentreExchangeCurrDataSelectedAll {
            get { return __wIsRollingCentreExchangeCurrDataSelectedAll; }
            set {
                Set(() => wIsRollingCentreExchangeCurrDataSelectedAll, ref __wIsRollingCentreExchangeCurrDataSelectedAll, value);
                RollingCentreExchangeCurrData.Select(item => { item.wIsSelected = value; return item; }).ToList();
            }
        }

        private decimal __TmpCashAmt = 0;

        public bool IsShowBtn {
            get {
                if (ChipTranLst.Count() > 0 || IOULst.Count() > 0) {
                    return false;
                } else {
                    return true;
                }
            }
        }

        #endregion

        #region ICommand
        private ICommand __ChangeSetTypeCommand;
        public ICommand ChangeSetTypeCommand {
            get {
                if (__ChangeSetTypeCommand == null) {
                    //   __ChangeSetTypeCommand = new RelayCommand<string>((param) => ChangeSetType(param));
                }
                return __ChangeSetTypeCommand;
            }
        }
        private ICommand _PrintRollDtlLstCommand;
        public ICommand PrintRollDtlLstCommand {
            get {
                if (_PrintRollDtlLstCommand == null) {
                    _PrintRollDtlLstCommand = new RelayCommand(() => SetSlipMulti(RollingTranDtlData, false));
                }
                return _PrintRollDtlLstCommand;
            }
        }
        private ICommand _RemarkEnterSaveCommand;
        public ICommand RemarkEnterSaveCommand {
            get {
                if (_RemarkEnterSaveCommand == null)
                    _RemarkEnterSaveCommand = new RelayCommand(RemarkEnterSave);
                return _RemarkEnterSaveCommand;
            }
        }

        private ICommand _Call_FinancialCentreCommand;
        public ICommand Call_FinancialCentreCommand {
            get {
                if (_Call_FinancialCentreCommand == null)
                    _Call_FinancialCentreCommand = new RelayCommand(() => Call_FinancialCentre());
                return _Call_FinancialCentreCommand;
            }
        }

        private ICommand _Call_ExchangeCurrCommand;
        public ICommand Call_ExchangeCurrCommand {
            get {
                if (_Call_ExchangeCurrCommand == null)
                    _Call_ExchangeCurrCommand = new RelayCommand(() => Call_ExchangeCurr());
                return _Call_ExchangeCurrCommand;
            }
        }

        private ICommand _AddCardCommand;
        public ICommand AddCardCommand {
            get {
                // if (_AddCardCommand == null)
                //   _AddCardCommand = new RelayCommand(OnAddNewIOUCommand);
                return _AddCardCommand;
            }
        }

        private ICommand _AddNewIOUCommand;
        public ICommand AddNewIOUCommand {
            get {
                if (_AddNewIOUCommand == null)
                    _AddNewIOUCommand = new RelayCommand(() => OnAddNewIOUCommand());

                return _AddNewIOUCommand;
            }
        }

        private ICommand _OutSideCommand;
        public ICommand OutSideCommand {
            get {
                if (_OutSideCommand == null)

                    _OutSideCommand = new RelayCommand<Object>((param) => OnOutsideCommand(param));

                return _OutSideCommand;
            }
        }

        private ICommand _ReturnLastMonthRollingCommand;
        public ICommand ReturnLastMonthRollingCommand {
            get {
                if (_ReturnLastMonthRollingCommand == null)

                    _ReturnLastMonthRollingCommand = new RelayCommand<Object>((param) => OnReturnLastMonthRollingCommand(param));

                return _ReturnLastMonthRollingCommand;
            }
        }

        private ICommand _CheckOutSettleCommand;
        public ICommand CheckOutSettleCommand {
            get {
                if (_CheckOutSettleCommand == null)

                    _CheckOutSettleCommand = new RelayCommand<Object>((param) => OnCheckOutSettleCommand(param));

                return _CheckOutSettleCommand;
            }
        }


        private ICommand _TipsCommand;
        public ICommand TipsCommand {
            get {
                if (_TipsCommand == null)

                    _TipsCommand = new RelayCommand<Object>((param) => OnTipsCommand(param));

                return _TipsCommand;
            }
        }

        private ICommand _QRCodeCommand;
        public ICommand QRCodeCommand {
            get {
                if (_QRCodeCommand == null)

                    _QRCodeCommand = new RelayCommand<Object>((param) => OnQRCodeCommand(param));

                return _QRCodeCommand;
            }
        }

        private ICommand _ExchangeLogCommand;
        public ICommand ExchangeLogCommand {
            get {
                if (_ExchangeLogCommand == null)

                    _ExchangeLogCommand = new RelayCommand<Object>((param) => OnExchangeLogCommand(param));

                return _ExchangeLogCommand;
            }
        }

        private ICommand _ReExchangeCommand;
        public ICommand ReExchangeCommand {
            get {
                if (_ReExchangeCommand == null)

                    _ReExchangeCommand = new RelayCommand<Object>((param) => OnReExchangeCommand(param));

                return _ReExchangeCommand;
            }
        }

        private ICommand _SwitchEditCommand;
        public ICommand SwitchEditCommand {
            get {
                if (_SwitchEditCommand == null)

                    _SwitchEditCommand = new RelayCommand(OnSwitchEditCommand);

                return _SwitchEditCommand;
            }
        }

        private ICommand _OnSelectCRCommand;
        public ICommand OnSelectCRCommand {
            get {

                _OnSelectCRCommand = new RelayCommand<string>((param) => LoadHistoryDtlByType(param, null));

                return _OnSelectCRCommand;
            }
        }

        private ICommand _OnAddCardCommand;
        public ICommand OnAddCardCommand {
            get {

                _OnAddCardCommand = new RelayCommand(OnAddCard);

                return _OnAddCardCommand;
            }
        }

        private ICommand _DelCardCommand;
        public ICommand DelCardCommand {
            get {


                _DelCardCommand = new RelayCommand<object>((param) => OnDelCardCommand(param));

                return _DelCardCommand;
            }
        }

        private ICommand _printDtlGrid;
        public ICommand printDtlGrid {
            get {
                if (_printDtlGrid == null) {
                    _printDtlGrid = new RelayCommand<object>((param) => SetSlip((GetRollTranDtlByTranNoResult)param));
                }
                return _printDtlGrid;
            }
        }

        private ICommand _PopChipTranDetail;
        public ICommand PopChipTranDetail {
            get {
                if (_PopChipTranDetail == null) {
                    _PopChipTranDetail = new RelayCommand<object>((param) => OnPopChipTranDetail(param));
                }
                return _PopChipTranDetail;
            }
        }

        private ICommand _PopCreditDetail;
        public ICommand PopCreditDetail {
            get {
                if (_PopCreditDetail == null) {
                    _PopCreditDetail = new RelayCommand<object>((param) => OnPopCreditDetail(param));
                }
                return _PopCreditDetail;
            }
        }

        private ICommand _OnHoldCommand;
        public ICommand OnHoldCommand {
            get {
                if (_OnHoldCommand == null) {
                    _OnHoldCommand = new RelayCommand<object>((param) => OnPopIOUI(param));
                }
                return _OnHoldCommand;
            }
        }

        private ICommand _OnICRCommand;
        public ICommand OnICRCommand {
            get {
                if (_OnICRCommand == null) {
                    _OnICRCommand = new RelayCommand<object>((param) => OnPopICR(param));
                }
                return _OnICRCommand;
            }
        }

        private ICommand _PrintChipICommand;
        public ICommand PrintChipICommand {
            get {
                if (_PrintChipICommand == null) {
                    _PrintChipICommand = new RelayCommand<object>((param) => OnPrintChipICommand((param)));
                }
                return _PrintChipICommand;
            }
        }

        private ICommand _PrintChipBCommand;
        public ICommand PrintChipBCommand {
            get {
                if (_PrintChipBCommand == null) {
                    _PrintChipBCommand = new RelayCommand<object>((param) => OnPrintChipBCommand((param)));
                }
                return _PrintChipBCommand;
            }
        }


        private ICommand _PrintExchangeCommand;
        public ICommand PrintExchangeCommand {
            get {
                if (_PrintExchangeCommand == null) {
                    _PrintExchangeCommand = new RelayCommand<object>((param) => OnPrintExchangeCommand((param)));
                }
                return _PrintExchangeCommand;
            }
        }

        private ICommand _InputSourceCommand;
        public ICommand InputSourceCommand {
            get {
                if (_InputSourceCommand == null) {
                    _InputSourceCommand = new RelayCommand(OnInputSourceCommand);
                }
                return _InputSourceCommand;
            }
        }

        private ICommand _ReturnChipCommand;
        public ICommand ReturnChipCommand {
            get {
                if (_ReturnChipCommand == null)

                    _ReturnChipCommand = new RelayCommand<Object>((param) => OnReturnChipCommand(param));

                return _ReturnChipCommand;
            }
        }

        private ICommand _ReturnIOUCommand;
        public ICommand ReturnIOUCommand {
            get {
                if (_ReturnIOUCommand == null)

                    _ReturnIOUCommand = new RelayCommand<Object>((param) => OnReturnIOUCommand(param));

                return _ReturnIOUCommand;
            }
        }

        private ICommand _ShowBtnCommand;
        public ICommand ShowBtnCommand {
            get {
                if (_ShowBtnCommand == null) {
                    _ShowBtnCommand = new RelayCommand<object>((param) => OnShowBtn(param));
                }
                return _ShowBtnCommand;
            }
        }

        private ICommand _RelatedOutstandingLogCommand;
        public ICommand RelatedOutstandingLogCommand {
            get {
                if (_RelatedOutstandingLogCommand == null) {
                    _RelatedOutstandingLogCommand = new RelayCommand(() => OnRelatedOutstandingLogCommand());
                }
                return _RelatedOutstandingLogCommand;
            }
        }


        private ICommand _ReturnPokerChip;
        public ICommand ReturnPokerChip {
            get {
                if (_ReturnPokerChip == null) {
                    _ReturnPokerChip = new RelayCommand<object>((param) => OnReturnPokerChip(param));
                }
                return _ReturnPokerChip;
            }
        }

        private ICommand _FundProcessingCommand;
        public ICommand FundProcessingCommand {
            get {
                if (_FundProcessingCommand == null)

                    _FundProcessingCommand = new RelayCommand<Object>((param) => OnFundProcessingCommand(param));

                return _FundProcessingCommand;
            }
        }

        private ICommand _SourceProcessCommand;
        public ICommand SourceProcessCommand {
            get {
                if (_SourceProcessCommand == null)

                    _SourceProcessCommand = new RelayCommand<Object>((param) => OnSourceProcess(param));

                return _SourceProcessCommand;
            }
        }

        private ICommand _PrintRollDtlLstBySectionCommand;
        public ICommand PrintRollDtlLstBySectionCommand {
            get {
                if (_PrintRollDtlLstBySectionCommand == null) {
                    _PrintRollDtlLstBySectionCommand = new RelayCommand<object>((param) => PrintRollDtlLstBySection(param));
                }
                return _PrintRollDtlLstBySectionCommand;
            }
        }

        private ICommand _IsHiddenPlay_Command;
        public ICommand IsHiddenPlay_Command {
            get {
                if (_IsHiddenPlay_Command == null) {
                    _IsHiddenPlay_Command = new RelayCommand(() => OnIsHiddenPlay_Command());
                }
                return _IsHiddenPlay_Command;
            }
        }

        #endregion

        #region Public Function

        public override void Preload() {
            string _enableNationVM = SysInfo.mSysTable.Where(x => x.wItemCode == "Rolling_NationVM_On_Off" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            IsSysEnableNationVM = _enableNationVM == "Y" ? true : false;
            IsEnableNationVM = IsSysEnableNationVM;
            IsNationVMVisibility = IsSysEnableNationVM ? Visibility.Visible : Visibility.Collapsed;
            TypeCR = "CASH";

            string _enableSettleCurrCode = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
            IsEnableSettleCurrCode = !_enableSettleCurrCodeList.Any(x => x == LoginInfo.wLocation.ToString());
            //VisSettleCurrCode = IsEnableSettleCurrCode ? Visibility.Visible : Visibility.Collapsed;

            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcDateShiftVM.wShift = LoginInfo.wInputShift;
            UcDateShiftVM.wDate = LoginInfo.wInputDate;
            UcAgentVM.wIsEnabled = false;

            List<string> availableLocation = new List<string>() { "korea", "australia", "australia_hkd" };
            if (availableLocation.Contains(LoginInfo.wLocation)) {
                RateTypeOptions = Share.Global.OptionLst.RateTypeOption.Options.ToList();
            } else {
                RateTypeOptions = Share.Global.OptionLst.RateTypeOption.Options.Where(x => x.Key == "D").ToList();
            }

            wRollRefNoType = RollRefNoTypeOptLst.Options.Where(x => x.Key != "BPLAY").ToList();

            wCurrCode = LoginInfo.wCurrCode;
            wShowType = "";

            IsAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp();
            VisPlayType = IsAllSelectRollModeComp ? Visibility.Visible : Visibility.Collapsed;
            wPlayType = IsAllSelectRollModeComp ? "LIVE" : string.Empty;


            if (ParamIn != null) {
                if (ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) {
                    if (!string.IsNullOrEmpty(((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().CurrCode)) {
                        wRollCombo = RollComboLst.Where(q => q.wCurrCode == ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().CurrCode).Select(s => s.wRollCombo).FirstOrDefault();
                    } else {
                        wRollCombo = RollComboLst.Where(q => q.wCurrCode == LoginInfo.wCurrCode).Select(s => s.wRollCombo).FirstOrDefault();
                    }

                    if (ParamIn.bActionType == ActionType.INSERT || ParamIn.bType == "ADDCAPITAL" || ParamIn.bType == "CHECKIN") {
                        foreach (var item in ((GetPitRequestDtlRp)ParamIn.bData).wLst) {
                            switch (item.RollType) {
                                case "IOU":
                                    InputIOU = item.Amt;
                                    break;
                                case "CASH":
                                    InputCash = item.Amt;
                                    break;
                                case "CHIPB":
                                    InputChip = item.Amt;
                                    break;
                                case "CHIPNN":
                                    InputNNChip = item.Amt;
                                    break;
                                case "CHIPC":
                                    InputCashChip = item.Amt;
                                    break;
                                case "CHIPI":
                                    break;
                                default:
                                    break;
                            }
                        }
                    }
                }
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        wRefNo = ParamIn.bRefNo;
                        curBatchGuid = ParamIn.bGuid;
                        LoadInfo(curBatchGuid);
                        LoadData(curBatchGuid);
                        this.TitleName = wViewTitle = Lang.typeROLLCENTERDTL_Core_EDIT;

                        //2020-04-15，OP#37040,查看紀錄時HIT中黑名單時需要彈出提示 
                        var checklist = new List<BlackListCheckModel> { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = UcAgentVM.wAgentCodeIn } };
                        LoadBlackListInfoByMatchKey(_UcCompanyVM.wCompNo, checklist.ToArray(), false);
                        IsEnableHiddenPlay = false;//OP#44927[保密玩], disable update after insert
                        break;
                    case ActionType.INSERT:
                        curBatchGuid = GenGuid(__GuidType);
                        __Guid = GenGuid(__GuidType);
                        //for creating new rollingcentre when other viewmodel passes agentcodein to this viewmodel
                        this.TitleName = wViewTitle = Lang.typeROLLCENTERDTL_Core_INSERT;

                        if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                            UcAgentVM.wIsEnabled = false;
                            UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                            wIsHiddenPlay = 'N';//OP#44927,保密玩reset
                            IsEnableHiddenPlay = true; // 20210930,所有戶口適用 //UcAgentVM.AgentData != null ? UcAgentVM.AgentData.wIsDirectCreditAcc == 'Y' : false;//OP#44927,保密玩只限有"直接授信" LABEL戶口
                        } else {
                            UcAgentVM.wIsEnabled = true;
                        }
                        break;
                }
            }


            base.Preload();
        }


        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!Save_Checking()) {
                return false;
            }



            //個人化 (OP#30229, 股東下線設定 附屬功能) 帪房出碼電話通知 符合條件時 保存彈出提示框  
            if (IsBeforeMarkerNotify || IsCashInRolling) {
                if (MessageBox.Show(Lang.msgAskConfirmTelInformUpLvl, "", MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }



            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            if (SysInfo.mSysTable.Where(w => w.wItemCode == "ROLLINGCENTRE_POP_RO").Select(s => s.wValue).FirstOrDefault() == "Y") {
                View_RelatedOutstanding(null, "SAVE");
            } else {
                BeforeSave();
            }
        }

        public override bool Before_SavePrintCommand() {

            if (!Save_Checking()) {
                return false;
            }
            return base.Before_SavePrintCommand();
        }

        public override void Run_SavePrintCommand() {

            IsSavePrint = true;
            if (SysInfo.mSysTable.Where(w => w.wItemCode == "ROLLINGCENTRE_POP_RO").Select(s => s.wValue).FirstOrDefault() == "Y") {
                View_RelatedOutstanding(null, "SAVE");
            } else {
                BeforeSave();
            }
            base.Run_SavePrintCommand();

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd != ViewModelCode.TRANSFERCENTRE.ToString()
                && pFunctionCd != "Pop_Dialog_Message"
                && pFunctionCd != ViewModelCode.AGENTRELATEDOUTSTANDING.ToString()
                && pRtnType == PopupResultType.Success) {
                LoadInfo(curBatchGuid);
                LoadData(curBatchGuid);
                OnSwitchEditCommand();

                IsEnableHiddenPlay = false;
            }

            if (pFunctionCd == ViewModelCode.AGENTRELATEDOUTSTANDING && pRtn != null) {

                AgentRelatedOutstandingLogData = (AgentRelatedOutstandingLogModel)pRtn.bData;
                AgentRelatedOutstandingLogData.wAuthBy = UpdateAuthRid ?? 0;
                AgentRelatedOutstandingLogData.wUpdBy = UpdateUserRid ?? 0;

                //轉碼後SAVE LOG
                if (pRtn.bPageActionType != null && pRtn.bPageActionType.ToString() != "SAVE") {
                    SaveAgentRelateLog();
                }
            }


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pFunctionCd == ViewModelCode.POPROLLINGICR.ToString()) {

                SetRollingCentreResumeRt _rt = new SetRollingCentreResumeRt() {
                    pBatchGuid = curBatchGuid,
                    pTranNo = pParam.bRefNo,
                    pCompNo = LoginInfo.wCompNo,
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pCounter = LoginInfo.wCounter,
                    pUpdBy = UpdateUserRid ?? 0
                };
                SetRollingCentreResumeRp _a = _repository.SetRollingCentreResume(_rt);

                LoadInfo(curBatchGuid);
                LoadData(curBatchGuid);
                OnSwitchEditCommand();
            }
            if (pParam.bFunctionCd == "UpdateSource") {
                UpdateSource();
                LoadData(curBatchGuid);

            }

            if (pFunctionCd == ViewModelCode.AGENTRELATEDOUTSTANDING) {

                if (pParam.bPageActionType == "LOG") {
                    CreatePopup(typeof(PopupRollingCentreAgentRelateLogView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bGuid = curBatchGuid }, true, ActionType.NONE, false);
                } else {
                    RecentPitTranDataModel _pitData = new RecentPitTranDataModel();
                    _pitData.CustName = UcCustomerVM.wCustCName;
                    _pitData.CustomerID = wIDNo;
                    _pitData.CustomerRID = 0;
                    _pitData.CustType = "CUST";

                    if (string.IsNullOrEmpty(pParam.bRefNo)) {
                        CreatePopup(typeof(Base.View.Popup.PopupAgentRelatedOutstandingView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bAgentCodeIn = pParam.bAgentCodeIn, bData = _pitData }, true);
                    } else {
                        CreatePopup(typeof(Base.View.Popup.PopupAgentRelatedOutstandingView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bRefNo = pParam.bRefNo, bData = _pitData }, true);
                    }
                }

                switch (pParam.bPageActionType) {
                    case "SAVE":
                        BeforeSave();
                        break;
                    case "OnOutsideCommand":
                        Run_OnOutsideCommand(pParam.bData);
                        break;
                    case "OnFundProcessingCommand":
                        Run_OnFundProcessingCommand(pParam.bData);
                        break;
                    default:
                        break;
                }
            }

            if (pFunctionCd == ViewModelCode.ROLLCENTERDTL) {
                if (pActionType == "ISHIDDENPLAY") {
                    wIsHiddenPlay = 'Y';
                }

            }


            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }


        #endregion

        #region Private function
        private void SetSlipMulti(ObservableCollection<GetRollTranDtlByTranNoResult> AllRollingTranDtlData, bool IsBySection) {
            if (AllRollingTranDtlData != null) {

                int _tmpSeqNo = AllRollingTranDtlData.Count();
                DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();
                List<GetRollTranDtlByTranNoResult> RollDtlLst = AllRollingTranDtlData.ToList();
                string richTextData = "";
                richTextData += LoginInfo.wLineGrpCompCName + "\r\n";

                if (wIsHiddenPlay == 'Y') {
                    richTextData += Lang.wAgent + ": " + wRefNo + "\r\n";
                } else {
                    richTextData += Lang.wAgent + ": " + AllRollingTranDtlData.FirstOrDefault().wAgentCode + AllRollingTranDtlData.FirstOrDefault().wCardCode + "\r\n";
                }

                
                richTextData += Lang.txtPrintTime + ": " + DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE) + "\r\n";
                richTextData += AllRollingTranDtlData.FirstOrDefault().wChipCode + "/" + AllRollingTranDtlData.FirstOrDefault().wCurrCode + "\r\n";
                richTextData += Lang.txtRollingSummaryPrintTableHeader + "\r\n";

                foreach (GetRollTranDtlByTranNoResult rollDtlData in AllRollingTranDtlData) {
                    if (!IsBySection) {
                        richTextData += rollDtlData.wSeqNo.ToString("000") + "     " +
                            ((DateTime)_localDatetimeConverter.Convert(rollDtlData.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATE_HOURMIN) + " " +
                            ShowNumberInString(rollDtlData.wRolling) +
                            ShowNumberInString(rollDtlData.wRollTranRolling ?? 0) +
                            ShowNumberInString(rollDtlData.wDailyBal) + "\r\n";
                    } else {
                        richTextData += _tmpSeqNo.ToString("000") + "     " +
                            ((DateTime)_localDatetimeConverter.Convert(rollDtlData.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATE_HOURMIN) + " " +
                            ShowNumberInString(rollDtlData.wRolling) +
                            ShowNumberInString(AllRollingTranDtlData.Where(x => x.wRollDateTime <= rollDtlData.wRollDateTime).Sum(x => x.wRolling)) +
                            ShowNumberInString(rollDtlData.wDailyBal) + "\r\n";
                        _tmpSeqNo--;
                    }
                    if (!string.IsNullOrEmpty(rollDtlData.wRemark)) {
                        richTextData += Lang.wRemark + ": " + rollDtlData.wRemark + "\r\n";
                    }
                }
                string promoterRefNo = PromoterRefNoOptLst.Options.Where(opt => opt.Key.Equals(LoginInfo.wCompNo.ToString())).Select(opt => opt.Title).FirstOrDefault();
                if (!string.IsNullOrWhiteSpace(promoterRefNo))
                    richTextData += promoterRefNo + "\r\n";
                rtbPrintContenttxt = richTextData;



                //if (PrintQRCode) {

                //    var _str = selectedRollTran.wAgentCode + "|" + selectedRollTran.wCardCode + "|" + selectedRollTran.wCName;
                //    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                //    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                //    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                //    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                //    BasePrintSlipWithQRCode(rtbPrintContenttxt, _qrCode, AllRollingTranDtlData.FirstOrDefault().wAgentCode + " " + AllRollingTranDtlData.FirstOrDefault().wCardCode, LoginInfo.wPrinterRolling);
                //} else {
                BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
                //}
            }
        }
        private string ShowNumberInString(decimal num) {
            return (num % 10000 == 0) ? Convert.ToInt32(Func.GetValueByBase((decimal)num)).ToString().PadLeft(8) + Lang.global_txtTenk :
                    (Func.GetValueByBase((decimal)num) != 0) ? string.Format("{0:F4}", (Convert.ToDouble(num) / 10000.0)).ToString().TrimEnd('0').PadLeft(8) + Lang.global_txtTenk : string.Empty;

        }
        private bool Save_Checking() {
            //戶口必填
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                return false;
            }

            __PageAgentCodeIn = UcAgentVM.wAgentCodeIn;


            //出碼類
            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtRollChipOpt + ")");
                return false;
            }

            //貨幣
            if (string.IsNullOrEmpty(UcCompanyVM.wCurrCode)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wCurrency + ")");
                return false;
            }

            //結算貨幣
            if (string.IsNullOrEmpty(wSettleCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtSettleCurrCode + ")");
                return false;
            }

            //轉碼卡
            if (CardListData.Count == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                return false;
            }

            //轉碼數 不等於0
            if (CardListData.Sum(x => x.wRolling) == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                return false;
            }

            //OP#40127 一條龍開數時需要輸入出碼人與證件號碼才能SAVE
            if (UcCustomerVM.wCustCName == "") {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtRollBy + ")");
                return false;
            }

            if (wIDNo == "") {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.IDNo + ")");
                return false;
            }

            decimal totalCardRolling = CardListData.Sum(x => x.wRolling);
            //如果有資金來源..轉碼數必須相同...如沒有為普通轉碼而非加彩
            if (wRollSourceAmt > 0) {
                if (totalCardRolling != wRollSourceAmt) {
                    ShowMessage(DialogType.Error, Lang.msgRollingNotEqualSource);
                    return false;
                }
            }

            //如果有資金來源..轉碼數必須相同...如沒有為普通轉碼而非加彩
            if (wDrawNNChipAmount > 0) {
                if (totalCardRolling != wDrawNNChipAmount) {
                    ShowMessage(DialogType.Error, Lang.msgRollingNotEqualSource);
                    return false;
                }
            }

            //如果有資金來源..轉碼數必須相同...如沒有為普通轉碼而非加彩
            if (wDrawPokerChipAmount > 0) {
                if (totalCardRolling != GetRollingPokerAmt(wDrawPokerChipAmount)) {
                    ShowMessage(DialogType.Error, Lang.msgRollingNotEqualSource);
                    return false;
                }
            }

            //資金來源 為空
            if (wRollSourceAmt == 0 && RollingCentreRatio.Count() == 0 && wDrawPokerChipAmount == 0) {
                ShowMessage(DialogType.Error, string.Concat(Lang.txtRollingRatio, Lang.global_txtInvalid));
                return false;
            }

            //泥碼不能與其他來源同時操作
            if (wRollSourceAmt > 0 && wDrawNNChipAmount > 0 && wDrawPokerChipAmount > 0) {
                ShowMessage(DialogType.Error, Lang.txtRollSourceWithDiffChip);
                return false;
            }


            //省市
            if (IsSysEnableNationVM && IsEnableNationVM) {
                string _provinceCode = UcNationVM.EnteredProvince == null ? "" : UcNationVM.EnteredProvince.wCountryCode ?? "";
                if (_provinceCode == "" && // 無入
                    UcAgentVM.AgentData.wNationality == "CHN" && // 要係中國先check
                    (wIsSkipNation == 'N' || wIsSkipNation == '\0')
                    ) {
                    ShowMessage(DialogType.Error, Lang.txtMissingNationErrMsg);
                    return false;
                }
            }



            if (CardListData.Where(q => !string.IsNullOrEmpty(q.wTranType) && string.IsNullOrEmpty(q.wRefTranNo)).Count() > 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtOperateRefNo + ")");
                return false;
            }

            if (!__bInputBtnClicked) {
                ShowMessage(DialogType.Error, Lang.txtInputBtnNotClicked);
                return false;
            }


            //一配一
            if (wIsOneToOneProgram == 'Y') {
                if (GetRollingCenterLst_CR.Sum(s => s.wOldAmt) > GetRollingCenterLst_CR.Sum(s => s.wNewAmt) + wDrawCashAmount + wDrawChipAmount) {
                    if (!ShowDialogMessage_WithAction(Lang.txtIsOneToOneProgramWarning, DialogType.WarningConfirm, FunctionCd, "SAVE_OTO", __PageAgentCodeIn)) {
                        return false;
                    }
                }

                if (CardListData.Where(q => q.wProgramCentreRID > 0).Count() == 0) {
                    if (!ShowDialogMessage_WithAction(Lang.txtIsOneToOneProgramWarning_MissingProgram, DialogType.WarningConfirm, FunctionCd, "SAVE_OTO", __PageAgentCodeIn)) {
                        return false;
                    }
                }

            }

            return true;
        }

        private void BeforeSave() {
            TransferModel pTM = new TransferModel();

            pTM.wMainCompNo = LoginInfo.wCompMainNo;
            pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTM.wMainCounter = LoginInfo.wCounterMain;

            pTM.wCompNo = LoginInfo.wCompNo;
            pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
            pTM.wCounter = LoginInfo.wCounter;

            pTM.wUpdBy = UpdateUserRid;
            pTM.wAuthBy = UpdateAuthRid;
            pTM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            pTM.wCheckGuid = 'Y';
            pTM.wDepositor = UcAgentVM.wAgentCName;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new List<TransferModelDtl>();
            pTM.wSearchOverSea = 'N';
            pTM.wSMSRemark = "";
            pTM.wRateBase = 'D';
            pTM.wCanVoid = 'Y';
            pTM.wIsHiddenPlay = wIsHiddenPlay;

            //是否中了黑名單
            pTM.wIsBlackListTran = CheckIsBlackListTran(UcAgentVM.wAgentCodeIn, null, null);
            TransferCentreModel pTCM = new TransferCentreModel();
            pTCM.pTM = pTM;

            pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();



            string _iouRemark = string.Empty;
            string _iouTypeRemark = string.Empty;

            foreach (var item in IOULst) {
                _iouTypeRemark = "";
                if (item.wTranType == "SO")
                    _iouTypeRemark = "M";
                else if (item.wTranType == "IO")
                    _iouTypeRemark = "U";
                else if (item.wTranType == "CIO")
                    _iouTypeRemark = Lang.RollTypeCodeCIOU;

                _iouRemark = _iouRemark + (string.IsNullOrEmpty(_iouRemark) ? "" : " ") + _iouTypeRemark + "#" + item.wRefNo + " ";
            }


            foreach (var card in CardListData) {
                if (card.wRolling != 0) {
                    Base.BaseService.SetTransferCentreResult cardResult = new Base.BaseService.SetTransferCentreResult();
                    cardResult.wTransferTranType = "ROLLING";
                    cardResult.wTranAgentCode_Display = UcAgentVM.wAgentCode_DisPlay;
                    cardResult.wCurrCode = wCurrCode;
                    cardResult.wCName = UcAgentVM.wAgentCName;
                    cardResult.wCardCode = card.wCardCode;
                    cardResult.wRolling = card.wRolling;
                    cardResult.wRemark = string.Concat((wDrawNNChipAmount > 0 ? (string.Concat(Lang.txtNNChip, (card.wRolling / 10000).ToString(), Lang.tenk) + " ") : ""), _iouRemark, card.wRemark);
                    cardResult.wKey = (wDrawAmount > 0 || ChipTranLst.Count > 0 || IOULst.Count > 0) ? 'Y' : 'N';
                    pTCM.TransferCentreResult.Add(cardResult);
                }
            }

            bool rtn = CreatePopup(typeof(RollsMary.Rolling.View.Popup.PopupRollingTransferCentreView), "ROLLINGCENTRE_ROLLING", pTCM);


            if (rtn) {
                SaveData();
            } else {
                ShowMessage(DialogType.Information, Lang.global_btnCancel);
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                RollingBatchModel rbm = new RollingBatchModel();
                rbm.RollingHdr = new List<RollingHeaderModel>();
                rbm.RollingDtl = new List<RollingDetailModel>();
                if (wIsSkipNation == '\0') wIsSkipNation = 'N';
                rbm.RollingHdr.Add(new RollingHeaderModel() {
                    wTmpRowID = 1,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8).Date,
                    wShift = Convert.ToChar(LoginInfo.wInputShift),
                    wRollDateTime = DateTime.UtcNow.AddHours(8),
                    wChipCode = wChipCode,
                    wCurrCode = wCurrCode,
                    wStatus = 'O',
                    wCustType = 'N',
                    wPlayType = wPlayType,
                    wRateType = RateType,
                    wSettleCurrCode = VisSettleCurrCode == Visibility.Visible ? string.IsNullOrEmpty(wSettleCurrCode) ? "" : wSettleCurrCode : wCurrCode,
                    wUpdBy = (base.UpdateUserRid ?? AssignUpdateUserRid) ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wBatchGuid = curBatchGuid,
                    wIsMthInterestRoll = 'N',
                    wIsLocalCapital = 'N',
                    wIsSkipNation = wIsSkipNation,
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wIsRealCash = wDrawCashAmount != 0 ? "Y" : "N",
                    wRealCashAmt = wDrawCashAmount,
                    wRealChipAmt = wDrawChipAmount,
                    wNNChipAmt = wDrawNNChipAmount,
                    wPokerChipAmt = wDrawPokerChipAmount,
                    wCashAmt = wRollCashAmt,
                    wCapitalAmt = wRollCapitalAmt,
                    wIOUAmt = wRollIOUAmt,
                    wCIOUAmt = wRollCIOUAmt,
                    wMIOUAmt = wRollMIOUAmt,
                    wSetType = (wDrawAmount > 0 || ChipTranLst.Count > 0 || IOULst.Count > 0) ? "KEY" : "NORM",
                    wRemark = wRemark,
                    wIDNo = wIDNo,
                    wCustomerRid = UcCustomerVM.wCustomerRID ?? 0,
                    wDepositor = UcCustomerVM.wCustCName,
                    wIsHiddenPlay = wIsHiddenPlay

                });

                string _iouRemark = string.Empty;
                string _iouTypeRemark = string.Empty;

                foreach (var item in IOULst) {
                    _iouTypeRemark = "";
                    if (item.wTranType == "SO")
                        _iouTypeRemark = "M";
                    else if (item.wTranType == "IO")
                        _iouTypeRemark = "U";
                    else if (item.wTranType == "CIO")
                        _iouTypeRemark = Lang.RollTypeCodeCIOU;

                    _iouRemark = _iouRemark + (string.IsNullOrEmpty(_iouRemark) ? "" : " ") + _iouTypeRemark + "#" + item.wRefNo + " ";
                }

                foreach (GetRollTranDtlByTranNoResult rollData in CardListData) {
                    if (rollData.wRolling != 0) {
                        rbm.RollingDtl.Add(new RollingDetailModel() {
                            wTmpHdrRowID = 1,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wTranRowID = rollData.RowID,
                            wTranNo = rollData.wTranNo ?? "",
                            wCardCode = rollData.wCardCode,
                            wSettleInstantTranNo = "",
                            wRefNoOperate = rollData.wTranType == "OPERATE" ? rollData.wRefTranNo : "",
                            wRefNoForeign = "",
                            wRefNoBPlay = rollData.wTranType == "BPLAY" ? rollData.wRefTranNo : "",
                            wIOURefNo = "",
                            wShowType = "",
                            wTelbSessionID = rollData.wTelbSessionID ?? 0,
                            wRemark =
                                string.Concat(
                                (wDrawNNChipAmount > 0 ? (string.Concat(Lang.txtNNChip, (rollData.wRolling / 10000).ToString(), Lang.tenk) + " ") : "")
                                , (wDrawPokerChipAmount > 0 ? (string.Concat(Lang.txtPokerChipAmt, (rollData.wRolling / 10000).ToString(), Lang.tenk) + " ") : "")
                                , _iouRemark
                                , rollData.wRemark ?? ""),
                            wSetType = rollData.wSetType,
                            wGuid = __Guid,
                            wRolling = rollData.wRolling,
                            wChipType = "A",
                            wIsOperateTran = 'N',
                            wPassShowTypeCheck = 'N',
                            wRollSource = "",
                            wRecordStage = 'I',
                            wProgramCentreRID = (rollData.wProgramCentreRID ?? 0) <= 0 ? null : rollData.wProgramCentreRID

                        });
                    }
                }

                if (ParamIn != null) {
                    if (ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) {
                        rbm.PitRequest = new List<PitRequestModel>() { };
                        rbm.PitRequest.Add(new PitRequestModel() {
                            RowID = ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().ReferRID
                            ,
                            PitTranRequestRID = ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().PitTranRequestRID
                        });
                    }
                }

                #region Nation

                NationModel _nationModel = new NationModel();
                if (IsSysEnableNationVM &&
                    UcAgentVM.AgentData.wIsOtherLineGrp != 'Y' &&
                            (
                                _ProvinceCode_Org != (UcNationVM.EnteredProvince.wCountryCode ?? "") ||
                                _CountyCode_Org != (UcNationVM.EnteredCounty.wCountryCode ?? "") ||
                                _CityCode_Org != (UcNationVM.EnteredCity.wCountryCode ?? "")
                            ) || wIsSkipNation == 'Y') {

                    string _action = "";
                    bool _isNew = false;

                    if (_ProvinceCode_Org == "" && _CountyCode_Org == "" && _CityCode_Org == "")
                        _isNew = true;


                    if (UcNationVM.EnteredProvince != null) {
                        _nationModel.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode;
                        _action = _isNew ? "I" : _ProvinceCode_Org != UcNationVM.EnteredProvince.wCountryCode ? "U" : "";
                    }

                    if (UcNationVM.EnteredCounty != null) {
                        _nationModel.wCountyCode = UcNationVM.EnteredCounty.wCountryCode;
                        _action = _isNew ? "I" : _CountyCode_Org != UcNationVM.EnteredCounty.wCountryCode ? "U" : "";
                    }
                    if (UcNationVM.EnteredCity != null) {
                        _nationModel.wCityCode = UcNationVM.EnteredCity.wCountryCode;
                        _action = _isNew ? "I" : _CityCode_Org != UcNationVM.EnteredCity.wCountryCode ? "U" : "";
                    }

                    if (wIsSkipNation == 'Y')
                        _action = "S";

                    _nationModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    _nationModel.wUpdBy = base.UpdateUserRid ?? 0;
                    _nationModel.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _nationModel.wAuthBy = base.UpdateAuthRid ?? 0;
                    _nationModel.wActionType = _action;
                    _nationModel.wNationality = UcAgentVM.AgentData.wNationality;
                }

                #endregion

                SetRollingBatchRt rt = new SetRollingBatchRt();
                rt.pCompNo = LoginInfo.wCompNo;
                rt.pRollingModel = rbm;
                rt.pAgentCodeIn = UcAgentVM.wAgentCodeIn;
                rt.pBatchGuid = curBatchGuid;
                rt.pNationModel = _nationModel;
                SetRollingBatchRp _rtn = await _repository.SetRollingV2(rt);

                if (_rtn.msg == "OK") {
                    if (!string.IsNullOrEmpty(__Guid)) {
                        __TmpCashAmt = wCashAmt;
                        SendSMSRollingAsync();
                    }

                    wDrawChipAmount = 0;
                    wDrawCashAmount = 0;
                    wDrawNNChipAmount = 0;
                    wDrawPokerChipAmount = 0;

                    LoadInfo(curBatchGuid);
                    LoadData(curBatchGuid);
                    OnSwitchEditCommand();
                    IsEnableHiddenPlay = false;

                    //轉碼後SAVE LOG
                    if (SysInfo.mSysTable.Where(w => w.wItemCode == "ROLLINGCENTRE_POP_RO").Select(s => s.wValue).FirstOrDefault() == "Y") {
                        SaveAgentRelateLog();
                    }

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }

                if (IsSavePrint) {
                    foreach (var item in CardListData) {
                        SavePrintSlip(item);
                    }
                    IsSavePrint = false;

                }

            } catch (Exception ex) {
                //SaveStatus = "Error";                
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.InnerException.Message);

            } finally {
                //SaveStatus = "";
                //__isSaveRolling = false;
                //__ConfirmSave = false;
                IsBusy = false;
            }
        }

        private async void SaveAgentRelateLog() {

            if (AgentRelatedOutstandingLogData != null) {
                SetRollingCentreAgentRelateLogRt rt = new SetRollingCentreAgentRelateLogRt();
                rt.pData = new List<GetRollingCentreAgentRelateLogResult>() {
                new GetRollingCentreAgentRelateLogResult(){
                    wUpdBy = AgentRelatedOutstandingLogData.wUpdBy,
                    wAuthBy = AgentRelatedOutstandingLogData.wAuthBy,
                    wBatchGuid = curBatchGuid,
                    wLogData = JsonConvert.SerializeObject(AgentRelatedOutstandingLogData)
                }
            }.ToArray();

                SetRollingCentreAgentRelateLogRp _rtn = await _repository.SetRollingCentreAgentRelateLogAsync(rt);

                if (_rtn.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            }
        }

        private void LoadData(string pBatchGuid) {

            //存卡/借貸/貸金來源
            LoadHistory(pBatchGuid);

            //存單
            LoadICR(pBatchGuid);

            //轉碼卡
            LoadCardHistory(pBatchGuid);

            //轉碼比例
            LoadRollingCentreRatio(pBatchGuid);
        }

        private void LoadInfo(string pBatchGuid) {

            IsBusy = true;
            try {

                IsEnablePlayType = true;
                IsEnableAgentInfo = false;

                __Guid = GenGuid(__GuidType);

                GetRollingCentreInfoRt _rt = new GetRollingCentreInfoRt() {
                    pBatchGuid = pBatchGuid
                };

                GetRollingCentreInfoRp _a = _repository.GetRollingCentreInfo(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    GetRollingCentreAgentInfoLst = new DataList<GetRollingCentreInfoResult>(_a.wLst);
                    GetRollingCentreInfoResult _info = GetRollingCentreAgentInfoLst.FirstOrDefault();

                    UcAgentVM.wAgentCodeIn = _info.wAgentCodeIn;
                    wRefNo = _info.wRefNo;
                    RateType = _info.wRateType;
                    wRollCombo = _info.wChipCode + "|" + _info.wCurrCode;
                    wSettleCurrCode = _info.wSettleCurrCode;
                    agentStaffName = _info.wAgentStaffName;
                    wMthRate = _info.wFxRate;
                    wRemark = _info.wRemark;
                    wIDNo = _info.wIDNo;
                    wIsOneToOneProgram = _info.wIsOneToOneProgram;
                    UcCustomerVM.wAgentCodeIn = _info.wAgentCodeIn;
                    UcCustomerVM.wCustomerRID = _info.wCustomerRid;
                    UcCustomerVM.wCustCName = _info.wDepositor;
                    wIsHiddenPlay = _info.wIsHiddenPlay;


                    if (GetRollingCentreAgentInfoLst.FirstOrDefault().wCompNo != LoginInfo.wCompNo) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        VisIsViewMode = true;
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _a.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private bool _EnableManualProcessing;
        public bool EnableManualProcessing {
            get {

                return _EnableManualProcessing;
            }
            set {
                Set(() => EnableManualProcessing, ref _EnableManualProcessing, value);

            }

        }

        private void OnSourceProcess(object pObject) {
            if (ShowDialogMessage(Lang.msgAskConfirmUseSource, DialogType.WarningConfirm)) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = "UpdateSource" }, ViewModelCode.ROLLCENTERDTL);
            }
        }


        private async void UpdateSource() {

            string pJson = "[";
            string _msg = string.Empty;
            try {
                IsBusy2 = true;
                foreach (var item in _PendingProcessingLst) {

                    pJson += "{\"RowID\":\"" + item + "\",\"wUpdBy\":" + (UpdateUserRid ?? 0) + "}";
                    if (item != _PendingProcessingLst.Last())
                        pJson += ",";

                }
                pJson += "]";

                SetRollingCentreSourceStatusRt _rt = new SetRollingCentreSourceStatusRt() {
                    jsonString = pJson,
                    BaseJsonString = "{\"TestMode\":0, \"NonceToken\": \"\"}",
                    ReturnResultSet = 'N',
                    bMainCompNo = LoginInfo.wCompMainNo
                };
                _msg = await _repository.SetRollingCentreSourceStatus(_rt);



            } finally {
                IsBusy2 = false;
            }

        }
        private List<long> _PendingProcessingLst;
        public List<long> PendingProcessingLst {
            get {
                if (_PendingProcessingLst == null)
                    _PendingProcessingLst = new List<long>();
                return _PendingProcessingLst;
            }
        }

        private async void LoadHistory(string pBatchGuid) {
            IsBusy = true;
            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid
                };

                LoadExchangeCurr(pBatchGuid);

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);

                decimal? nonProcessedAmt = 0;

                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    GetRollingCenterSourceHistoryRst = _a.wLst.ToList();


                    //左手邊LIST
                    //------------------------------------------------------------------------------------------------------------------
                    List<GetRollingCenterSourceHistoryModel> chipmodelLst = new List<GetRollingCenterSourceHistoryModel>();
                    _PendingProcessingLst = new List<long>();
                    var _Rst = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus != 'V' && (x.wType == "CASH" || x.wType == "CASH_CHIP" || x.wType == "ECHIP_B" || x.wType == "POKER"))
                            .GroupBy(l => new { l.wGuid, l.wStatus })
                            .Select(cl => new {
                                wType = cl.First().wType,
                                wTranType = cl.First().wTranType,
                                wFxRate = cl.First().wFxRate,
                                wRowId = cl.First().RowID,

                                wGuid = cl.First().wGuid,
                                wAgentCode_Display = cl.First().wAgentCode_Display,
                                wCurrCode = cl.First().wCurrCode,
                                wAmount = cl.Sum(c => c.wAmount),
                                wStatus = cl.First().wStatus,
                                wTotSetAmt = cl.Sum(c => c.wTotSetAmt),
                                wNewAmt = cl.Where(q => new string[] { "STORE_C_N", "STORE_CC_N", "STORE_CH_N", "WIN_R_N", "WIN_C_N", "WIN_N", "CASH", "CASH_CHIP", "CHIP_DIS" }.Contains(q.wSourceType)).Sum(c => c.wAmount),
                                wOldAmt = cl.Where(q => new string[] { "STORE_C", "STORE_CC", "STORE_CH", "WIN_R", "WIN_C", "WIN" }.Contains(q.wSourceType)).Sum(c => c.wAmount)
                            }).ToList();

                    foreach (var item in _Rst) {

                        if (item.wType == "ECHIP_B" && item.wTranType == "CR" && item.wStatus == 'O') {
                            nonProcessedAmt += item.wAmount * item.wFxRate;
                            _PendingProcessingLst.Add(item.wRowId);
                        }

                        chipmodelLst.Add(new GetRollingCenterSourceHistoryModel() {
                            wAgentCode_Display = item.wAgentCode_Display,
                            wCurrCode = item.wCurrCode,
                            wGuid = item.wGuid ?? "",
                            wAmount = item.wAmount,
                            wType = GetChipSourceTypeString(item.wGuid),
                            wTotSetAmt = item.wTotSetAmt,
                            wStatus = item.wStatus,
                            wNewAmt = item.wNewAmt,
                            wOldAmt = item.wOldAmt,
                            wHasPrint = GetRollingCenterSourceHistoryRst.Where(q => q.wGuid == item.wGuid && q.wType == "ECHIP_B").Count() > 0

                        });



                    }


                    EnableManualProcessing = nonProcessedAmt < 10000 && nonProcessedAmt > 0;
                    GetRollingCenterLst_CR = chipmodelLst;


                    GetRollingCenterLst_IOU = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus != 'V' && (x.wType == "EIOU" || x.wType == "ESPIOU")).ToList();


                    GetRollingCenterLst_FIOU = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus != 'V' && (x.wType == "FIOU")).ToList();

                    //------------------------------------------------------------------------------------------------------------------

                    //資金來源
                    var GetRollingCenterSourceHistoryRstForDetails = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus == 'O').ToList();

                    if (GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CASH").Any()) {

                        TypeCR = "CASH";
                        wDrawCashAmount = GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CASH").Select(x => x.wAmount).FirstOrDefault();

                    } else if (GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CASH_CHIP").Any()) {

                        TypeCR = "CASH_CHIP";
                        wDrawChipAmount = GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CASH_CHIP").Select(x => x.wAmount).FirstOrDefault();

                    } else if (GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "ECHIP_B").Any()) {

                        TypeCR = "ECHIP_B";

                        List<GetRollingCenterSourceHistoryModel> _Lst = new List<GetRollingCenterSourceHistoryModel>();
                        var _RstChip = GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "ECHIP_B")
                                .GroupBy(l => l.wGuid)
                                .Select(cl => new {
                                    wGuid = cl.First().wGuid,
                                    wAgentCode_Display = cl.First().wAgentCode_Display,
                                    wCurrCode = cl.First().wCurrCode,
                                    wAmount = cl.Sum(c => c.wAmount),
                                    wCurDateTime = cl.First().wCurDateTime

                                }).ToList();


                        foreach (var item in _RstChip) {
                            _Lst.Add(new GetRollingCenterSourceHistoryModel() {
                                wAgentCode_Display = item.wAgentCode_Display,
                                wCurrCode = item.wCurrCode,
                                wGuid = item.wGuid,
                                wAmount = item.wAmount,
                                wType = GetChipSourceTypeString(item.wGuid),
                                wCurDateTime = item.wCurDateTime
                            });
                        }

                        ChipTranLst = new DataList<GetRollingCenterSourceHistoryModel>(_Lst);
                        if (ChipTranLst.Count > 0) {
                            IsEnableTypeCR = false;
                        } else {
                            IsEnableTypeCR = true;
                        }

                    }

                    IOULst = new DataList<GetRollingCenterSourceHistoryResult>(GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "EIOU" || x.wType == "ESPIOU"));

                    SetAmount();


                    VisRtnPoker = GetRollingCenterSourceHistoryRst.Where(q => q.wType == "POKER" && q.wStatus == 'C').Count() > 0;
                }

                RaisePropertyChanged("IsShowBtn");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadExchangeCurr(string pBatchGuid) {
            try {

                GetRollingCentreExchangeCurrRp _u = await _repository.GetRollingCentreExchangeCurrAsync(new GetRollingCentreInfoRt() { pBatchGuid = pBatchGuid });

                if (_u.wRecordCount > 0) {
                    RollingCentreExchangeCurrData = new ObservableCollection<GetRollingCentreExchangeCurrResult>(_u.wLst);
                    VisExchangeCurr = Visibility.Visible;
                } else {
                    VisExchangeCurr = Visibility.Collapsed;
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void LoadAgentExt(string pAgentCodeIn) {
            try {
                //IsBusy = true;
                GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                    pAgentCodeIn = pAgentCodeIn
                };
                GetAgentExtByAgentCodeInRp _rp = await _repository.GetAgentExtByAgentCodeInAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        AgentExtResult = _rp.wLst.FirstOrDefault();

                        //UcNationVM.StartAddressList = new AddressList {
                        //    CountryCode = UcAgentVM.AgentData.wNationality,
                        //    ProvinceCode = AgentExtResult.wProvinceCode,
                        //    CountyCode = AgentExtResult.wCountyCode,
                        //    CityCode = AgentExtResult.wCityCode

                        //};
                        UcNationVM.LoadNationData(UcAgentVM.AgentData.wNationality, AgentExtResult.wProvinceCode, AgentExtResult.wCityCode, AgentExtResult.wCountyCode);

                        _ProvinceCode_Org = AgentExtResult.wProvinceCode;
                        _CountyCode_Org = AgentExtResult.wCountyCode;
                        _CityCode_Org = AgentExtResult.wCityCode;

                        if (UcAgentVM.AgentData.wNationality == "CHN") { UcNationVM.VisDetail = Visibility.Visible; } else { UcNationVM.VisDetail = Visibility.Collapsed; }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private async void LoadRollingCentreRatio(string pBatchGuid) {
            try {
                GetRollingCentreInfoRt _rt = new GetRollingCentreInfoRt() {
                    pBatchGuid = pBatchGuid
                };
                GetRollingCentreRatioRp _rp = await _repository.GetRollingCentreRatioAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        RollingCentreRatio = new ObservableCollection<GetRollingCentreRatioResult>(_rp.wLst);
                        SetAmount();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
            }
        }

        private async void GetRollingCentreSpecialRatioCheck(string pAgentCodeIn) {
            try {
                GetRollingCentreSpecialRatioCheckRt _rt = new GetRollingCentreSpecialRatioCheckRt() {
                    pAgentCodeIn = pAgentCodeIn
                };
                GetRollingCentreSpecialRatioCheckRp _rp = await _repository.GetRollingCentreSpecialRatioCheckAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        SpecialRatioCheck = _rp.wLst.FirstOrDefault().wCount > 0;
                        SetAmount();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
            }
        }

        private async void LoadICR(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryICR_RollingCardRt _rt = new GetRollingCenterSourceHistoryICR_RollingCardRt() {
                    pBatchGuid = pBatchGuid,
                    pRefNo = "",
                    pSourceType = ""

                };

                GetRollingCenterSourceHistoryICR_RollingCardRp _a = await _repository.GetRollingCenterSourceHistoryICR_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    GetRollingCenterLst_CHIPI = _a.wLst.ToList();
                    SelectedGetRollingCenterLst_CHIPI = _a.wLst.FirstOrDefault();
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void LoadCardHistory(string pBatchGuid) {
            //  IsBusy3 = true;
            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                    pWithCheckout = 'Y'
                };

                GetRollingCenterSourceHistory_RollingCardRp _a = await _repository.GetRollingCenterSourceHistory_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {


                    //GetRollingCenterSourceHistory_RollingCardRst = _a.wLst.ToList();


                    List<GetRollingCenterSourceHistoryModel> RollingLst = new List<GetRollingCenterSourceHistoryModel>();
                    var _Rst = _a.wLst;

                    int _SeqNo = 0;
                    CardListData = new DataList<GetRollTranDtlByTranNoResult>();
                    foreach (var item in _a.wLst) {
                        RollingLst.Add(new GetRollingCenterSourceHistoryModel() {
                            wGuid = item.wGuid,
                            wCardCode = item.wCardCode,
                            wTranNo = item.wRefNo,
                            wRolling = item.wRolling ?? 0,
                            wRollingKey = item.wRollingKey ?? 0,
                            wAmount = item.wRolling ?? 0,
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCode_Display = item.wAgentCode_Display,
                            wAgentCode = item.wAgentCode,
                            wAgentCName = item.wAgentCName,
                            wCardStatus = item.wCardStatus.ToString(),
                            wCurrCode = item.wCurrCode,
                            wInDateTime = item.wInDateTime,
                            wOutDateTime = item.wOutDateTime,
                            wType = "ROLLING",
                            IsSuspend = (item.wIsSuspend == "Y"),
                            wCanRtnLastMthRolling = item.wCanRtnLastMthRolling,
                            wIsCheckOutSettle = item.wIsCheckOutSettle.ToString(),
                            wExchangeGuid = item.wExchangeGuid,
                            VisExchangeLogBtn = !string.IsNullOrEmpty(item.wExchangeGuid),
                            VisReExchangeLogBtn = item.wCanReExchange == "Y",
                            wRefNoBPlay = item.wRefNoBPlay,
                            wRefNoForeign = item.wRefNoForeign,
                            wRefNoOperate = item.wRefNoOperate,
                            wProgramName = item.wProgramName

                        });

                        if (item.wCardStatus == 'O' && item.wIsSuspend == "N") {
                            _SeqNo = _SeqNo + 1;

                            CardListData.Add(new GetRollTranDtlByTranNoResult {
                                RowID = item.wRefRid,
                                wCompNo = LoginInfo.wCompNo,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wCardCode = item.wCardCode,
                                wTranNo = item.wRefNo,
                                wTranType = string.IsNullOrEmpty(item.wRefNoOperate) ? "" : "OPERATE",
                                wRefTranNo = string.IsNullOrEmpty(item.wRefNoOperate) ? item.wRefNoBPlay : item.wRefNoOperate,
                                wCashAmt = 0,
                                wCapitalAmt = 0,
                                wIOUAmt = 0,
                                wCIOUAmt = 0,
                                wMIOUAmt = 0,
                                wSetType = "KEY",
                                wIsKeyType = true,
                                wSeqNo = _SeqNo,
                                wRefNoBPlay = item.wRefNoBPlay,
                                wRefNoForeign = item.wRefNoForeign,
                                wRefNoOperate = item.wRefNoOperate,
                                wProgramCentreRID = item.wProgramCentreRID
                            });
                        }
                    }

                    GetRollingCenterSourceHistory_RollingCardLst = RollingLst;


                }



            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                //  IsBusy3 = false;
            }
        }

        private async void LoadProgramCentreAgent(string pAgentCodeIn) {
            IsBusy3 = true;
            try {

                GetProgramCentreAgentRt _rt = new GetProgramCentreAgentRt() {
                    pAgentCodeIn = pAgentCodeIn
                };

                GetProgramCentreAgentRp programCentreRp = await _repository.GetProgramCentreAgentAsync(_rt);
                if (programCentreRp.msg == "OK") {
                    if (programCentreRp.wLst != null && programCentreRp.wLst.Any()) {
                        totalProgramCentres = programCentreRp.wLst.Count();
                        var programCentreAgentLst = new List<GetProgramCentreAgentResult>()
                        { new GetProgramCentreAgentResult() { RowID = 0, ProgramName = string.Empty } };
                        programCentreAgentLst.AddRange(programCentreRp.wLst);

                        //OP#40822 [單場單次] 移除一條龍開數時自動選取PROGRAM
                        //if (CardListData != null && totalProgramCentres == 1) {
                        //    foreach (var card in CardListData) {
                        //        if ((card.wProgramCentreRID == null || card.wProgramCentreRID <= 0) && card.wProgramCentreEnabled)
                        //            card.wProgramCentreRID = programCentreAgentLst[1].RowID;
                        //    }
                        //}
                        ProgramCentreAgentLst = programCentreAgentLst;
                        if (ParamIn.bActionType == ActionType.INSERT && totalProgramCentres > 0) {
                            ShowDialogMessage(Lang.txtAgentHaveProgramCentreMsg, DialogType.Warning);
                        }
                    } else {
                        totalProgramCentres = 0;
                        ProgramCentreAgentLst = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, programCentreRp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy3 = false;
            }
        }

        private async void LoadRollingCentreInOut(string pBatchGuid, string pTranNo) {
            IsBusy6 = true;

            try {

                GetRollingCentreInOutRp _u = await _repository.GetRollingCentreInOutAsync(new GetRollingCentreInOutRt() { pBatchGuid = pBatchGuid, pTranNo = pTranNo });

                if (_u.wRecordCount > 0) {
                    RollingCentreInOut = new ObservableCollection<GetRollingCentreInOutResult>(_u.wLst);
                } else {
                    RollingCentreInOut = new ObservableCollection<GetRollingCentreInOutResult>();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy6 = false;
            }
        }


        private string GetChipSourceTypeString(string pGuid) {
            string rtn = "";
            if (string.IsNullOrEmpty(pGuid))
                rtn = Lang.txtCash;
            else {
                var res = from rs in GetRollingCenterSourceHistoryRst.Where(x => (x.wType == "CASH" || x.wType == "CASH_CHIP" || x.wType == "ECHIP_B" || x.wType == "POKER") && x.wGuid == pGuid)
                          group rs by new { rs.wSourceType } into g
                          select new { wSourceType = g.Key.wSourceType };

                foreach (var item in res) {
                    if (rtn != "")
                        rtn = rtn + "/";

                    rtn = rtn + SourceTypeOptLst.Options.Where(x => x.Key == item.wSourceType).FirstOrDefault().Title;
                }
            }
            return rtn;

        }

        private string GetChipSourceTypeStringByRst(List<GetRollingCenterSourceHistoryResult> pRst) {
            string rtn = "";

            foreach (var item in pRst
                    .Where(x => (x.wType == "CASH" || x.wType == "CASH_CHIP" || x.wType == "ECHIP_B"))) {
                if (rtn != "")
                    rtn = rtn + "/";

                rtn = rtn + SourceTypeOptLst.Options.Where(x => x.Key == item.wSourceType).FirstOrDefault().Title;
            }

            return rtn;

        }


        private void SelectedCardData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            GetRollTranDtlByTranNoResult SelectData = ((GetRollTranDtlByTranNoResult)sender);

            switch (e.PropertyName) {
                case "wRolling":
                    SetRollingAmount();
                    break;
                case "wCardCode":
                    if (CardListData.Where(x => x.wCardCode == SelectData.wCardCode).Count() > 1) {
                        SelectData.wCardCode = "";
                        ShowMessage(DialogType.Warning, Lang.msgRepeatCardCode);
                    }
                    break;
                case "wTranType":

                    if (!SelectData.wIsKeyType) {
                        SelectData.wCardCode = GetCardCode(SelectData.wTranType, SelectData.wCardCode);
                    }
                    //if (SelectData.wTranType == "OPERATE" && string.IsNullOrEmpty(SelectData.wTranNo)) {
                    //    //SelectData.wCardCode = String.Concat("Y", SelectData.wCardCode);
                    //    SelectData.wCardCode = GetCardCode(SelectData.wTranType);
                    //}
                    break;
            }
        }

        private void RemarkEnterSave() {
            RaisePropertyChanged("wRemark");
            Run_Base_Command(CommandLst.SavePrintCommand);
        }

        private void SetSlip(GetRollTranDtlByTranNoResult RollTranDtl) {
            DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();

            rtbPrintContent = new RichTextBox();
            string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
            string _currChipStr = " " + RollTranDtl.wChipCode + "/" + RollTranDtl.wCurrCode;

            if (wIsHiddenPlay == 'Y') {
                richTextData += Lang.wAgent + ": " + wRefNo + "\r\n";
            } else {
                richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
            }


            richTextData += Lang.wRollDateTime + ": " + ((DateTime)_localDatetimeConverter.Convert(RollTranDtl.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";
            if (RollTranDtl.wSetType == "KEY") {

                GetRollingTranDtlByTranNoRt _rt = new GetRollingTranDtlByTranNoRt() {
                    pTranNo = RollTranDtl.wTranNo,
                    pRowID = RollTranDtl.RowID
                };
                GetRollTranDtlByTranNo_PrintRp _u = _repository.GetRollTranDtlByTranNo_Print(_rt);

                if (_u.wRecordCount > 0 && _u.msg == "OK") {

                    GetRollTranDtlByTranNo_PrintResult _printdtl = _u.wLst.FirstOrDefault();
                    string _printAmt = "";
                    if (_printdtl.wCapitalAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(_printdtl.wCapitalAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");
                    if (_printdtl.wCashAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(_printdtl.wCashAmt).ToString(ConstantString.STR_AMT_FORMAT), "C");    // Lang.cashShort
                    if (_printdtl.wIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(_printdtl.wIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");   // IOU
                    if (_printdtl.wCIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(_printdtl.wCIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");    // Lang.ciouShort
                    if (_printdtl.wMIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(_printdtl.wMIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");

                    //PRINT MORE DETAIL HERE
                    richTextData += Lang.wRolling_10K + ": " + _printAmt + _currChipStr + "\r\n";
                } else {
                    richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
                }

            } else {
                richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            }
            richTextData += Lang.wDailyBal + ": " + Func.GetValueByBase(RollTranDtl.wCageDailyBal).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            richTextData += Lang.wGame10K + ": " + Func.GetValueByBase(RollTranDtl.wRollTranRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            string promoterRefNo = PromoterRefNoOptLst.Options.Where(opt => opt.Key.Equals(LoginInfo.wCompNo.ToString())).Select(opt => opt.Title).FirstOrDefault();
            if (!string.IsNullOrWhiteSpace(promoterRefNo))
                richTextData += promoterRefNo + "\r\n";
            FlowDocument myFlowDoc = new FlowDocument();

            rtbPrintContenttxt = richTextData;

            //if (PrintQRCode) {
            //    var _str = selectedRollTran.wAgentCode + "|" + selectedRollTran.wCardCode + "|" + selectedRollTran.wCName;
            //    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            //    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
            //    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
            //    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

            //    BasePrintSlipWithQRCode(rtbPrintContenttxt, _qrCode, RollTranDtl.wAgentCode + " " + RollTranDtl.wCardCode, LoginInfo.wPrinterRolling);
            //} else {
            BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
            //}

            //Print(LoginInfo.wPrinterRolling, _printDoc_PrintPage, _printDoc_EndPrint);
        }

        private void SavePrintSlip(GetRollTranDtlByTranNoResult RollTranDtl) {
            DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();

            rtbPrintContent = new RichTextBox();
            string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
            string _currChipStr = " " + wChipCode + "/" + wCurrCode;


            if (wIsHiddenPlay == 'Y') {
                richTextData += Lang.wAgent + ": " + wRefNo + "\r\n";
            } else {
                richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
            }

            
            richTextData += Lang.wRollDateTime + ": " + ((DateTime)_localDatetimeConverter.Convert(RollTranDtl.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";
            if (RollTranDtl.wSetType == "KEY") {
                string _printAmt = "";
                if (RollTranDtl.wCapitalAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(RollTranDtl.wCapitalAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");
                if (RollTranDtl.wCashAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(RollTranDtl.wCashAmt).ToString(ConstantString.STR_AMT_FORMAT), "C");    // Lang.cashShort
                if (RollTranDtl.wIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");   // IOU
                if (RollTranDtl.wCIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wCIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");    // Lang.ciouShort
                if (RollTranDtl.wMIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wMIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");
                //PRINT MORE DETAIL HERE
                richTextData += Lang.wRolling_10K + ": " + _printAmt + _currChipStr + "\r\n";
            } else {
                richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            }
            richTextData += Lang.wDailyBal + ": " + Func.GetValueByBase(RollTranDtl.wCageDailyBal).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            richTextData += Lang.wGame10K + ": " + Func.GetValueByBase(RollTranDtl.wRollTranRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            string promoterRefNo = PromoterRefNoOptLst.Options.Where(opt => opt.Key.Equals(LoginInfo.wCompNo.ToString())).Select(opt => opt.Title).FirstOrDefault();
            if (!string.IsNullOrWhiteSpace(promoterRefNo))
                richTextData += promoterRefNo + "\r\n";
            FlowDocument myFlowDoc = new FlowDocument();

            rtbPrintContenttxt = richTextData;

            BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);

        }


        private void Reset() {
            //wDrawAmount = 0;
            wDrawCashAmount = 0;
            wDrawChipAmount = 0;
            wDrawNNChipAmount = 0;

            GetRollingCenterLst_CR = new List<GetRollingCenterSourceHistoryModel>();
            SelectedGetRollingCenterLst_CR = new GetRollingCenterSourceHistoryModel();
            GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryICR_RollingCardResult>();
            SelectedGetRollingCenterLst_CHIPI = new GetRollingCenterSourceHistoryICR_RollingCardResult();
            GetRollingCenterLst_IOU = new List<GetRollingCenterSourceHistoryResult>();
            SelectedGetRollingCenterLst_IOU = new GetRollingCenterSourceHistoryResult();
            GetRollingCenterLst_FIOU = new List<GetRollingCenterSourceHistoryResult>();
            SelectedGetRollingCenterLst_FOU = new GetRollingCenterSourceHistoryResult();
            //GetRollingCenterSourceHistory_RollingCardLst = new List<GetRollingCenterSourceHistoryModel>();
            selectedRollCard = new GetRollingCenterSourceHistoryModel();
            ChipTranLst = new DataList<GetRollingCenterSourceHistoryModel>();
            IOULst = new DataList<GetRollingCenterSourceHistoryResult>();
            CardListData = new DataList<GetRollTranDtlByTranNoResult>();
            SelectedCardData = new GetRollTranDtlByTranNoResult();
            TypeCR = "CASH";
            IsEnableTypeCR = true;
            IsEnableHiddenPlay = false;//OP#44927,保密玩

            wCashAmt = 0;
            wCapitalAmt = 0;
            wIOUAmt = 0;
            wCIOUAmt = 0;
            wMIOUAmt = 0;
            wTotalSourceAmt = 0;
            wTotalRollingAmt = 0;

            OnSwitchEditCommand();
        }

        private void SetAmount() {

            //未轉碼--------------------------------------------------

            //SOURCE             
            wCashAmt = ChipTranLst.Select(x => x.wAmount).Sum() + IOULst.Where(x => new string[] { "HOLD_STORE", "TIMELY" }.Contains(x.wSourceType)).Select(x => x.wAmount).Sum();
            wCashAmt = wCashAmt + wDrawAmount;

            wCapitalAmt = IOULst.Where(x => new string[] { "CAPITAL", "CAPITAL_M", "CREDIT", "HOLD_COMM", "MTHINT_M" }.Contains(x.wSourceType)).Select(x => x.wAmount).Sum();

            wIOUAmt = IOULst.Where(x => new string[] { "IOU" }.Contains(x.wSourceType)).Select(x => x.wAmount).Sum();

            wCIOUAmt = IOULst.Where(x => new string[] { "CIO", "POKER" }.Contains(x.wSourceType)).Select(x => x.wAmount).Sum();

            wMIOUAmt = IOULst.Where(x => x.wSourceType == "MTHINT").Select(x => x.wAmount).Sum();
            wSourceAmt = wCashAmt + wCapitalAmt + wIOUAmt + wCIOUAmt + wMIOUAmt;

            //Rolling Source

            wRollCashAmt = wCashAmt;
            wRollCapitalAmt = wCapitalAmt;
            wRollIOUAmt = wIOUAmt;
            wRollCIOUAmt = wCIOUAmt;
            wRollMIOUAmt = wMIOUAmt;
            wRollSourceAmt = wSourceAmt;


            if (IOULst.Count() > 0 && string.IsNullOrEmpty(agentStaffName)) {
                agentStaffName = IOULst.Select(x => x.wBorrower).FirstOrDefault();
            }


            //如果CHECK 到有舊M 未清同指定線組, 所有轉碼為 股本
            if (SpecialRatioCheck) {
                wRollCapitalAmt = wRollCapitalAmt + wRollCashAmt;
                wRollCashAmt = 0;
            }

            //ROUNDING 不同貨幣需要調整致整數
            //食數要順序對扣 I > CI > C > S > MI
            decimal _rounding = SysInfo.ChipList.Where(s => s.wCompNo == LoginInfo.wCompNo && s.wChipCode == wChipCode).Select(x => x.wRollingRounding).FirstOrDefault();

            decimal _NewwSourceAmt = _rounding != 0 ? Math.Floor(wRollSourceAmt / _rounding) * _rounding : wRollSourceAmt;
            decimal _SourceDiff = wRollSourceAmt - _NewwSourceAmt;

            decimal _SumReminder = wRollCashAmt % _rounding + wRollCapitalAmt % _rounding + wRollIOUAmt % _rounding + wRollCIOUAmt % _rounding + wRollMIOUAmt % _rounding;

            //如果有DIFF 轉碼要調整
            if (_SourceDiff > 0) {
                wRollSourceAmt = _NewwSourceAmt;
                if (_SumReminder < _rounding && wSourceAmt > _rounding) {
                    wRollMIOUAmt = Math.Floor(wRollMIOUAmt / _rounding) * _rounding;
                    wRollCapitalAmt = Math.Floor(wRollCapitalAmt / _rounding) * _rounding;
                    wRollCashAmt = Math.Floor(wRollCashAmt / _rounding) * _rounding;
                    wRollCIOUAmt = Math.Floor(wRollCIOUAmt / _rounding) * _rounding;
                    wRollIOUAmt = Math.Floor(wRollIOUAmt / _rounding) * _rounding;
                } else {
                    _SumReminder = Math.Floor(_SumReminder / _rounding) * _rounding;
                    wRollIOUAmt = TrimRollAmtV2(wRollIOUAmt % _rounding, ref _SumReminder) + Math.Floor(wRollIOUAmt / _rounding) * _rounding;
                    wRollCIOUAmt = TrimRollAmtV2(wRollCIOUAmt % _rounding, ref _SumReminder) + Math.Floor(wRollCIOUAmt / _rounding) * _rounding;
                    wRollCashAmt = TrimRollAmtV2(wRollCashAmt % _rounding, ref _SumReminder) + Math.Floor(wRollCashAmt / _rounding) * _rounding;
                    wRollCapitalAmt = TrimRollAmtV2(wRollCapitalAmt % _rounding, ref _SumReminder) + Math.Floor(wRollCapitalAmt / _rounding) * _rounding;
                    wRollMIOUAmt = TrimRollAmtV2(wRollMIOUAmt % _rounding, ref _SumReminder) + Math.Floor(wRollMIOUAmt / _rounding) * _rounding;
                }
            }

            //--------------------------------------------------//--------------------------------------------------//--------------------------------------------------//


            //已轉碼 + 未轉碼

            wRollTotalCashAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "C").Select(x => x.wRollKey).FirstOrDefault();
            wRollTotalCashAmt = wRollTotalCashAmt + wRollCashAmt;

            wRollTotalCapitalAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "S").Select(x => x.wRollKey).FirstOrDefault();
            wRollTotalCapitalAmt = wRollTotalCapitalAmt + wRollCapitalAmt;

            wRollTotalIOUAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "I").Select(x => x.wRollKey).FirstOrDefault();
            wRollTotalIOUAmt = wRollTotalIOUAmt + wRollIOUAmt;

            wRollTotalCIOUAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "CI").Select(x => x.wRollKey).FirstOrDefault();
            wRollTotalCIOUAmt = wRollTotalCIOUAmt + wRollCIOUAmt;

            wRollTotalMIOUAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "MI").Select(x => x.wRollKey).FirstOrDefault();
            wRollTotalMIOUAmt = wRollTotalMIOUAmt + wRollMIOUAmt;

            wRollTotalSourceAmt = wRollTotalCashAmt + wRollTotalCapitalAmt + wRollTotalIOUAmt + wRollTotalCIOUAmt + wRollTotalMIOUAmt;

            //本金 已轉碼 + 未轉碼

            wTotalCashAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "C").Select(x => x.wRollKeyReal).FirstOrDefault();
            wTotalCashAmt = wTotalCashAmt + wCashAmt;

            wTotalCapitalAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "S").Select(x => x.wRollKeyReal).FirstOrDefault();
            wTotalCapitalAmt = wTotalCapitalAmt + wCapitalAmt;

            wTotalIOUAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "I").Select(x => x.wRollKeyReal).FirstOrDefault();
            wTotalIOUAmt = wTotalIOUAmt + wIOUAmt;

            wTotalCIOUAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "CI").Select(x => x.wRollKeyReal).FirstOrDefault();
            wTotalCIOUAmt = wTotalCIOUAmt + wCIOUAmt;

            wTotalMIOUAmt = RollingCentreRatio.Where(q => q.wRollTypeCode == "MI").Select(x => x.wRollKeyReal).FirstOrDefault();
            wTotalMIOUAmt = wTotalMIOUAmt + wMIOUAmt;

            wTotalSourceAmt = wTotalCashAmt + wTotalCapitalAmt + wTotalIOUAmt + wTotalCIOUAmt + wTotalMIOUAmt;



            RaisePropertyChanged("wRemainBalance");
        }

        private decimal GetRollingPokerAmt(decimal wDrawPokerChipAmount) {
            decimal _rounding = SysInfo.ChipList.Where(s => s.wCompNo == LoginInfo.wCompNo && s.wChipCode == wChipCode).Select(x => x.wRollingRounding).FirstOrDefault();

            decimal _NewwSourceAmt = _rounding != 0 ? Math.Floor(wDrawPokerChipAmount / _rounding) * _rounding : wDrawPokerChipAmount;
            decimal _SourceDiff = wRollSourceAmt - _NewwSourceAmt;

            return _NewwSourceAmt;
        }

        private decimal TrimRollAmt(decimal pRollAmt, ref decimal pSourceDiff) {
            if (pRollAmt > 0 && pSourceDiff > 0) {
                if (pRollAmt > pSourceDiff) {
                    pRollAmt = pRollAmt - pSourceDiff;
                    pSourceDiff = 0;
                } else {
                    pSourceDiff = pSourceDiff - pRollAmt;
                    pRollAmt = 0;
                }
            }

            return pRollAmt;
        }

        private decimal TrimRollAmtV2(decimal pRollAmt, ref decimal pSumReminder) {
            if (pRollAmt > 0 && pSumReminder > 0) {
                if (pSumReminder > pRollAmt) {
                    pSumReminder = pSumReminder - pRollAmt;
                } else {
                    pRollAmt = pSumReminder;
                    pSumReminder = 0;
                }
            } else {
                pRollAmt = 0;
            }
            return pRollAmt;
        }

        private void SetRollingAmount() {
            wTotalRollingAmt = 0;
            if (CardListData.Count > 0)
                wTotalRollingAmt = CardListData.Select(x => x.wRolling).Sum();
            RaisePropertyChanged("wRemainBalance");
        }


        private async void GetRollTranDtlListData(string pTranNo) {
            //  __pTranNo = pTranNo;
            IsDtlBusy = true;

            try {
                if (!string.IsNullOrEmpty(pTranNo)) {
                    GetRollingTranDtlByTranNoRt _rt = new GetRollingTranDtlByTranNoRt() {
                        pTranNo = pTranNo
                    };
                    GetRollingTranDtlByTranNoRp _u = await _repository.GetRollingTranDtlByTranNo(_rt);

                    if (_u.wRecordCount > 0 && _u.msg == "OK") {
                        Set_RollTranListData(new ObservableCollection<GetRollTranDtlByTranNoResult>(_u.wLst));
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (RollingTranDtlData != null) {
                            RollingTranDtlData = new ObservableCollection<GetRollTranDtlByTranNoResult>();
                            // __pTranNo = string.Empty;
                        }
                    }
                }
            } finally {
                IsDtlBusy = false;
            }
        }

        private void Set_RollTranListData(ObservableCollection<GetRollTranDtlByTranNoResult> wLst) {
            RollingTranDtlData = wLst;

        }


        private void LoadHistoryDtlByType(string pData, object pRecord) {
            VisCardDtl = Visibility.Collapsed;
            VisEditForm = Visibility.Collapsed;
            VisHistoryDtl = Visibility.Visible;

            //IsBusy4 = true;


            switch (pData) {
                case "CASH":
                    GetRollingCenterSourceHistoryModel _CashRecord = (GetRollingCenterSourceHistoryModel)pRecord;
                    if (GetRollingCenterLst_CR.Count() > 0 && _CashRecord == null) _CashRecord = GetRollingCenterLst_CR.FirstOrDefault();
                    wHistoryTitle = Lang.txtTransferCentre + Lang.txtAgentSummaryDetail;
                    if (_CashRecord != null) {
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == _CashRecord.wGuid && (x.wType == "CASH" || x.wType == "CASH_CHIP" || x.wType == "ECHIP_B")).ToList();
                    } else {
                        this.HistoryDtlLst = new List<GetRollingCenterSourceHistoryResult>();
                    }

                    break;
                case "ECHIP_I":
                    break;
                case "EIOU":
                    GetRollingCenterSourceHistoryResult _EIOURecord = (GetRollingCenterSourceHistoryResult)pRecord;
                    if (GetRollingCenterLst_IOU.Count() > 0 && _EIOURecord == null) _EIOURecord = GetRollingCenterLst_IOU.FirstOrDefault();
                    wHistoryTitle = Lang.txtMarker + Lang.txtAgentSummaryDetail;
                    if (_EIOURecord != null) {
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == _EIOURecord.wGuid && x.wType == "EIOU").ToList();
                    } else {
                        this.HistoryDtlLst = new List<GetRollingCenterSourceHistoryResult>();
                    }
                    break;
                case "FOU":
                    GetRollingCenterSourceHistoryResult _FIOURecord = (GetRollingCenterSourceHistoryResult)pRecord;
                    if (GetRollingCenterLst_FIOU.Count() > 0 && _FIOURecord == null) _FIOURecord = GetRollingCenterLst_FIOU.FirstOrDefault();
                    wHistoryTitle = Lang.txtMarker + Lang.txtAgentSummaryDetail;
                    if (_FIOURecord != null) {
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == _FIOURecord.wGuid && x.wType == "FIOU").ToList();
                    } else {
                        this.HistoryDtlLst = new List<GetRollingCenterSourceHistoryResult>();
                    }
                    break;


            }


            //IsBusy4 = false;

        }


        #region On Func
        private void Call_FinancialCentre(decimal pAmount = 0) {

            if (string.IsNullOrEmpty(wCurrCode) || string.IsNullOrEmpty(wChipCode)) {
                ShowMessage(DialogType.Warning, Lang.msgRequireChipAndCurrCode);
                return;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgInfoPlayTypeRequired);
                return;
            }

            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                    bAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pDisplayType = FinancialDisplayType.ROLLING,
                    wCurrCode = wCurrCode,
                    wRollingBatchGuid = curBatchGuid,
                    wRollingCentrePlayType = "A",
                    wRollingAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    RollingDtl = new TransferRollingModel() { wChipCode = wChipCode, wCurrCode = wCurrCode, wSettleCurrCode = wSettleCurrCode, wIsSkipNation = wIsSkipNation, wRateType = RateType, wMthRate = wMthRate, wRemark = wRemark },
                    bFunctionCd = FunctionCd,
                    bFlowCd = FunctionCd,
                    wAmount = pAmount,
                    RequestRID = (ParamIn != null ? ((ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) ? ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().PitTranRequestRID : 0) : 0),
                    wCustomerRID = UcCustomerVM.wCustomerRID ?? 0,
                    wCustName = UcCustomerVM.wCustCName,
                    wIDNo = wIDNo,
                    wIsHiddenPlay = wIsHiddenPlay

                }, true, ActionType.NONE, false);
            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private void Call_ExchangeCurr() {

            if (!string.IsNullOrEmpty(curBatchGuid) && RollingCentreExchangeCurrData.Where(q => q.wIsSelected == true).Count() > 0) {

                List<RollingCentreRtnCurr_TransferModel> _tranlst = new List<RollingCentreRtnCurr_TransferModel>();

                int _runid = 1;
                foreach (var item in RollingCentreExchangeCurrData.Where(q => q.wIsSelected == true)) {
                    _tranlst.Add(new RollingCentreRtnCurr_TransferModel() {
                        wRunID = _runid,
                        RowID = item.RowID ?? 0
                    });
                    _runid++;
                }

                CreatePopup(typeof(PopupRollingCentreExchangeCurrView), "CALL_EXCHANGECURR_RTN", new ModelBase {
                    bRt = new SetRollingCentreRtnCurrRt() {
                        pBatchGuid = curBatchGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pTransferXML = _tranlst.ToArray(),
                        bNonceToken = "",
                        pTryRun = 'Y'

                    }
                }, false, ActionType.NONE, true);
            } else {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect);
            }
        }

        private void OnAddNewIOUCommand(decimal pAmount = 0, string pMarkerActionType = "IOU") {

            if (string.IsNullOrEmpty(wCurrCode) || string.IsNullOrEmpty(wChipCode)) {
                ShowMessage(DialogType.Warning, Lang.msgRequireChipAndCurrCode);
                return;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgInfoPlayTypeRequired);
                return;
            }

            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2,
                    new FinancialCentreModel() {
                        bAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        bActionType = ActionType.INSERT,
                        bFunctionCd = ViewModelCode.ROLLCENTERDTL,
                        wRollingBatchGuid = curBatchGuid,
                        wRollingCentrePlayType = "A",
                        wRollingAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wCurrCode = wCurrCode,
                        RollingDtl = new TransferRollingModel() { wChipCode = wChipCode, wCurrCode = wCurrCode, wSettleCurrCode = wSettleCurrCode, wIsSkipNation = wIsSkipNation, wRateType = RateType, wMthRate = wMthRate, wRemark = wRemark },
                        wAmount = pAmount,
                        MarkerActionType = pMarkerActionType,
                        wSettleCurrCode = wSettleCurrCode,
                        wRateType = RateType,
                        RequestRID = (ParamIn != null ? ((ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) ? ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().PitTranRequestRID : 0) : 0),
                        wCustomerRID = UcCustomerVM.wCustomerRID ?? 0,
                        wCustName = UcCustomerVM.wCustCName,
                        wIDNo = wIDNo,
                        wIsHiddenPlay = wIsHiddenPlay
                    }, true, ActionType.INSERT, false);

            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private void OnOutsideCommand(object pObject) {

            if (SysInfo.mSysTable.Where(w => w.wItemCode == "ROLLINGCENTRE_POP_RO").Select(s => s.wValue).FirstOrDefault() == "Y") {
                View_RelatedOutstanding(pObject, "OnOutsideCommand");
            } else {
                Run_OnOutsideCommand(pObject);
            }
        }

        private void Run_OnOutsideCommand(object pObject) {

            string pRtnToken = "CounterRollOutSide";
            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = GetRollingCenterLst_IOU.Select(x => x.wRefNo).ToArray();

            CreatePopup(typeof(PopupRollingCentreExchangeView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wRollingKey,
                wRolling = pRecord.wRolling,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst,
                wBatchGuid = curBatchGuid,
                wExchangeType = "CHECKOUT",
                wChipCode = wChipCode,
                wAPlayRefNo = wRefNo

            }, true);
        }


        /// <summary>
        /// 退上月碼...
        /// 只有截數至帳房3號會出現
        /// </summary>
        /// <param name="pObject"></param>
        private void OnReturnLastMonthRollingCommand(object pObject) {
            string pRtnToken = "RollICenterRtnRolling";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            CreatePopup(typeof(PopupRollingCenterRtnRollingView), pRtnToken, new RollingTranModel() {
                wBatchGuid = curBatchGuid,
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wRollingKey,
                wRolling = pRecord.wRolling,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wChipCode = wChipCode
            }, true);

        }

        private void OnCheckOutSettleCommand(object pObject) {
            string pRtnToken = "RollICenterCheckOutSettle";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            CreatePopup("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantV3_ByTranNoView", pRtnToken,
                new ModelBase() {
                    bAgentCodeIn = pRecord.wAgentCodeIn,
                    bRefNo = pRecord.wTranNo,
                    bData = LoginInfo.wYearMth
                }, true);

        }

        private void OnTipsCommand(object pObject) {
            string pRtnToken = "RollICenterTips";


            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            CreatePopup(typeof(PopupRollingCentreTipsView), pRtnToken, new RollingTranModel() {
                wBatchGuid = curBatchGuid,
                wTranNo = pRecord.wTranNo
            }, true);

        }

        private void OnQRCodeCommand(object pObject) {

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                var _str = UcAgentVM.AgentData.wAgentCode + "|" + pRecord.wCardCode + "|" + UcAgentVM.AgentData.wCName;
                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                if (wIsHiddenPlay == 'Y') {
                    BasePrintSlipWithQRCode("", _qrCode, wRefNo, LoginInfo.wPrinterRolling);
                } else {
                    BasePrintSlipWithQRCode("", _qrCode, UcAgentVM.wAgentCode + " " + pRecord.wCardCode, LoginInfo.wPrinterRolling);
                }
                
            }

        }

        private void OnExchangeLogCommand(object pObject) {


            string pRtnToken = "RollingCentreExchangeLog";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            CreatePopup(typeof(View.Popup.PopupRollingCentreExchangeDtlView), pRtnToken, new ModelBase() {
                bType = "EXCHANGELOG",
                bGuid = pRecord.wExchangeGuid
            }, false);

        }

        private void OnReExchangeCommand(object pObject) {
            string pRtnToken = "RollingCentreReExchange";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = GetRollingCenterLst_IOU.Select(x => x.wRefNo).ToArray();

            CreatePopup(typeof(PopupRollingCentreExchangeView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wRollingKey,
                wRolling = pRecord.wRolling,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst,
                wBatchGuid = curBatchGuid,
                wExchangeType = pRecord.wCardStatus == "C" ? "R_CHECKOUT" : "CHECKOUT",
                wChipCode = wChipCode
            }, true);

        }


        private void OnPopChipTranDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetRollingCenterSourceHistoryModel)pRecord).wGuid);
        }

        private void OnReturnPokerChip(object pObject) {
            string pRtnToken = "RollingCentreReturnPokerChip";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            CreatePopup(typeof(PopupRollingCenterPokerView), pRtnToken, new RollingTranModel() {
                wBatchGuid = curBatchGuid,
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wRollingKey,
                wRolling = pRecord.wRolling,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wAPlayRefNo = wRefNo

            }, true);

        }

        private void OnPopCreditDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetRollingCenterSourceHistoryResult)pRecord).wGuid);
        }

        private void OnPopIOUI(object pObject) {
            //CreatePopup_TransferAllTran(((GetRollingCenterSourceHistoryResult)pRecord).wGuid);
            string pRtnToken = "RollICenterIOUI";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            if (pRecord.IsSuspend) {
                OnPopICR(pRecord);

            } else {

                CreatePopup(typeof(PopupRollingCenterChipIView), pRtnToken, new RollingTranModel() {
                    wBatchGuid = curBatchGuid,
                    wAgentCodeIn = pRecord.wAgentCodeIn,
                    wTranNo = pRecord.wTranNo,
                    wAgentCardCodeDisplay = pRecord.wCardCode,
                    wAgentCode_Display = pRecord.wAgentCode_Display,
                    wAgentCode = pRecord.wAgentCode,
                    wRollingKey = pRecord.wRollingKey,
                    wRolling = pRecord.wRolling,
                    wCurrCode = pRecord.wCurrCode,
                    wCName = pRecord.wAgentCName,
                    wRateType = Convert.ToChar(RateType),
                    wShowType = "ICR",
                    wAPlayRefNo = wRefNo

                }, true);
            }
        }

        private void OnPopICR(object pObject) {

            string pRtnToken = "RollICenterICR";

            if (pObject is GetRollingCenterSourceHistoryModel) {




                GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

                GetRollingCenterSourceHistoryICR_RollingCardRt _rt = new GetRollingCenterSourceHistoryICR_RollingCardRt() {
                    pBatchGuid = curBatchGuid,
                    pRefNo = pRecord.wTranNo,
                    pSourceType = "ROLLING"

                };
                GetRollingCenterSourceHistoryICR_RollingCardRp _a = _repository.GetRollingCenterSourceHistoryICR_RollingCard(_rt);

                if (_a.msg == "OK" && _a.wRecordCount == 0 && pRecord.IsSuspend) {
                    Check_ActionCodeProcess("UPDATE", new ModelBase() { bFunctionCd = "SUSPEND", bRefNo = pRecord.wTranNo }, ViewModelCode.POPROLLINGICR);
                } else {
                    CreatePopup(typeof(PopupRollingCenterICRView), pRtnToken, new RollingTranModel() {
                        bAgentCodeIn = pRecord.wAgentCodeIn,
                        wBatchGuid = curBatchGuid,
                        wGuid = pRecord.wGuid,
                        wAgentCodeIn = pRecord.wAgentCodeIn,
                        bRefNo = pRecord.wTranNo,
                        wAgentCardCodeDisplay = pRecord.wCardCode,
                        wAgentCode_Display = pRecord.wAgentCode_Display,
                        wAgentCode = pRecord.wAgentCode,
                        wRollingKey = pRecord.wRollingKey,
                        wRolling = pRecord.wRolling,
                        wCurrCode = pRecord.wCurrCode,
                        wCName = pRecord.wAgentCName,
                        wRateType = Convert.ToChar(RateType),
                        wCardCode = pRecord.wCardCode,
                        wShowType = pRecord.wType,
                        wChipCode = wChipCode,
                        wPitTranRequestRefRID = (ParamIn != null ? ((ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) ? ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().ReferRID : 0) : 0),
                        wPitTranRequestRID = (ParamIn != null ? ((ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) ? ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().PitTranRequestRID : 0) : 0),
                    }, true);
                }


            } else {

                GetRollingCenterSourceHistoryICR_RollingCardResult pRecord = (GetRollingCenterSourceHistoryICR_RollingCardResult)pObject;
                CreatePopup(typeof(PopupRollingCenterICRView), pRtnToken, new RollingTranModel() {
                    bAgentCodeIn = pRecord.wAgentCodeIn,
                    bData = pRecord,
                    wChipCode = wChipCode,
                    wPitTranRequestRefRID = (ParamIn != null ? ((ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) ? ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().ReferRID : 0) : 0),
                    wPitTranRequestRID = (ParamIn != null ? ((ParamIn.bFunctionCd == ViewModelCode.PITREQUESTLST) ? ((GetPitRequestDtlRp)ParamIn.bData).wLst.FirstOrDefault().PitTranRequestRID : 0) : 0)
                }, true);
            }
        }

        private void OnPrintChipICommand(object pObject) {

            GetRollingCenterSourceHistoryICR_RollingCardResult _record = (GetRollingCenterSourceHistoryICR_RollingCardResult)pObject;

            BaseSinglePrint(_record.wICRRefRid, TransferType.CHIP.ToString());


        }

        private void OnPrintChipBCommand(object pObject) {

            GetRollingCenterSourceHistoryModel _record = (GetRollingCenterSourceHistoryModel)pObject;

            base.BasePrint(_record.wGuid, false);


        }

        private void OnPrintExchangeCommand(object pObject) {

            GetRollingCenterSourceHistoryModel _record = (GetRollingCenterSourceHistoryModel)pObject;

            base.BasePrint(_record.wExchangeGuid, false);


        }

        private async void OnAddCard() {
            int _SeqNo = 0;

            if (CardListData.Count > 0) {
                /*Disabled. Should allow blank card code
                if (CardListData.Where(x => x.wCardCode == "" && x.wIsKeyType == false).Any()) {
                    ShowMessage(DialogType.Warning, Lang.msgFillCardNo);
                    return;
                }
                */
                _SeqNo = CardListData.Max(x => x.wSeqNo) + 1;
            }
            //OP#40822 [單場單次] 移除一條龍開數時自動選取PROGRAM
            //bool bProgramCentreDefaultLoaded = ProgramCentreAgentLst != null && ProgramCentreAgentLst.Count() == 2;
            bool bProgramCentreDefaultLoaded = false;
            GetRollTranDtlByTranNoResult NewRst = new GetRollTranDtlByTranNoResult() {
                RowID = 0,
                wCompNo = LoginInfo.wCompNo,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wCardCode = GetCardCode(""),
                wCashAmt = 0,
                wCapitalAmt = 0,
                wIOUAmt = 0,
                wCIOUAmt = 0,
                wMIOUAmt = 0,
                wSetType = "KEY",
                wIsKeyType = false,
                wSeqNo = _SeqNo,
                wRefTranNo = "",
                wProgramCentreRID = bProgramCentreDefaultLoaded ? ProgramCentreAgentLst[1].RowID : 0,
                wProgramCentreEnabled = true
            };

            if (CardListData.Where(q => q.wCardCode == NewRst.wCardCode).Count() == 0) {
                CardListData.Add(NewRst);
            }

            RaisePropertyChanged("CardListData");
        }

        private string GetCardCode(string pTranType, string pPassCardCode = "") {
            string _cardCode = "";
            int _SeqNo = 0;

            if (CardListData.Count > 0) {
                /*Disabled. Should allow blank card code
                if (CardListData.Where(x => x.wCardCode == "" && x.wIsKeyType == false).Any()) {
                    ShowMessage(DialogType.Warning, Lang.msgFillCardNo);
                    return;
                }
                */
                _SeqNo = CardListData.Max(x => x.wSeqNo) + 1;
            }

            List<RollingCardCodeModel> _cardLst = new List<RollingCardCodeModel>();

            foreach (var item in CardListData.Where(q => q.wCardCode != pPassCardCode)) {
                _cardLst.Add(new RollingCardCodeModel {
                    RowID = item.RowID,
                    wCardCode = item.wCardCode,
                    wCompNo = item.wCompNo
                });
            }

            string _pCardType = "";

            if (pTranType == "OPERATE") {
                _pCardType = wCurrCode == "CNY" ? "OPERATE_R" : "OPERATE";
            } else if (wCurrCode == "CNY") {
                _pCardType = "APLAY_CNY";
            }

            GetCardCodeV2Rt _rt = new GetCardCodeV2Rt {
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pCardCodeXML = _cardLst.ToArray(),
                pType = _pCardType
            };

            GetCardCodeV2Rp _a = _repository.GetCardCodeV2(_rt);
            if (_a.msg == "OK" && _a.wRecordCount > 0) {
                GetCardCodeV2Result _rec = _a.wLst.FirstOrDefault();
                _cardCode = _rec.wCardCode;
            }
            return _cardCode;
        }

        private void OnSwitchEditCommand() {
            if (ParamIn.bActionType == ActionType.EDIT) {
                __bInputBtnClicked = false;
                IsEnableHiddenPlay = false;
            }
            VisCardDtl = Visibility.Collapsed;
            VisEditForm = Visibility.Visible;
            VisHistoryDtl = Visibility.Collapsed;


            selectedRollCard = null;
            SelectedGetRollingCenterLst_CR = null;
            SelectedGetRollingCenterLst_CHIPI = null;
            SelectedGetRollingCenterLst_IOU = null;
            SelectedGetRollingCenterLst_FOU = null;
        }

        private void OnDelCardCommand(object pObject) {
            GetRollTranDtlByTranNoResult _rst = (GetRollTranDtlByTranNoResult)pObject;

            CardListData.Remove(CardListData.Where(w => w.wSeqNo == _rst.wSeqNo).FirstOrDefault());

            SetRollingAmount();
            RaisePropertyChanged("CardListData");

        }

        private void _UcCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wRefRID":
                    wIDNo = UcCustomerVM.wIDNo;
                    break;
            }
        }

        private void OnInputSourceCommand() {
            //戶口必填
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                return;
            }

            if (string.IsNullOrEmpty(wCurrCode) || string.IsNullOrEmpty(wChipCode)) {
                ShowMessage(DialogType.Warning, Lang.msgRequireChipAndCurrCode);
                return;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgInfoPlayTypeRequired);
                return;
            }

            if (string.IsNullOrEmpty(wSettleCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                ShowMessage(DialogType.Warning, Lang.msgRequireChipAndCurrCode);
                return;
            }

            __bInputBtnClicked = true;

            if (InputChip > 0) {
                Call_FinancialCentre(InputChip);
            }

            if (InputIOU > 0) {
                OnAddNewIOUCommand(InputIOU, "IOU");
            }

            if (InputHoldStore > 0) {
                OnAddNewIOUCommand(InputHoldStore, "HOLD_STORE");
            }

            if (InputHoldComm > 0) {
                OnAddNewIOUCommand(InputHoldComm, "HOLD_COMM");
            }

            if (InputTimely > 0) {
                OnAddNewIOUCommand(InputTimely, "TIMELY");
            }

            if (InputHoldMAXIOU > 0) {
                OnAddNewIOUCommand(InputHoldMAXIOU, "HOLD_MAXIOU");
            }

            if (InputCash > 0) {
                wDrawCashAmount = InputCash;
            }

            if (InputCashChip > 0) {
                wDrawChipAmount = InputCashChip;
            }

            if (InputNNChip > 0) {
                wDrawNNChipAmount = InputNNChip;
            }

            if (InputPokerChip > 0) {
                wDrawPokerChipAmount = InputPokerChip;
            }

            InputPokerChip = InputNNChip = InputCashChip = InputCash = InputChip = InputIOU = InputHoldStore = InputHoldComm = InputHoldMAXIOU = 0;
        }

        private void OnReturnChipCommand(object pObject) {

            string pRtnToken = "RollingCentreReturnChip";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = GetRollingCenterLst_IOU.Select(x => x.wRefNo).ToArray();


            CreatePopup(typeof(PopupRollingCentreExchangeView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                wAgentCode = UcAgentVM.wAgentCode,
                wCurrCode = wCurrCode,
                wCName = UcAgentVM.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst,
                wBatchGuid = curBatchGuid,
                wExchangeType = "RTNCHIP",
                wCardStatus = pRecord.wCardStatus,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAPlayRefNo = wRefNo
            }, true);
        }

        private void OnReturnIOUCommand(object pObject) {
            string pRtnToken = "RollingCentreReturnIOU";

            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = GetRollingCenterLst_IOU.Select(x => x.wRefNo).ToArray();


            CreatePopup(typeof(PopupRollingCentreExchangeView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                wAgentCode = UcAgentVM.wAgentCode,
                wCurrCode = wCurrCode,
                wCName = UcAgentVM.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst,
                wBatchGuid = curBatchGuid,
                wExchangeType = "RTNIOU",
                wCardStatus = pRecord.wCardStatus,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAPlayRefNo = wRefNo

            }, true);

        }

        private void OnFundProcessingCommand(object pObject) {

            if (SysInfo.mSysTable.Where(w => w.wItemCode == "ROLLINGCENTRE_POP_RO").Select(s => s.wValue).FirstOrDefault() == "Y") {
                View_RelatedOutstanding(pObject, "OnFundProcessingCommand");
            } else {
                Run_OnFundProcessingCommand(pObject);
            }
        }

        private void Run_OnFundProcessingCommand(object pObject) {
            string pRtnToken = "CounterRollOutSide";
            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = GetRollingCenterLst_IOU.Select(x => x.wRefNo).ToArray();

            CreatePopup(typeof(PopupRollingCentreFundProcessingView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wRollingKey,
                wRolling = pRecord.wRolling,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRateType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst,
                wBatchGuid = curBatchGuid,
                wExchangeType = "CHECKOUT",
                wChipCode = wChipCode,
                wAPlayRefNo = wRefNo,

            }, true);

        }

        private void OnShowBtn(object pData) {
            var selectedItem = ((GetRollingCenterSourceHistoryModel)pData);
            selectedItem.wIsSelected = !((GetRollingCenterSourceHistoryModel)pData).wIsSelected;

        }

        private void OnRelatedOutstandingLogCommand() {
            View_RelatedOutstanding(null, "LOG");
        }

        private void OnIsHiddenPlay_Command() {
            if (wIsHiddenPlay == 'Y') {
                wIsHiddenPlay = 'N';
                SearchStr = "一條龍 - 保密玩";
                Check_ActionCodeProcess("ISHIDDENPLAY", new ModelBase { bFunctionCd = ViewModelCode.ROLLCENTERDTL, bType = "wIsHiddenPlay" }, ViewModelCode.ROLLCENTERDTL, null);
                SearchStr = "";
            } 
        }
        #endregion

        private async void SendSMSRollingAsync() {
            GetRollTranDtl_ByGuidRp _rp = await _repository.GetRollTranDtl_ByGuidAsync(new GetRollTranDtl_ByGuidRt {
                pGuid = __Guid
            });

            if (_rp.msg == "OK") {
                if (_rp.wLst.Any()) {
                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    if (__TmpCashAmt != 0) {//skip sms if HiddenPlay
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel {
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            SMSType = SMSTemplateType.SMS_ROLLING_CASH,
                            MainCompNo = LoginInfo.wCompMainNo,
                            ActionType = 'I',
                            RowID = _rp.wLst.Select(s => s.RowID).FirstOrDefault(),
                            pRollingCentreCashAmt = __TmpCashAmt,
                            pUpdBy = (base.UpdateUserRid ?? AssignUpdateUserRid) ?? 0
                        };
                        smsModelList.Add(_smsModel);

                        BaseSetSMS(smsModelList);

                        __TmpCashAmt = 0;
                    }
                }
            }
        }

        private async void LoadAgentProfileConditionSet(string agentCodeIn) {
            IsBeforeMarkerNotify = false;
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                return;
            }

            var _rp = await _repository.GetAgentProfileConditionSetByAgentCodeIn(new GetAgentProfileConditionSetByAgentCodeInRt { pAgentCodeIn = agentCodeIn });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    IsBeforeMarkerNotify = _rp.wLst[0].IsBeforeMarkerNotify == "Y" ? true : false;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }

        private async void LoadAgentProfileOverdueMarkerSet(string agentCodeIn) {
            IsCashInRolling = false;
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                return;
            }
            if (!IsFlow) {
                var _rp = await _repository.GetAgentOverdueMarkerSummaryByAgentCodeIn(new GetAgentOverdueMarkerSummaryByAgentCodeInRt { pAgentCodeIn = agentCodeIn });
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        IsCashInRolling = (_rp.wLst[0].IsCashInRolling == "Y");
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private void PrintRollDtlLstBySection(object pRecord) {
            CollectionViewGroup _rtn = pRecord as CollectionViewGroup;
            ObservableCollection<GetRollTranDtlByTranNoResult> RollDtlLstBySection = new ObservableCollection<GetRollTranDtlByTranNoResult>();
            foreach (var item in _rtn.Items) {
                RollDtlLstBySection.Add(item as GetRollTranDtlByTranNoResult);
            }
            SetSlipMulti(RollDtlLstBySection, true);
        }

        //2020-02-19 客人名稱名稱中客人黑名單時需要彈出提示並顯示
        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist, bool isAddNew) {
            var _rp = await _repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
            if (_rp.msg == "OK") {
                //記錄有提示的黑名單
                List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                bool _isMatch = (_rp.wLst != null && _rp.wLst.Count() > 0);
                if (isAddNew) {
                    AddBlackListMatch(pChecklist[0].LogType, pChecklist[0].AgentCodeIn, pChecklist[0].CustomerRID, pChecklist[0].CustName, _isMatch);
                }
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    foreach (var item in _rp.wLst) {
                        string _blackListType = "";
                        _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;

                        byte[] pbyte = null;
                        if (item.PhotoData != null) {
                            //pbyte = item.PhotoData.Bytes;
                            pbyte = item.PhotoData.ToArray();
                        }
                        _BlackListItem.Add(new BlackListItem() {
                            BlackListName = item.BlackListName,
                            BlackListType = _blackListType,
                            BlackListCompName = item.BlackListCompName,
                            IDNo = item.IDNo,
                            IDTypeName = item.IDTypeName,
                            BirthDate = item.BirthDate,
                            IsMatchBirthDate = item.IsMatchBirthDate,
                            IsMatchIDNo = item.IsMatchIDNo,
                            IsMatchName = item.IsMatchName,
                            Remark = item.Remark,
                            //Photo = _image,
                            PhotoByte = pbyte,
                            PhotoGuid = item.PhotoUUID
                        });
                    }

                    Messenger.Default.Send(new BlackLstMessage {
                        Title = Lang.txtBalckLst,
                        BlackList = _BlackListItem
                    });
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        /// <summary>
        /// 記錄現時的戶口是否中了黑名單
        /// </summary>
        private void AddBlackListMatch(string pLogType, string pAgentCodeIn, long? pCustomerRID, string pCustName, bool pIsMatch) {
            BlackListMatchModel _item = __blackListMatchList.Where(s => s.pLogType == pLogType && s.pAgentCodeIn == pAgentCodeIn && s.pCustomerRID == pCustomerRID && s.pCustName == pCustName).FirstOrDefault();
            if (_item != null) {
                __blackListMatchList.Remove(_item);
            }
            __blackListMatchList.Add(new BlackListMatchModel() {
                pLogType = pLogType,
                pAgentCodeIn = pAgentCodeIn,
                pCustomerRID = pCustomerRID,
                pCustName = pCustName,
                IsMatch = pIsMatch
            });
        }

        /// <summary>
        /// Check是否黑名單記錄
        /// </summary>
        /// <param name="pAgentCodeIn"></param>
        /// <returns></returns>
        private bool CheckIsBlackListTran(string pAgentCodeIn, long? pCustomerRID, string pCustName) {
            if (__blackListMatchList.Where(s => s.pLogType == "AGENT" && s.pAgentCodeIn == pAgentCodeIn && s.IsMatch == true).Count() > 0) {
                return true;
            }

            return false;
        }

        private void View_RelatedOutstanding(object pObject, string pPageActionType) {

            string _isSkip = "N";
            _isSkip = _baserepository.GetIsSkipAgentRelatedOutstandingAuthRight(LoginInfo.wUserRid ?? 0, this.FunctionCd);
            Set_FunctionEvent("SKIP_AUTH", _isSkip ?? "N", typeof(string));

            Check_ActionCodeProcess(ActionType.SEARCH.ToString(),
                new ModelBase() {
                    bFunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING
                , bRefNo = wRefNo
                , bAgentCodeIn = UcAgentVM.wAgentCodeIn
                , bEnquiryAgentCodeIn = UcAgentVM.wAgentCodeIn
                , bData = pObject
                , bPageActionType = pPageActionType
                },
                ViewModelCode.AGENTRELATEDOUTSTANDING, Authorized);
        }





        #endregion


    }
}
