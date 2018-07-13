using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View.Popup;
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
        private string __Guid = "";
        private string __GuidType = "CRL"; // CRL | BRL | TRL |TBR
        private string _ProvinceCode_Org = "";
        private string _CountyCode_Org = "";
        private string _CityCode_Org = "";
        private int CardSeq = 0;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLCENTERDTL;

            this.TitleName = "";
            base.Set_ViewModel();


        }



        #region getter & setting
        private bool _isEnableChipCode;
        public bool isEnableChipCode {
            get { return _isEnableChipCode; }
            set { Set(() => isEnableChipCode, ref _isEnableChipCode, value); }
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

        private decimal _wDrawAmount = 0;

        public decimal wDrawAmount {
            get { return _wDrawAmount; }
            set {
                Set(() => wDrawAmount, ref _wDrawAmount, value);
                SetAmount();
            }
        }

        private decimal _wTotalSourceAmt = 0;

        public decimal wTotalSourceAmt {
            get { return _wTotalSourceAmt; }
            set {
                Set(() => wTotalSourceAmt, ref _wTotalSourceAmt, value);
            }
        }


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

        private char _wSetType;

        public char wSetType {
            get { return _wSetType; }
            set {
                Set(() => wSetType, ref _wSetType, value);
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

        private string _wSettleCurrCode = "";
        public string wSettleCurrCode {
            get { return _wSettleCurrCode; }
            set {
                Set(() => wSettleCurrCode, ref _wSettleCurrCode, value);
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
        private UcCompanyViewModel _UcCompanyCurrVM;

        public UcCompanyViewModel UcCompanyCurrVM {
            get {
                if (_UcCompanyCurrVM == null) {
                    _UcCompanyCurrVM = new UcCompanyViewModel();

                    _UcCompanyCurrVM.IsShowLocation = false;
                    _UcCompanyCurrVM.IsShowComp = false;
                    _UcCompanyCurrVM.IsShowCage = false;
                    _UcCompanyCurrVM.IsShowDropDownComp = true;
                    _UcCompanyCurrVM.IsShowAllCurrency = false;
                    _UcCompanyCurrVM.IsShowCurrCode = true;
                    _UcCompanyCurrVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyCurrVM.wCurrCode = LoginInfo.wCurrCode;
                    _UcCompanyCurrVM.IsCurrCodeEnabled = false;
                }
                return _UcCompanyCurrVM;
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
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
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
                    UcCompanyCurrVM.wCurrCode = value.wCurrCode;
                    wChipCode = value.wChipCode;
                }

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " SelectedRollCombo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private List<CurrencyModel> _SettleCurrCodeList;
        public List<CurrencyModel> SettleCurrCodeList {
            get {
                return _SettleCurrCodeList;
            }

            set {
                Set(() => SettleCurrCodeList, ref _SettleCurrCodeList, value);
            }
        }


        /* Disabled. Not in used.
        private string _wRefTranNo = "";
        public string wRefTranNo {
            get { return _wRefTranNo; }
            set {

                Set(() => wRefTranNo, ref _wRefTranNo, value);
                if (!string.IsNullOrEmpty(wRefTranNo))
                    LoadAgentInfo(UcAgentVM.wAgentCodeIn, "", wRefTranNo, 'O', "");

            }
        }
        */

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
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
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

        private string _wRollCombo = "";// LoginInfo.wCurrCode + "|" + LoginInfo.wCurrCode;
        public string wRollCombo {
            get { return _wRollCombo; }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);

                if (RollComboLst.Where(q => q.wRollCombo == wRollCombo).Any()) {
                    SelectedRollCombo = RollComboLst.Where(q => q.wRollCombo == wRollCombo && q.wPlayType == (wPlayType ?? "")).FirstOrDefault();

                    //mRollCombo, wSettleCurrCode, 韓人揀果個交易貨幣要睇返呢個feild

                    if (SysInfo.RollCombo != null && !string.IsNullOrEmpty(wRollCombo)) {
                        string[] wSettleCurrCodeList = SysInfo.RollCombo.Where(r => r.wRollCombo == wRollCombo).FirstOrDefault().wSettleCurrCode.Split(',');
                        SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode)).ToList();
                    }

                    RaisePropertyChanged("UcCompanyCurrVM");
                    RaisePropertyChanged("wChipCode");
                    RaisePropertyChanged("SettleCurrCodeList");


                    if (IsEnableSettleCurrCode) {
                        wSettleCurrCode = _UcCompanyCurrVM.wCurrCode;
                    }
                    RaisePropertyChanged("wSettleCurrCode");

                }

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wRollCombo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private bool _IsSavePrint = false;
        public bool IsSavePrint { get { return _IsSavePrint; } set { Set(() => IsSavePrint, ref _IsSavePrint, value); } }

        private bool _IsLoadFromAgent = true;
        public bool IsLoadFromAgent { get { return _IsLoadFromAgent; } set { Set(() => IsLoadFromAgent, ref _IsLoadFromAgent, value); } }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    //_UcAgentVM.isUseCardCode = true;
                    _UcAgentVM.IsShowAgentRemark = false;
                    _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData" || e.PropertyName == "wCardCode") {
                if (UcAgentVM.IsLoadingAgentInfo && e.PropertyName == "wCardCode") {
                    return;
                } else {
                    UcAgentVM.IsLoadingAgentInfo = false;
                }
                String _ucAgentVM_AgentData_wAgentCodeIn = UcAgentVM.AgentData == null ? "" : UcAgentVM.AgentData.wAgentCodeIn;
                Reset();
                if (string.IsNullOrEmpty(curBatchGuid) && !string.IsNullOrEmpty(_ucAgentVM_AgentData_wAgentCodeIn)) {

                    wIsSkipNation = 'N';
                    _ProvinceCode_Org = "";
                    _CountyCode_Org = "";
                    _CityCode_Org = "";
                    UcNationVM.StartAddressList = new AddressList {
                        CountryCode = string.Empty,
                        CityCode = string.Empty,
                        CountyCode = string.Empty,
                        ProvinceCode = string.Empty
                    };
                    UcNationVM.VisDetail = Visibility.Collapsed;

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

                    //SearchByRollingTranData();
                    if (!string.IsNullOrEmpty(_ucAgentVM_AgentData_wAgentCodeIn) && IsLoadFromAgent)
                        /*Disabled as it is misbehaviour
                        LoadAgentInfo(UcAgentVM.AgentData.wAgentCodeIn, curBatchGuid, "", 'O', "");
                        */
                        //reset
                        IsLoadFromAgent = true;
                }
            }

            if (new string[] { "AgentData", "wAgentCodeIn", "wCardCode", "wRealCardCode" }.Contains(e.PropertyName)) {
                //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " UcAgentVM_PropertyChanged " + e.PropertyName + "  " + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

                LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n Process : ", " UcAgentVM_PropertyChanged ", e.PropertyName) +
                    string.Concat("\r\n Log Guid : ", __Guid) +
                    string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                    "\r\n"
                    );
            }


        }


        private char _wIsSkipNation = 'N';
        public char wIsSkipNation {
            get { return _wIsSkipNation; }
            set {
                Set(() => wIsSkipNation, ref _wIsSkipNation, value);
            }
        }

        private char _RateType = 'D';
        public char RateType {
            get { return _RateType; }
            set {
                Set(() => RateType, ref _RateType, value);
                AllowWithDraw = (RateType == 'D');
                VisICRSource = (RateType == 'D');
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

        private string __ATARefNo = "";
        public string ATARefNo {
            get { return __ATARefNo; }
            set {
                Set(() => ATARefNo, ref __ATARefNo, value);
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
                        AgentExtResult.wProvinceCode = "";
                        AgentExtResult.wProvinceDesc = "";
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


        private List<GetRollingCenterSourceHistoryResult> _GetRollingCenterSourceHistoryRst;
        public List<GetRollingCenterSourceHistoryResult> GetRollingCenterSourceHistoryRst {
            get {
                if (_GetRollingCenterSourceHistoryRst == null)
                    _GetRollingCenterSourceHistoryRst = new List<GetRollingCenterSourceHistoryResult>();
                return _GetRollingCenterSourceHistoryRst;
            }
            set {
                Set(() => GetRollingCenterSourceHistoryRst, ref _GetRollingCenterSourceHistoryRst, value);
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

                    GetRollTranDtlListData(value.wRefNo);
                    SelectedCardCode = value.wCardCode;
                }
                // }
            }
        }

        private ObservableCollection<GetRollTranDtlByTranNoResult> _RollingTranDtlData;
        public ObservableCollection<GetRollTranDtlByTranNoResult> RollingTranDtlData {
            get { return _RollingTranDtlData; }
            set { Set(() => RollingTranDtlData, ref _RollingTranDtlData, value); }
        }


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

        private DataList<GetRollingCenterSourceHistoryResult> _ChipILst;
        public DataList<GetRollingCenterSourceHistoryResult> ChipILst {
            get {
                if (_ChipILst == null)
                    _ChipILst = new DataList<GetRollingCenterSourceHistoryResult>();
                return _ChipILst;
            }
            set {
                Set(() => ChipILst, ref _ChipILst, value);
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

        private GetRollingCentreInfoResult _SelectedGetRollingCentreAgentInfo;
        public GetRollingCentreInfoResult SelectedGetRollingCentreAgentInfo {
            get {
                if (_SelectedGetRollingCentreAgentInfo == null)
                    _SelectedGetRollingCentreAgentInfo = new GetRollingCentreInfoResult();
                return _SelectedGetRollingCentreAgentInfo;
            }
            set {

                // if (value != null && _SelectedGetRollingCentreAgentInfo != value) {

                // }
                Set(() => SelectedGetRollingCentreAgentInfo, ref _SelectedGetRollingCentreAgentInfo, value);
                Reset();
                SetAgent(SelectedGetRollingCentreAgentInfo);
                if (SelectedGetRollingCentreAgentInfo.RowID == 0 || string.IsNullOrEmpty(SelectedGetRollingCentreAgentInfo.wChipCode) || string.IsNullOrEmpty(SelectedGetRollingCentreAgentInfo.wCurrCode)) {
                    IsEnableAgentInfo = true;
                } else {
                    IsEnableAgentInfo = false;
                }
            }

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

        private string _SelectedCardCode;
        public string SelectedCardCode { get { return _SelectedCardCode; } set { Set(() => SelectedCardCode, ref _SelectedCardCode, value); } }

        public bool _IsEnableSettleCurrCode = false;
        public bool IsEnableSettleCurrCode {
            get { return _IsEnableSettleCurrCode; }
            set {
                Set(() => IsEnableSettleCurrCode, ref _IsEnableSettleCurrCode, value);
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
                    _Call_FinancialCentreCommand = new RelayCommand(Call_FinancialCentre);
                return _Call_FinancialCentreCommand;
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
                    _AddNewIOUCommand = new RelayCommand(OnAddNewIOUCommand);
                //_AddNewIOUCommand = new RelayCommand(OnOutsideCommand);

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

        /*Disabled. Not in used.
        private ICommand _getBatchCommand;
        public ICommand GetBatchCommand {
            get {
                if (_getBatchCommand == null) {
                    _getBatchCommand = new RelayCommand<object>((param) => OnGetBatchCommand((param as string)));
                }
                return _getBatchCommand;
            }
        }
        */

        private ICommand _AddCapitalCommand;
        public ICommand AddCapitalCommand {
            get {
                if (_AddCapitalCommand == null) {
                    _AddCapitalCommand = new RelayCommand(() => OnAddCapitalCommand());
                }
                return _AddCapitalCommand;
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
            VisSettleCurrCode = IsEnableSettleCurrCode ? Visibility.Visible : Visibility.Collapsed;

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

            _UcCompanyCurrVM = null;

            ResetAgent();

            wShowType = "";

            /*Disable for not using ParamIn.bdata
            if (ParamIn.bActionType == ActionType.EDIT) {

                if (ParamIn.bData is GetCounterRollingRollTranResult) {
                    IsEnableAgentInfo = false;
                    GetCounterRollingRollTranResult GetCounterRollingRollTranRst = (GetCounterRollingRollTranResult)ParamIn.bData;
                    curBatchGuid = GetCounterRollingRollTranRst.wBatchGuid;
                    //LoadData(GetRollingCenterLstRst.wBatchGuid);

                    LoadAgentInfo(GetCounterRollingRollTranRst.wAgentCodeIn, GetCounterRollingRollTranRst.wBatchGuid, "", 'O', "");

                } else if (ParamIn.bData is GetCounterRollingRollTranResult) {

                    LoadRollingBatchGuidByTranNo(((GetCounterRollingRollTranResult)ParamIn.bData).wTranNo, "ROLLING", ((GetCounterRollingRollTranResult)ParamIn.bData).wAgentCodeIn);

                } else if (ParamIn.bData is GetRollingCenterLstResult) {
                    IsEnableAgentInfo = false;
                    GetRollingCenterLstResult pLstResult = ParamIn.bData as GetRollingCenterLstResult;
                    curBatchGuid = pLstResult.wBatchGuid;
                    ATARefNo = pLstResult.wRefNo;
                    LoadAgentInfo(pLstResult.wAgentCodeIn, pLstResult.wBatchGuid, "", 'O', "");
                } else if (ParamIn.bData is GetCounterRollingPrincipalDtlForRollingCentreResult) {
                    IsEnableAgentInfo = false;
                    GetCounterRollingPrincipalDtlForRollingCentreResult pLstResult = ParamIn.bData as GetCounterRollingPrincipalDtlForRollingCentreResult;
                    curBatchGuid = pLstResult.wBatchGuid;
                    LoadAgentInfo(pLstResult.wAgentCodeIn, pLstResult.wBatchGuid, "", 'O', "");
                }
            } else if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bFunctionCd == ViewModelCode.AGENT_SUMMARY) {
                UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                UcAgentVM.wIsEnabled = false;
                    }
            */

            switch (ParamIn.bActionType) {
                case ActionType.EDIT:
                    ATARefNo = ParamIn.bRefNo;
                    LoadAgentInfo(ParamIn.bGuid);
                    this.TitleName = wViewTitle = Lang.typeROLLCENTERDTL_Core_EDIT;
                    break;
                case ActionType.HISTORY:
                    ATARefNo = ParamIn.bRefNo;
                    LoadAgentInfo(ParamIn.bGuid);
                    this.TitleName = wViewTitle = Lang.typeROLLCENTERDTL_Core_EDIT;
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    break;
                case ActionType.INSERT:
                    curBatchGuid = GenGuid(__GuidType);
                    //for creating new rollingcentre when other viewmodel passes agentcodein to this viewmodel
                    this.TitleName = wViewTitle = Lang.typeROLLCENTERDTL_Core_INSERT;
                    if (ParamIn.bFunctionCd == ViewModelCode.ROLLCENTERLST) {
                        UcAgentVM.wIsEnabled = true;
                    }
                    UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    break;
            }

            base.Preload();
        }

        private void LoadData(string pBatchGuid) {


            LoadHistory(pBatchGuid);
            LoadICR(pBatchGuid);
            LoadCardHistory(pBatchGuid);

        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        public override void Run_SaveCommand() {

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

            TransferCentreModel pTCM = new TransferCentreModel();
            pTCM.pTM = pTM;

            pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

            foreach (var card in CardListData) {
                Base.BaseService.SetTransferCentreResult cardResult = new Base.BaseService.SetTransferCentreResult();
                cardResult.wTransferTranType = "ROLLING";
                cardResult.wTranAgentCode_Display = UcAgentVM.wAgentCode_DisPlay;
                cardResult.wCurrCode = UcCompanyVM.wCurrCode;
                cardResult.wCName = UcAgentVM.wAgentCName;
                cardResult.wCardCode = card.wCardCode;
                cardResult.wRolling = card.wRolling;
                cardResult.wKey = 'Y';
                pTCM.TransferCentreResult.Add(cardResult);
            }

            bool rtn = CreatePopup(typeof(RollsMary.Rolling.View.Popup.PopupRollingTransferCentreView), "COUNTERROLLINGCHECKOUT", pTCM);


            if (rtn) {
                SaveData();
            } else {
                ShowMessage(DialogType.Information, Lang.global_btnCancel);
            }

        }
        public override bool Before_SaveCommand() {

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                return false;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtRollChipOpt + ")");
                return false;
            }

            if (string.IsNullOrEmpty(UcCompanyVM.wCurrCode)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wCurrency + ")");
                return false;
            }

            if (string.IsNullOrEmpty(wSettleCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtSettleCurrCode + ")");
                return false;
            }

            if (wDrawAmount == 0 && ChipTranLst.Count == 0 && IOULst.Count == 0) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissingRollSource);
                return false;
            }


            if (CardListData.Count == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                return false;
            }

            if (CardListData.Sum(x => x.wRolling) == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                return false;
            }

            if (CardListData.Sum(x => x.wRolling) != (wDrawAmount + ChipTranLst.Sum(x => x.wAmount) + IOULst.Sum(x => x.wAmount))) {
                ShowMessage(DialogType.Error, Lang.msgRollingNotEqualSource);
                return false;
            }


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


            return base.Before_SaveCommand();
        }

        #endregion


        #region Private function
        private void RemarkEnterSave() {
            RaisePropertyChanged("wRemark");
            Run_Base_Command(CommandLst.SavePrintCommand);
        }

        private async void LoadAgentExt(string AgentCodeIn) {
            try {
                //IsBusy = true;
                GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                    pAgentCodeIn = AgentCodeIn
                };
                GetAgentExtByAgentCodeInRp _rp = await _repository.GetAgentExtByAgentCodeInAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        AgentExtResult = _rp.wLst.FirstOrDefault();

                        UcNationVM.StartAddressList = new AddressList {
                            CountryCode = UcAgentVM.AgentData.wNationality,
                            ProvinceCode = AgentExtResult.wProvinceCode,
                            CountyCode = AgentExtResult.wCountyCode,
                            CityCode = AgentExtResult.wCityCode

                        };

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

        private void SearchByRollingTranData() {
            String _ucAgentVM_AgentData_wAgentCodeIn = UcAgentVM.AgentData == null ? "" : UcAgentVM.AgentData.wAgentCodeIn;

            IsEnablePlayType = true;
            IsEnableRollCombo = true;
            wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");

            if (ParamIn is Model.RollingModel) {
                if (((Model.RollingModel)ParamIn).bFlowCd == "GroupMarker")
                    wShowType = "BG";
            }
            //wOperateRefNo = "";
            //wForeignRefNo = "";
            wBPlayRefNo = "";

            if (ParamIn is Model.RollingModel) {
                //Assign Back BPlay RefNo & Chip
                if (((Model.RollingModel)ParamIn).bFlowCd == "BPlay" || ((Model.RollingModel)ParamIn).bFlowCd == "TelebetB") {
                    wBPlayRefNo = ((Model.RollingModel)ParamIn).wBPlayRefNo;
                    wRollCombo = ((Model.RollingModel)ParamIn).wChipCode + "|" + ((Model.RollingModel)ParamIn).wCurrCode;
                }
            }


            //if (RollingTranDtlData != null)
            //    Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
            //    (ThreadStart)delegate () {
            //        RollingTranDtlData.Clear();
            //    }
            //);


            //       }
            //}
        }

        private async void LoadAgentInfo(string pBatchGuid) {

            IsBusy = true;
            try {

                IsEnablePlayType = true;
                IsEnableRollCombo = true;

                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");
                wBPlayRefNo = "";

                GetRollingCentreInfoRt _rt = new GetRollingCentreInfoRt() {
                    pBatchGuid = pBatchGuid
                };

                GetRollingCentreInfoRp _a = await _repository.GetRollingCentreInfoAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    //IsEnableAgentInfo = false;

                    //List<GetRollingCentreInfoResult> _list = new List<GetRollingCentreInfoResult>();
                    //foreach (var item in _a.wLst) {
                    //    if (!_list.Where(x => x.wBatchGuid == item.wBatchGuid).Any()) {
                    //        //item.wCardCode = GetCardCode(_a.wLst.Where(x => x.wBatchGuid == item.wBatchGuid).ToList());
                    //        _list.Add(item);
                    //    }
                    //}

                    GetRollingCentreAgentInfoLst = new DataList<GetRollingCentreInfoResult>(_a.wLst);
                    IsLoadFromAgent = false;
                    UcAgentVM.wAgentCodeIn = GetRollingCentreAgentInfoLst.FirstOrDefault().wAgentCodeIn;
                    SelectedGetRollingCentreAgentInfo = GetRollingCentreAgentInfoLst.Where(x => (x.wBatchGuid == pBatchGuid || string.IsNullOrEmpty(pBatchGuid))).FirstOrDefault();
                    ATARefNo = SelectedGetRollingCentreAgentInfo.ATARefNo;
                    //SetAgent(SelectedGetRollingCentreAgentInfo);

                } else {
                    IsEnableAgentInfo = true;
                    GetRollingCentreAgentInfoLst = new DataList<GetRollingCentreInfoResult>();
                    //  curBatchGuid = GenGuid(__GuidType);

                    OnAddCapitalCommand();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        /*
        private string GetCardCode(List<GetRollingCentreInfoResult> pRecord) {
            string _cardCode = "";
            foreach (var item in pRecord) {
                if (!string.IsNullOrEmpty(item.wCardCode) && !_cardCode.Contains(item.wCardCode)) {
                    if (_cardCode != "") _cardCode = _cardCode + ", ";
                    _cardCode = _cardCode + item.wCardCode;
                }
            }
            return _cardCode;
        }
        */
        private void SetAgent(GetRollingCentreInfoResult pRecord) {

            // IsBusy = true;
            wRollCombo = pRecord.wChipCode + "|" + pRecord.wCurrCode;
            UcCompanyCurrVM.wCurrCode = pRecord.wCurrCode;
            RateType = pRecord.wRateType;
            if (RateType == '\0') RateType = 'D';
            wIsSkipNation = pRecord.wIsSkipNation;
            wSettleCurrCode = pRecord.wSettleCurrCode;
            IsEnableSettleCurrCode = (string.IsNullOrEmpty(wSettleCurrCode));
            //if (_a.wLst.Where(x => x.wStatus == 'O').Any()) {
            curBatchGuid = pRecord.wBatchGuid;
            LoadData(pRecord.wBatchGuid);
            //LoadRollingCentreDtl(pRecord.wBatchGuid);
            OnSwitchEditCommand();
            // LoadCardDtl(_a.wLst.FirstOrDefault().wBatchGuid);

            //}
            // IsBusy = false;
        }

        private async void LoadHistory(string pBatchGuid) {
            //  IsBusy2 = true;
            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    GetRollingCenterSourceHistoryRst = _a.wLst.ToList();


                    //CASH & ECHIP_B
                    List<GetRollingCenterSourceHistoryModel> chipmodelLst = new List<GetRollingCenterSourceHistoryModel>();
                    var _Rst = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus != 'V' && (x.wType == "CASH" || x.wType == "ECHIP_B"))
                            .GroupBy(l => new { l.wGuid, l.wStatus })
                            .Select(cl => new {

                                wGuid = cl.First().wGuid,
                                wAgentCode_Display = cl.First().wAgentCode_Display,
                                wCurrCode = cl.First().wCurrCode,
                                wAmount = cl.Sum(c => c.wAmount),
                                wStatus = cl.First().wStatus,
                                wTotSetAmt = cl.Sum(c => c.wTotSetAmt)
                            }).ToList();

                    foreach (var item in _Rst) {
                        chipmodelLst.Add(new GetRollingCenterSourceHistoryModel() {
                            wAgentCode_Display = item.wAgentCode_Display,
                            wCurrCode = item.wCurrCode,
                            wGuid = item.wGuid ?? "",
                            wAmount = item.wAmount,
                            wType = GetChipSourceTypeString(item.wGuid),
                            wTotSetAmt = item.wTotSetAmt,
                            wStatus = item.wStatus

                        });
                    }

                    GetRollingCenterLst_CR = chipmodelLst;



                    GetRollingCenterLst_IOU = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus != 'V' && (x.wType == "EIOU" || x.wType == "ESPIOU")).ToList();



                    GetRollingCenterLst_FIOU = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus != 'V' && (x.wType == "FIOU")).ToList();

                    //load details information
                    var GetRollingCenterSourceHistoryRstForDetails = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus == 'O').ToList();


                    if (GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CASH").Any()) {

                        TypeCR = "CASH";
                        wDrawAmount = GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CASH").Select(x => x.wAmount).FirstOrDefault();

                    } else if (GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CARD").Any()) {

                        TypeCR = "CARD";
                        wDrawAmount = GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "CARD").Select(x => x.wAmount).FirstOrDefault();

                    } else if (GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "ECHIP_B").Any()) {

                        RateType = 'D';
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


                    ChipILst = new DataList<GetRollingCenterSourceHistoryResult>(GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "ECHIP_I"));
                    IOULst = new DataList<GetRollingCenterSourceHistoryResult>(GetRollingCenterSourceHistoryRstForDetails.Where(x => x.wType == "EIOU" || x.wType == "ESPIOU"));

                    SetAmount();

                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            } finally {
                // IsBusy2 = false;
            }
        }

        private string GetChipSourceTypeString(string pGuid) {
            string rtn = "";
            if (string.IsNullOrEmpty(pGuid))
                rtn = Lang.txtCash;
            else {
                foreach (var item in GetRollingCenterSourceHistoryRst
                        .Where(x => (x.wType == "CASH" || x.wType == "ECHIP_B") && x.wGuid == pGuid)) {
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
                    .Where(x => (x.wType == "CASH" || x.wType == "ECHIP_B"))) {
                if (rtn != "")
                    rtn = rtn + "/";

                rtn = rtn + SourceTypeOptLst.Options.Where(x => x.Key == item.wSourceType).FirstOrDefault().Title;
            }

            return rtn;

        }


        private async void LoadCardHistory(string pBatchGuid) {
            //  IsBusy3 = true;
            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid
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
                            // wAgentCodeIn = item.wAgentCodeIn,
                            wGuid = item.wGuid,
                            wCardCode = item.wCardCode,
                            wRefNo = item.wRefNo,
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
                            IsSuspend = (item.wIsSuspend == "Y")

                        });


                        if (item.wCardStatus == 'O' && item.wIsSuspend == "N") {
                            _SeqNo = _SeqNo + 1;

                            CardListData.Add(new GetRollTranDtlByTranNoResult {
                                RowID = item.wRefRid,
                                wCompNo = LoginInfo.wCompNo,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wCardCode = item.wCardCode,
                                wRefTranNo = item.wRefNo,
                                wCashAmt = 0,
                                wCapitalAmt = 0,
                                wIOUAmt = 0,
                                wCIOUAmt = 0,
                                wMIOUAmt = 0,
                                wSetType = "KEY",
                                wIsKeyType = true,
                                wSeqNo = _SeqNo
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

        private void ResetAgent() {
            if (UcAgentVM != null)
                UcAgentVM.Reset();

            UcNationVM.StartAddressList = new AddressList {
                CountryCode = string.Empty,
                CityCode = string.Empty,
                CountyCode = string.Empty,
                ProvinceCode = string.Empty
            };
            UcNationVM.VisDetail = Visibility.Collapsed;
            wIsSkipNation = 'N';

        }

        private async void LoadRollingBatchGuidByTranNo(string pTranNo, string pType, string pAgentCodeIn) {

            GetRollingBatchGuidByTranNoRt _rt = new GetRollingBatchGuidByTranNoRt() {
                pTranNo = pTranNo,
                pType = pType
            };

            GetRollingBatchGuidByTranNoRp _a = await _repository.GetRollingBatchGuidByTranNoAsync(_rt);
            if (_a.msg == "OK" && _a.wRecordCount > 0) {
                curBatchGuid = _a.wLst.Select(x => x.wBatchGuid).FirstOrDefault();

                IsEnableAgentInfo = false;

                LoadData(_a.wLst.Select(x => x.wBatchGuid).FirstOrDefault());
                UcAgentVM.wAgentCodeIn = pAgentCodeIn;
                //LoadRollingCentreDtl(_a.wLst.Select(x => x.wBatchGuid).FirstOrDefault());
                OnSwitchEditCommand();
            }
        }

        /* Disabled. Moving the logic to LoadHistory() method.
        private async void LoadRollingCentreDtl(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                    pGuid = "",
                    pStatus = 'O'

                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {


                    var _RstLst = _a.wLst.ToList();
                    // GetRollingCenterSourceHistoryRst = _RstLst;

                    if (_RstLst.Where(x => x.wType == "CASH").Any()) {

                        TypeCR = "CASH";
                        wDrawAmount = _RstLst.Where(x => x.wType == "CASH").Select(x => x.wAmount).FirstOrDefault();

                    } else if (_RstLst.Where(x => x.wType == "CARD").Any()) {

                        TypeCR = "CARD";
                        wDrawAmount = _RstLst.Where(x => x.wType == "CARD").Select(x => x.wAmount).FirstOrDefault();

                    } else if (_RstLst.Where(x => x.wType == "ECHIP_B").Any()) {

                        RateType = 'D';
                        TypeCR = "ECHIP_B";

                        List<GetRollingCenterSourceHistoryModel> _Lst = new List<GetRollingCenterSourceHistoryModel>();
                        var _Rst = _RstLst.Where(x => x.wType == "ECHIP_B")
                                .GroupBy(l => l.wGuid)
                                .Select(cl => new {
                                    wGuid = cl.First().wGuid,
                                    wAgentCode_Display = cl.First().wAgentCode_Display,
                                    wCurrCode = cl.First().wCurrCode,
                                    wAmount = cl.Sum(c => c.wAmount),
                                    wCurDateTime = cl.First().wCurDateTime
                                }).ToList();

                        foreach (var item in _Rst) {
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


                    ChipILst = new DataList<GetRollingCenterSourceHistoryResult>(_RstLst.Where(x => x.wType == "ECHIP_I"));
                    IOULst = new DataList<GetRollingCenterSourceHistoryResult>(_RstLst.Where(x => x.wType == "EIOU" || x.wType == "ESPIOU"));



                    SetAmount();
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }
        */

        private void Call_FinancialCentre() {

            if (string.IsNullOrEmpty(UcCompanyCurrVM.wCurrCode) || string.IsNullOrEmpty(wChipCode)) {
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
                    wCurrCode = UcCompanyCurrVM.wCurrCode,
                    wRollingBatchGuid = curBatchGuid,
                    wRollingAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    bFunctionCd = FunctionCd,
                    bFlowCd = FunctionCd
                }, true, ActionType.NONE, false);
            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private void OnAddNewIOUCommand() {

            if (string.IsNullOrEmpty(UcCompanyCurrVM.wCurrCode) || string.IsNullOrEmpty(wChipCode)) {
                ShowMessage(DialogType.Warning, Lang.msgRequireChipAndCurrCode);
                return;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgInfoPlayTypeRequired);
                return;
            }

            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {

                    CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2,
                       new FinancialCentreModel() {
                           bAgentCodeIn = UcAgentVM.wAgentCodeIn,
                           bActionType = ActionType.INSERT,
                           bFunctionCd = ViewModelCode.ROLLCENTERDTL,
                           wRollingBatchGuid = curBatchGuid,
                           wRollingAgentCodeIn = UcAgentVM.wAgentCodeIn,
                           wCurrCode = UcCompanyCurrVM.wCurrCode
                       }, true, ActionType.INSERT, false);

                }
            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private void OnOutsideCommand(object pObject) {
            string pRtnToken = "CounterRollOutSide";
            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = GetRollingCenterLst_IOU.Select(x => x.wRefNo).ToArray();

            CreatePopup(typeof(PopupRollingCenterLeaveView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wRefNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wRollingKey,
                wRolling = pRecord.wRolling,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRareType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst,
                wBatchGuid = curBatchGuid
                //wShowType = pRecord.wShowType
            }, true);
        }

        private void OnSwitchEditCommand() {
            VisCardDtl = Visibility.Collapsed;
            VisEditForm = Visibility.Visible;
            VisHistoryDtl = Visibility.Collapsed;

            SelectedGetRollingCenterLst_CR = null;
            SelectedGetRollingCenterLst_CHIPI = null;
            SelectedGetRollingCenterLst_IOU = null;
            SelectedGetRollingCenterLst_FOU = null;
            selectedRollCard = null;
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

        private async void Set_RollTranListData(ObservableCollection<GetRollTranDtlByTranNoResult> wLst) {
            RollingTranDtlData = wLst;

        }



        private void LoadHistoryDtlByType(string pData, object pRecord) {
            VisCardDtl = Visibility.Collapsed;
            VisEditForm = Visibility.Collapsed;
            VisHistoryDtl = Visibility.Visible;

            //IsBusy4 = true;

            if (pRecord == null)
                return;


            switch (pData) {
                case "CASH":
                    GetRollingCenterSourceHistoryModel _CashRecord = (GetRollingCenterSourceHistoryModel)pRecord;
                    if (GetRollingCenterLst_CR.Count() > 0 && _CashRecord == null) _CashRecord = GetRollingCenterLst_CR.FirstOrDefault();
                    wHistoryTitle = Lang.txtTransferCentre + Lang.txtAgentSummaryDetail;
                    if (_CashRecord != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == _CashRecord.wGuid && (x.wType == "CASH" || x.wType == "ECHIP_B")).ToList();
                    break;
                case "ECHIP_I":

                    break;
                case "EIOU":
                    GetRollingCenterSourceHistoryResult _EIOURecord = (GetRollingCenterSourceHistoryResult)pRecord;
                    if (GetRollingCenterLst_IOU.Count() > 0 && _EIOURecord == null) _EIOURecord = GetRollingCenterLst_IOU.FirstOrDefault();
                    wHistoryTitle = Lang.txtMarker + Lang.txtAgentSummaryDetail;
                    if (_EIOURecord != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == _EIOURecord.wGuid && x.wType == "EIOU").ToList();
                    break;
                case "FOU":
                    GetRollingCenterSourceHistoryResult _FIOURecord = (GetRollingCenterSourceHistoryResult)pRecord;
                    if (GetRollingCenterLst_FIOU.Count() > 0 && _FIOURecord == null) _FIOURecord = GetRollingCenterLst_FIOU.FirstOrDefault();
                    wHistoryTitle = Lang.txtMarker + Lang.txtAgentSummaryDetail;
                    if (_FIOURecord != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == _FIOURecord.wGuid && x.wType == "FIOU").ToList();
                    break;


            }


            //IsBusy4 = false;

        }

        private async void OnAddCard() {


            int _SeqNo = 0;

            if (CardListData.Count > 0) {
                if (CardListData.Where(x => x.wCardCode == "").Any()) {
                    ShowMessage(DialogType.Warning, Lang.msgFillCardNo);
                    return;
                }
                _SeqNo = CardListData.Max(x => x.wSeqNo) + 1;
            }

            List<RollingCardCodeModel> _cardLst = new List<RollingCardCodeModel>();

            foreach (var item in CardListData) {
                _cardLst.Add(new RollingCardCodeModel {

                    RowID = item.RowID,
                    wCardCode = item.wCardCode,
                    //wCardCode_Len = item.wCardCode.Replace('R', '0').Length,
                    wCompNo = item.wCompNo
                    //wGameType = 'Y'


                });
            }

            GetCardCodeV2Rt _rt = new GetCardCodeV2Rt {
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pCardCodeXML = _cardLst.ToArray(),
            };

            GetCardCodeV2Rp _a = await _repository.GetCardCodeV2Async(_rt);
            if (_a.msg == "OK" && _a.wRecordCount > 0) {
                GetCardCodeV2Result _rec = _a.wLst.FirstOrDefault();

                GetRollTranDtlByTranNoResult NewRst = new GetRollTranDtlByTranNoResult() {
                    RowID = 0,
                    wCompNo = LoginInfo.wCompNo,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wCardCode = _rec.wCardCode,
                    wCashAmt = 0,
                    wCapitalAmt = 0,
                    wIOUAmt = 0,
                    wCIOUAmt = 0,
                    wMIOUAmt = 0,
                    wSetType = "KEY",
                    wIsKeyType = false,
                    wSeqNo = _SeqNo,
                    wRefTranNo = ""

                };

                CardListData.Add(NewRst);
                RaisePropertyChanged("CardListData");
            }
        }

        private async void GetChipTranList(string pBatchGuid) {

            try {
                ChipTranLst.Clear();

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    List<GetRollingCenterSourceHistoryModel> chipmodelLst = new List<GetRollingCenterSourceHistoryModel>();
                    var _Rst = _a.wLst
                            .Where(x => x.wStatus == 'O' && x.wType == "ECHIP_B")
                            .GroupBy(l => l.wGuid)
                            .Select(cl => new {
                                wGuid = cl.First().wGuid,
                                wAgentCode_Display = cl.First().wAgentCode_Display,
                                wCurrCode = cl.First().wCurrCode,
                                wAmount = cl.Sum(c => c.wAmount),
                                wCurDateTime = cl.First().wCurDateTime
                            }).ToList();

                    foreach (var item in _Rst) {
                        if (!ChipTranLst.Where(x => x.wGuid == item.wGuid).Any())
                            chipmodelLst.Add(new GetRollingCenterSourceHistoryModel() {
                                wAgentCode_Display = item.wAgentCode_Display,
                                wCurrCode = item.wCurrCode,
                                wGuid = item.wGuid,
                                wAmount = item.wAmount,
                                wType = GetChipSourceTypeStringByRst(_a.wLst.Where(x => x.wGuid == item.wGuid).ToList()),
                                wCurDateTime = item.wCurDateTime
                            });
                    }



                    foreach (var item in chipmodelLst) {
                        ChipTranLst.Add(item);
                    }

                    if (ChipTranLst.Count > 0) {
                        IsEnableTypeCR = false;
                    } else {
                        IsEnableTypeCR = true;
                    }



                    RaisePropertyChanged("ChipTranLst");
                    SetAmount();
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }


        private async void GetIOUList(string pBatchGuid) {

            try {
                IOULst.Clear();

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    foreach (var item in _a.wLst.Where(x => x.wStatus == 'O' && (x.wType == "EIOU" || x.wType == "ESPIOU"))) {
                        //if (!IOULst.Where(x => x.wGuid == item.wGuid).Any()) {
                        IOULst.Add(item);
                        //}
                    }

                    SetAmount();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }


        private void OnDelCardCommand(object pObject) {
            GetRollTranDtlByTranNoResult _rst = (GetRollTranDtlByTranNoResult)pObject;

            CardListData.Remove(CardListData.Where(w => w.wSeqNo == _rst.wSeqNo).FirstOrDefault());

            RaisePropertyChanged("CardListData");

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
                    wCurrCode = UcCompanyCurrVM.wCurrCode,
                    wStatus = 'O',
                    wCustType = 'N', //????????????
                    wPlayType = wPlayType,
                    wRateType = RateType,
                    wSettleCurrCode = VisSettleCurrCode == Visibility.Visible ? string.IsNullOrEmpty(wSettleCurrCode) ? "" : wSettleCurrCode : UcCompanyCurrVM.wCurrCode,
                    wUpdBy = (base.UpdateUserRid ?? AssignUpdateUserRid) ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wBatchGuid = curBatchGuid,
                    wIsMthInterestRoll = 'N', //??????????
                    wIsLocalCapital = 'N', //??????????
                    wIsSkipNation = wIsSkipNation,
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wIsRealCash = wDrawAmount != 0 ? "Y" : "N",
                    wRealCashAmt = wDrawAmount,
                    wCashAmt = wCashAmt,
                    wCapitalAmt = wCapitalAmt,
                    wIOUAmt = wIOUAmt,
                    wCIOUAmt = wCIOUAmt,
                    wMIOUAmt = wMIOUAmt,
                    wSetType = CardListData.FirstOrDefault().wSetType,

                });
                foreach (GetRollTranDtlByTranNoResult rollData in CardListData) {
                    if (rollData.wRolling != 0) {
                        rbm.RollingDtl.Add(new RollingDetailModel() {
                            wTmpHdrRowID = 1,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wTranRowID = rollData.RowID,
                            wTranNo = rollData.wRefTranNo,
                            wCardCode = rollData.wCardCode,
                            wCashAmt = rollData.wCashAmt ?? 0,
                            wCapitalAmt = rollData.wCapitalAmt ?? 0,
                            wIOUAmt = rollData.wIOUAmt ?? 0,
                            wCIOUAmt = rollData.wCIOUAmt ?? 0,
                            wMIOUAmt = rollData.wMIOUAmt,
                            wSettleInstantTranNo = "",
                            wRefNoOperate = rollData.wTranType == "OPERATE" ? rollData.wTranNo : "",
                            wRefNoForeign = "",
                            wRefNoBPlay = rollData.wTranType == "BPLAY" ? rollData.wTranNo : "",
                            wIOURefNo = "",
                            wShowType = "",
                            wTelbSessionID = rollData.wTelbSessionID ?? 0,
                            wRemark = rollData.wRemark ?? "",
                            wSetType = rollData.wSetType,
                            wGuid = __Guid,
                            wRolling = rollData.wRolling,
                            wChipType = "A",
                            wIsOperateTran = 'N',
                            wPassShowTypeCheck = 'N',
                            wRollSource = "",
                            wRecordStage = 'I',

                        });
                    }
                }

                SetRollingBatchRt rt = new SetRollingBatchRt();
                rt.pCompNo = LoginInfo.wCompNo;
                rt.pRollingModel = rbm;
                rt.pAgentCodeIn = UcAgentVM.wAgentCodeIn;
                rt.pBatchGuid = curBatchGuid;
                SetRollingBatchRp _rtn = await _repository.SetRollingV2(rt);

                if (_rtn.msg == "OK") {

                    LoadAgentInfo(curBatchGuid);

                    OnSwitchEditCommand();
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
            }
        }

        public override void Run_SavePrintCommand() {

            //__isSavePrintSlip = true;
            //__pRecord = RollingTranData.Where(w => w.wAgentCodeIn == UcAgentVM.wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
            //if (__pRecord != null)
            //    wShowType = __pRecord.wShowType;
            //if (wShowType == "BG")
            //    SaveData_New();
            //else

            if (Before_SaveCommand()) {
                IsSavePrint = true;
                SaveData();
                base.Run_SavePrintCommand();
            }
            //IOURecordSelected = null;
        }

        private void SetSlip(GetRollTranDtlByTranNoResult RollTranDtl) {
            DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();

            rtbPrintContent = new RichTextBox();
            string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
            string _currChipStr = " " + RollTranDtl.wChipCode + "/" + RollTranDtl.wCurrCode;
            richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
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
            string _currChipStr = " " + wChipCode + "/" + UcCompanyCurrVM.wCurrCode;
            richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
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
            FlowDocument myFlowDoc = new FlowDocument();

            rtbPrintContenttxt = richTextData;

            BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.MARKERDTLV2.ToString() && pRtnType == PopupResultType.Success) {
                //新增借貸
                GetIOUList(curBatchGuid);
                if (IOULst.Count > 0)
                    IsEnableAgentInfo = false;
                OnSwitchEditCommand();

            }

            if (pFunctionCd == ViewModelCode.FINANCIAL_CENTRE.ToString() && pRtnType == PopupResultType.Success) {
                //新增綜合理財
                GetChipTranList(curBatchGuid);
                LoadHistory(curBatchGuid);
                if (ChipTranLst.Count > 0)
                    IsEnableAgentInfo = false;
                OnSwitchEditCommand();


            }

            if (pFunctionCd == ViewModelCode.POPROLLINGCHIPI.ToString() && pRtnType == PopupResultType.Success) {
                //轉碼卡->新增存單
                LoadCardHistory(curBatchGuid);
                LoadICR(curBatchGuid);
                OnSwitchEditCommand();


            }

            if (pFunctionCd == ViewModelCode.POPROLLINGICR.ToString() && pRtnType == PopupResultType.Success) {
                //存單
                LoadICR(curBatchGuid);
                LoadCardHistory(curBatchGuid);
                OnSwitchEditCommand();

            }

            if (pFunctionCd == ViewModelCode.TRANSFERALLTRAN.ToString() && pRtnType == PopupResultType.Success) {
                //綜合理財或借貸詳情
                GetChipTranList(curBatchGuid);
                GetIOUList(curBatchGuid);
                LoadHistory(curBatchGuid);
                OnSwitchEditCommand();

            }

            if (pFunctionCd == ViewModelCode.POPROLLINGOUTSIDE.ToString() && pRtnType == PopupResultType.Success) {
                //離場
                LoadData(curBatchGuid);
                OnSwitchEditCommand();

            }


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private void OnPopChipTranDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetRollingCenterSourceHistoryModel)pRecord).wGuid);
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
                    wTranNo = pRecord.wRefNo,
                    wAgentCardCodeDisplay = pRecord.wCardCode,
                    wAgentCode_Display = pRecord.wAgentCode_Display,
                    wAgentCode = pRecord.wAgentCode,
                    wRollingKey = pRecord.wRollingKey,
                    wRolling = pRecord.wRolling,
                    wCurrCode = pRecord.wCurrCode,
                    wCName = pRecord.wAgentCName,
                    wRareType = Convert.ToChar(RateType),
                    wShowType = "ICR"

                    //wSuspend = pRecord.IsSuspend ? 'Y' : 'N'

                    //wShowType = pRecord.wShowType
                }, true);
            }
        }


        private void OnPopICR(object pObject) {
            //CreatePopup_TransferAllTran(((GetRollingCenterSourceHistoryResult)pRecord).wGuid);
            string pRtnToken = "RollICenterICR";


            if (pObject is GetRollingCenterSourceHistoryModel) {
                GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

                CreatePopup(typeof(PopupRollingCenterICRView), pRtnToken, new RollingTranModel() {
                    wBatchGuid = curBatchGuid,
                    wGuid = pRecord.wGuid,
                    wAgentCodeIn = pRecord.wAgentCodeIn,
                    bRefNo = pRecord.wRefNo,
                    wAgentCardCodeDisplay = pRecord.wCardCode,
                    wAgentCode_Display = pRecord.wAgentCode_Display,
                    wAgentCode = pRecord.wAgentCode,
                    wRollingKey = pRecord.wRollingKey,
                    wRolling = pRecord.wRolling,
                    wCurrCode = pRecord.wCurrCode,
                    wCName = pRecord.wAgentCName,
                    wRareType = Convert.ToChar(RateType),
                    wCardCode = pRecord.wCardCode,
                    wShowType = pRecord.wType

                }, true);
            } else {

                GetRollingCenterSourceHistoryICR_RollingCardResult pRecord = (GetRollingCenterSourceHistoryICR_RollingCardResult)pObject;
                CreatePopup(typeof(PopupRollingCenterICRView), pRtnToken, new ModelBase() {
                    bData = pRecord,


                }, true);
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

        /* Disabled. Not in use.
        private void OnGetBatchCommand(object pObject) {
            string _value = pObject == null ? wRefTranNo : pObject.ToString();
            LoadAgentInfo(UcAgentVM.wAgentCodeIn, "", _value, 'O', "");
        }
        */

        private void OnAddCapitalCommand() {

            if (GetRollingCentreAgentInfoLst.Where(q => q.RowID == 0).Count() == 0) {

                curBatchGuid = GenGuid(__GuidType);
                GetRollingCentreInfoResult _new = new GetRollingCentreInfoResult {
                    wBatchGuid = curBatchGuid,
                };

                GetRollingCentreAgentInfoLst.Add(_new);

                SelectedGetRollingCentreAgentInfo = _new;
            } else {
                SelectedGetRollingCentreAgentInfo = GetRollingCentreAgentInfoLst.Where(q => q.RowID == 0).FirstOrDefault();
            }


        }

        private void OnPrintChipICommand(object pObject) {

            GetRollingCenterSourceHistoryICR_RollingCardResult _record = (GetRollingCenterSourceHistoryICR_RollingCardResult)pObject;

            BaseSinglePrint(_record.wICRRefRid, TransferType.CHIP.ToString());


        }


        private void Reset() {
            curBatchGuid = GenGuid(__GuidType);
            wDrawAmount = 0;
            GetRollingCenterLst_CR = new List<GetRollingCenterSourceHistoryModel>();
            SelectedGetRollingCenterLst_CR = new GetRollingCenterSourceHistoryModel();
            GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryICR_RollingCardResult>();
            SelectedGetRollingCenterLst_CHIPI = new GetRollingCenterSourceHistoryICR_RollingCardResult();
            GetRollingCenterLst_IOU = new List<GetRollingCenterSourceHistoryResult>();
            SelectedGetRollingCenterLst_IOU = new GetRollingCenterSourceHistoryResult();
            GetRollingCenterLst_FIOU = new List<GetRollingCenterSourceHistoryResult>();
            SelectedGetRollingCenterLst_FOU = new GetRollingCenterSourceHistoryResult();
            GetRollingCenterSourceHistory_RollingCardLst = new List<GetRollingCenterSourceHistoryModel>();
            selectedRollCard = new GetRollingCenterSourceHistoryModel();
            ChipTranLst = new DataList<GetRollingCenterSourceHistoryModel>();
            IOULst = new DataList<GetRollingCenterSourceHistoryResult>();
            CardListData = new DataList<GetRollTranDtlByTranNoResult>();
            SelectedCardData = new GetRollTranDtlByTranNoResult();
            TypeCR = "CASH";
            IsEnableTypeCR = true;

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
            if (TypeCR == "ECHIP_B")
                wCashAmt = ChipTranLst.Select(x => x.wAmount).Sum() + IOULst.Where(x => x.wSourceType == "HOLD_STORE").Select(x => x.wAmount).Sum();
            else
                wCashAmt = wDrawAmount;

            wCapitalAmt = IOULst.Where(x => (x.wSourceType == "CAPITAL" || x.wSourceType == "CAPITAL_M" ||
                                                                             x.wSourceType == "CREDIT" || x.wSourceType == "HOLD_COMM" || x.wSourceType == "MTHINT_M"))
                                                                      .Select(x => x.wAmount).Sum();

            wIOUAmt = IOULst.Where(x => x.wSourceType == "IOU").Select(x => x.wAmount).Sum();

            wCIOUAmt = IOULst.Where(x => x.wSourceType == "CIO").Select(x => x.wAmount).Sum();

            wMIOUAmt = IOULst.Where(x => x.wSourceType == "MTHINT").Select(x => x.wAmount).Sum();

            wTotalSourceAmt = wCashAmt + wCapitalAmt + wIOUAmt + wCIOUAmt + wMIOUAmt;


            wTotalCashAmt = GetRollingCenterLst_CR.Select(x => x.wAmount).Sum() + GetRollingCenterLst_IOU.Where(x => x.wSourceType == "HOLD_STORE").Select(x => x.wAmount).Sum();


            if (TypeCR != "ECHIP_B")
                wTotalCashAmt = wTotalCashAmt + wDrawAmount;
            else

                wTotalCashAmt = GetRollingCenterLst_CR.Select(x => x.wAmount).Sum() + IOULst.Where(x => x.wSourceType == "HOLD_STORE").Select(x => x.wAmount).Sum();


            wTotalCapitalAmt = GetRollingCenterLst_IOU.Where(x => (x.wSourceType == "CAPITAL" || x.wSourceType == "CAPITAL_M" ||
                                                                             x.wSourceType == "CREDIT" || x.wSourceType == "HOLD_COMM" || x.wSourceType == "MTHINT_M"))
                                                                      .Select(x => x.wAmount).Sum();

            wTotalIOUAmt = GetRollingCenterLst_IOU.Where(x => x.wSourceType == "IOU").Select(x => x.wAmount).Sum();

            wTotalCIOUAmt = IOULst.Where(x => x.wSourceType == "CIO").Select(x => x.wAmount).Sum();

            wTotalMIOUAmt = IOULst.Where(x => x.wSourceType == "MTHINT").Select(x => x.wAmount).Sum();
        }

        private void SetRollingAmount() {
            wTotalRollingAmt = 0;
            if (CardListData.Count > 0)
                wTotalRollingAmt = CardListData.Select(x => x.wRolling).Sum();

        }

        #endregion


    }
}
