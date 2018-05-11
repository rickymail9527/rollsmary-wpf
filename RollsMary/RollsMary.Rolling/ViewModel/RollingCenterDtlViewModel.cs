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

            this.TitleName = Lang.typeROLLCENTERDTL_Core;
            base.Set_ViewModel();

            //Messenger.Default.Register<PopupReturnMessage>(this, (msg) => {
            //    if (msg.pResultModel != null && msg.pResultModel.bData != null && RollTranDtl != null) {
            //        RollTranDtl.wRefNoForeign = msg.pResultModel.bData as string;
            //    }
            //});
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

        private decimal _wDrawAmount = 0;

        public decimal wDrawAmount {
            get { return _wDrawAmount; }
            set {
                Set(() => wDrawAmount, ref _wDrawAmount, value);
            }
        }



        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;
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
                    //if (LoginInfo.wCompLocationGrp == "mac01") {
                    //   _UcCompanyCurrVM.CurrCodeResult.Add(
                    //        Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == "CNY").FirstOrDefault());
                    //}
                    _UcCompanyCurrVM.IsShowLocation = false;
                    _UcCompanyCurrVM.IsShowComp = false;
                    _UcCompanyCurrVM.IsShowCage = false;
                    _UcCompanyCurrVM.IsShowDropDownComp = true;
                    _UcCompanyCurrVM.IsShowAllCurrency = false;
                    _UcCompanyCurrVM.IsShowCurrCode = true;
                    _UcCompanyCurrVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyCurrVM.wCurrCode = LoginInfo.wCurrCode;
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

        private string __wShowType = "";
        public string wShowType {
            get { return __wShowType; }
            set {
                //if (ParamIn is Model.RollingModel) {
                //    if (((Model.RollingModel)ParamIn).bFlowCd == "GroupMarker" || ((Model.RollingModel)ParamIn).bFlowCd == "TelbGroupMarker") {
                //        value = "BG";
                //    } else if (((Model.RollingModel)ParamIn).bFlowCd == "PropsChip") {
                //        if (((Model.RollingModel)ParamIn).wChipCode.Contains("B")) {
                //            value = "B";
                //        }
                //    }
                //}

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
                //RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == UcCompanyVM.wCompNo && q.wShowType == (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B") && q.wPlayType == wPlayType).ToList();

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

                    RaisePropertyChanged("UcCompanyCurrVM");
                    RaisePropertyChanged("wChipCode");
                    //if (SelectedRollCombo == null) {
                    //    GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, UcAgentVM.wAgentCodeIn, UcAgentVM.wCardCode, UcCompanyCurrVM.wCurrCode);
                    //} else {
                    //    GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, UcAgentVM.wAgentCodeIn, UcAgentVM.wCardCode, SelectedRollCombo.wIOUCurrCode);
                    //}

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
                    //if ((UcAgentVM.wCardCode ?? "").ToUpper().Contains("R")) {
                    //    _UcCompanyCurrVM.wCurrCode = "CNY";
                    //    var _qRollCompBo = RollComboLst.Where(w => w.wCurrCode == _UcCompanyCurrVM.wCurrCode);
                    //} else {
                    //    wRollCombo = "";
                    //}

                    //send message
                    //if (LoginInfo.wIsCounter && UcAgentVM.AgentData != null) {
                    //    Func.SendMoniterMessage(new DualMonDataModel() {
                    //        wAgentCode = UcAgentVM.AgentData.wAgentCode + UcAgentVM.wCardCode,
                    //        wAgentCName = UcAgentVM.AgentData.wCName,
                    //        wType = "ROLLING",
                    //        wAmount = null,
                    //        wChipCode = null,
                    //        wCurrCode = null,
                    //        wTotalAmount = null,
                    //        wCurDateTime = DateTime.UtcNow.AddHours(8)
                    //    });

                    //    if (e.PropertyName == "AgentData") {
                    //        PostIPad3Bo(IPAD3BOType.Post_Profile, new Ipad3Bo_PostAgentProfileActionModel() {
                    //            pdevice = LoginInfo.wDevice,
                    //            ptoken = "",
                    //            wAccountType = UcAgentVM.AgentData.wAccountType,
                    //            wAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn,
                    //            wAgentCode = UcAgentVM.AgentData.wAgentCode + UcAgentVM.wCardCode,
                    //            wCName = UcAgentVM.AgentData.wCName,
                    //            pGender = UcAgentVM.AgentData.wSex.ToString(),
                    //            wLanguage = UcAgentVM.AgentData.wLang1,
                    //            pAgentType_AP = "A"

                    //        });
                    //    }
                    //}

                    //UcAgentRollingInfoVM.wCardCode = UcAgentVM.wCardCode;
                    //UcAgentRollingInfoVM.wAgentCodeIn = _ucAgentVM_AgentData_wAgentCodeIn;

                    //if (SelectedRollCombo == null) {
                    //    GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, _ucAgentVM_AgentData_wAgentCodeIn, UcAgentVM.wCardCode, _UcCompanyCurrVM.wCurrCode);
                    //} else {
                    //    GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, _ucAgentVM_AgentData_wAgentCodeIn, UcAgentVM.wCardCode, SelectedRollCombo.wIOUCurrCode);
                    //}

                    //if (UcAgentVM.AgentData != null) {
                    //    ResetDetail();
                    //    agentStaffName = string.Empty;

                    //    __UcWriteTempCardVM.wCardCode = UcAgentVM.wCardCode;
                    //    __UcWriteTempCardVM.wAgentCode = string.IsNullOrEmpty(UcAgentVM.AgentData.wAgentCode_Old) ? UcAgentVM.AgentData.wAgentCode : UcAgentVM.AgentData.wAgentCode_Old;
                    //    __UcWriteTempCardVM.wCName = UcAgentVM.AgentData.wCName;
                    //}

                    wIsSkipNation = "N";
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
                    if (!string.IsNullOrEmpty(_ucAgentVM_AgentData_wAgentCodeIn))
                        LoadAgentInfo(UcAgentVM.AgentData.wAgentCodeIn, curBatchGuid);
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

            //if (e.PropertyName == "AgentFurtherData") {
            //    //  __UcWriteTempCardVM.wCardNo = UcAgentVM.AgentFurtherData.wCardNo;
            //}

            //if (e.PropertyName == "wIsEnabled") {
            //    RaisePropertyChanged("IsEnableResetButton");
            //}

        }


        private string _wIsSkipNation = "N";
        public string wIsSkipNation {
            get { return _wIsSkipNation; }
            set {
                Set(() => wIsSkipNation, ref _wIsSkipNation, value);
            }
        }

        private string _RateType = "D";
        public string RateType {
            get { return _RateType; }
            set {
                Set(() => RateType, ref _RateType, value);
                AllowWithDraw = (RateType == "D");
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
                if (_SelectedGetRollingCenterLst_CR == null)
                    _SelectedGetRollingCenterLst_CR = new GetRollingCenterSourceHistoryModel();
                return _SelectedGetRollingCenterLst_CR;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_CR, ref _SelectedGetRollingCenterLst_CR, value);

            }

        }


        private List<GetRollingCenterSourceHistoryResult> _GetRollingCenterLst_CHIPI;
        public List<GetRollingCenterSourceHistoryResult> GetRollingCenterLst_CHIPI {
            get {
                if (_GetRollingCenterLst_CHIPI == null)
                    _GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryResult>();
                return _GetRollingCenterLst_CHIPI;
            }
            set {
                Set(() => GetRollingCenterLst_CHIPI, ref _GetRollingCenterLst_CHIPI, value);
            }

        }

        private GetRollingCenterSourceHistoryResult _SelectedGetRollingCenterLst_CHIPI;
        public GetRollingCenterSourceHistoryResult SelectedGetRollingCenterLst_CHIPI {
            get {
                if (_SelectedGetRollingCenterLst_CHIPI == null)
                    _SelectedGetRollingCenterLst_CHIPI = new GetRollingCenterSourceHistoryResult();
                return _SelectedGetRollingCenterLst_CHIPI;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_CHIPI, ref _SelectedGetRollingCenterLst_CHIPI, value);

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
                if (_SelectedGetRollingCenterLst_IOU == null)
                    _SelectedGetRollingCenterLst_IOU = new GetRollingCenterSourceHistoryResult();
                return _SelectedGetRollingCenterLst_IOU;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_IOU, ref _SelectedGetRollingCenterLst_IOU, value);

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
                if (_SelectedGetRollingCenterLst_FOU == null)
                    _SelectedGetRollingCenterLst_FOU = new GetRollingCenterSourceHistoryResult();
                return _SelectedGetRollingCenterLst_FOU;
            }
            set {
                Set(() => SelectedGetRollingCenterLst_FOU, ref _SelectedGetRollingCenterLst_FOU, value);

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
                VisHistoryDtl = Visibility.Collapsed;
                VisEditForm = Visibility.Collapsed;
                VisCardDtl = Visibility.Visible;

                GetRollTranDtlListData(value.wRefNo);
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



        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }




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

                _OnSelectCRCommand = new RelayCommand<string>((param) => LoadHistoryDtlByType(param));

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
        #endregion


        #region Public Function

        public override void Preload() {
            string _enableNationVM = SysInfo.mSysTable.Where(x => x.wItemCode == "Rolling_NationVM_On_Off" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            IsSysEnableNationVM = _enableNationVM == "Y" ? true : false;
            IsEnableNationVM = IsSysEnableNationVM;
            IsNationVMVisibility = IsSysEnableNationVM ? Visibility.Visible : Visibility.Collapsed;


            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcDateShiftVM.wShift = LoginInfo.wInputShift;
            UcDateShiftVM.wDate = LoginInfo.wInputDate;

            _UcCompanyCurrVM = null;

            ResetAgent();

            wShowType = "";

            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (ParamIn.bData is GetRollingCenterLstResult) {
                    IsEnableAgentInfo = false;
                    GetRollingCenterLstResult GetRollingCenterLstRst = (GetRollingCenterLstResult)ParamIn.bData;
                    curBatchGuid = GetRollingCenterLstRst.wBatchGuid;
                    LoadData(GetRollingCenterLstRst.wBatchGuid);
                    UcAgentVM.wAgentCodeIn = GetRollingCenterLstRst.wAgentCodeIn;
                    //LoadAgentInfo(GetRollingCenterLstRst.wAgentCodeIn, GetRollingCenterLstRst.wBatchGuid);
                    LoadRollingCentreDtl(GetRollingCenterLstRst.wBatchGuid);
                } else if (ParamIn.bData is GetCounterRollingRollTranResult) {

                    LoadRollingBatchGuidByTranNo(((GetCounterRollingRollTranResult)ParamIn.bData).wTranNo, "ROLLING", ((GetCounterRollingRollTranResult)ParamIn.bData).wAgentCodeIn);
                }
            }

            base.Preload();

        }

        private void LoadData(string pBatchGuid) {


            LoadHistory(pBatchGuid);
            LoadCardHistory(pBatchGuid);


        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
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

            if (wDrawAmount == 0 && ChipTranLst.Count == 0 && ChipILst.Count == 0 && IOULst.Count == 0) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissingRollSource);
                return false;
            }

            if (CardListData.Count == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                return false;
            }

            if (CardListData.Sum(x => x.wCapitalAmt) == 0 && CardListData.Sum(x => x.wCashAmt) == 0
                && CardListData.Sum(x => x.wMIOUAmt) == 0 && CardListData.Sum(x => x.wIOUAmt) == 0
                && CardListData.Sum(x => x.wCIOUAmt) == 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                return false;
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
                IsBusy = true;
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
                IsBusy = false;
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

        private async void LoadAgentInfo(string pAgentCodeIn, string pBatchGuid) {
            try {

                IsEnablePlayType = true;
                IsEnableRollCombo = true;

                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");
                wBPlayRefNo = "";

                GetRollingCentreAgentInfoRt _rt = new GetRollingCentreAgentInfoRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pBatchGuid = pBatchGuid

                };

                GetRollingCentreAgentInfoRp _a = await _repository.GetRollingCentreAgentInfoAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    //IsEnableAgentInfo = false;

                    wRollCombo = _a.wLst.FirstOrDefault().wChipCode + "|" + _a.wLst.FirstOrDefault().wCurrCode;
                    UcCompanyCurrVM.wCurrCode = _a.wLst.FirstOrDefault().wCurrCode;
                    if (string.IsNullOrEmpty(RateType)) RateType = "D";
                    RateType = _a.wLst.FirstOrDefault().wRareType;
                    wIsSkipNation = _a.wLst.FirstOrDefault().wIsSkipNation;

                    if (_a.wLst.Where(x => x.wStatus == 'O').Any()) {
                        curBatchGuid = _a.wLst.FirstOrDefault().wBatchGuid;
                        LoadData(_a.wLst.FirstOrDefault().wBatchGuid);
                        LoadRollingCentreDtl(_a.wLst.FirstOrDefault().wBatchGuid);

                        // LoadCardDtl(_a.wLst.FirstOrDefault().wBatchGuid);

                    }





                } else {
                    // IsEnableAgentInfo = true;
                    curBatchGuid = GenGuid(__GuidType);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }

        }

        private async void LoadHistory(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                    pGuid = "",
                    pStatus = ' '

                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    GetRollingCenterSourceHistoryRst = _a.wLst.ToList();


                    //CASH & ECHIP_B
                    List<GetRollingCenterSourceHistoryModel> chipmodelLst = new List<GetRollingCenterSourceHistoryModel>();
                    var _Rst = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus == 'C' && (x.wType == "CASH" || x.wType == "ECHIP_B"))
                            .GroupBy(l => l.wGuid)
                            .Select(cl => new {
                                wGuid = cl.First().wGuid,
                                wAgentCode_Display = cl.First().wAgentCode_Display,
                                wCurrCode = cl.First().wCurrCode,
                                wAmount = cl.Sum(c => c.wAmount)
                            }).ToList();

                    foreach (var item in _Rst) {
                        chipmodelLst.Add(new GetRollingCenterSourceHistoryModel() {
                            wAgentCode_Display = item.wAgentCode_Display,
                            wCurrCode = item.wCurrCode,
                            wGuid = item.wGuid,
                            wAmount = item.wAmount,
                            wType = GetChipSourceTypeString(item.wGuid)
                        });
                    }

                    GetRollingCenterLst_CR = chipmodelLst;

                    SelectedGetRollingCenterLst_CR = GetRollingCenterLst_CR.FirstOrDefault();
                    //ECHIP_I
                    //var _Rst2 = GetRollingCenterSourceHistoryRst.Where(x => x.wType == "ECHIP_I")
                    //        .GroupBy(l => l.wGuid)
                    //        .Select(cl => new {
                    //            wGuid = cl.First().wGuid,
                    //            wCurrCode = cl.First().wCurrCode,
                    //            wRefNo = cl.First().wRefNo,
                    //            wAmount = cl.Sum(c => c.wAmount)
                    //        }).ToList();

                    //List<GetRollingCenterSourceHistoryModel> chipIModelLst = new List<GetRollingCenterSourceHistoryModel>();
                    //foreach (var item in _Rst2) {
                    //    chipIModelLst.Add(new GetRollingCenterSourceHistoryModel() {
                    //        wRefNo = item.wRefNo,
                    //        wCurrCode = item.wCurrCode,
                    //        wGuid = GetChipISourceTypeString(item.wGuid),
                    //        wAmount = item.wAmount

                    //    });
                    //}

                    GetRollingCenterLst_CHIPI = GetRollingCenterSourceHistoryRst.Where(x => x.wType == "ECHIP_I").ToList();
                    SelectedGetRollingCenterLst_CHIPI = GetRollingCenterLst_CHIPI.FirstOrDefault();

                    //EIOU && ESPIOU
                    //_Rst2 = null;
                    //_Rst2 = GetRollingCenterSourceHistoryRst.Where(x => x.wType == "EIOU" || x.wType == "ESPIOU")
                    //        .GroupBy(l => l.wGuid)
                    //        .Select(cl => new {
                    //            wGuid = cl.First().wGuid,
                    //            wCurrCode = cl.First().wCurrCode,
                    //            wRefNo = cl.First().wRefNo,
                    //            wAmount = cl.Sum(c => c.wAmount)
                    //        }).ToList();

                    //List<GetRollingCenterSourceHistoryModel> IOUModelLst = new List<GetRollingCenterSourceHistoryModel>();
                    //foreach (var item in _Rst2) {
                    //    IOUModelLst.Add(new GetRollingCenterSourceHistoryModel() {
                    //        wRefNo = item.wRefNo,
                    //        wCurrCode = item.wCurrCode,
                    //        wGuid = GetIOUSourceTypeString(item.wGuid),
                    //        wAmount = item.wAmount

                    //    });
                    //}

                    GetRollingCenterLst_IOU = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus == 'C' && (x.wType == "EIOU" || x.wType == "ESPIOU")).ToList();
                    SelectedGetRollingCenterLst_IOU = GetRollingCenterLst_IOU.FirstOrDefault();

                    GetRollingCenterLst_FIOU = GetRollingCenterSourceHistoryRst.Where(x => x.wStatus == 'C' && (x.wType == "FIOU")).ToList();
                    _SelectedGetRollingCenterLst_FOU = GetRollingCenterLst_FIOU.FirstOrDefault();

                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }

        private string GetChipSourceTypeString(string pGuid) {
            string rtn = "";

            foreach (var item in GetRollingCenterSourceHistoryRst
                    .Where(x => (x.wType == "CASH" || x.wType == "ECHIP_B") && x.wGuid == pGuid)) {
                if (rtn != "")
                    rtn = rtn + "/";

                rtn = rtn + SourceTypeOptLst.Options.Where(x => x.Key == item.wSourceType).FirstOrDefault().Title;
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

        //private string GetChipISourceTypeString(string pGuid) {
        //    string rtn = "";

        //    foreach (var item in GetRollingCenterSourceHistoryRst
        //            .Where(x => (x.wType == "ECHIP_I") && x.wGuid == pGuid)) {
        //        if (rtn != "")
        //            rtn = rtn + "/";

        //        rtn = rtn + SourceTypeOptLst.Options.Where(x => x.Key == item.wSourceType).FirstOrDefault().Title;
        //    }

        //    return rtn;

        //}

        //private string GetIOUSourceTypeString(string pGuid) {
        //    string rtn = "";

        //    foreach (var item in GetRollingCenterSourceHistoryRst
        //            .Where(x => (x.wType == "EIOU" || x.wType == "ESPIOU") && x.wGuid == pGuid)) {
        //        if (rtn != "")
        //            rtn = rtn + "/";

        //        rtn = rtn + RollSource.Options_RollSource_IOUPenalty.Where(x => x.Key == item.wSourceType).FirstOrDefault().Title;
        //    }

        //    return rtn;

        //}

        private async void LoadCardHistory(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid
                };

                GetRollingCenterSourceHistory_RollingCardRp _a = await _repository.GetRollingCenterSourceHistory_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {


                    //GetRollingCenterSourceHistory_RollingCardRst = _a.wLst.ToList();


                    List<GetRollingCenterSourceHistoryModel> RollingLst = new List<GetRollingCenterSourceHistoryModel>();
                    var _Rst = _a.wLst;
                    //        .GroupBy(l => new { l.wGuid, l.wCardCode, l.wRefNo })
                    //        .Select(cl => new {
                    //            wGuid = cl.First().wGuid,
                    //            wCardCode = cl.First().wCardCode,
                    //            //wAgentCodeIn = cl.First().wAgentCodeIn,
                    //            wAgentCode_Display = cl.First().wAgentCode_Display,
                    //            wAgentCode = cl.First().wAgentCode,
                    //            wAgentCName = cl.First().wAgentCName,
                    //            wRefNo = cl.First().wRefNo,
                    //            wInDateTime = cl.First().wInDateTime,
                    //            wOutDateTime = cl.First().wOutDateTime,
                    //            wCardStatus = cl.First().wCardStatus,
                    //            wCaptialAmount = cl.Sum(c => c.wAmount),
                    //            wAmount = cl.Sum(c => c.wTotSetAmt)
                    //        }).ToList();


                    int _SeqNo = 0;

                    foreach (var item in _a.wLst) {
                        RollingLst.Add(new GetRollingCenterSourceHistoryModel() {
                            // wAgentCodeIn = item.wAgentCodeIn,
                            wGuid = item.wGuid,
                            wCardCode = item.wCardCode,
                            wRefNo = item.wRefNo,

                            wCaptialAmount = item.wAmount ?? 0,
                            wAmount = item.wTotSetAmt ?? 0,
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

                        CardListData = new DataList<GetRollTranDtlByTranNoResult>();
                        if (item.wCardStatus == 'O' && item.wIsSuspend == "N") {
                            _SeqNo = _SeqNo + 1;

                            CardListData.Add(new GetRollTranDtlByTranNoResult {
                                RowID = 0,
                                wCompNo = LoginInfo.wCompNo,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wCardCode = item.wCardCode,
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
            }
        }

        private void ResetAgent() {
            if (UcAgentVM != null)
                UcAgentVM.Reset();
            // selectedRollTran = null;
            // UcAgentRollingInfoVM.wAgentCodeIn = string.Empty;
            UcNationVM.StartAddressList = new AddressList {
                CountryCode = string.Empty,
                CityCode = string.Empty,
                CountyCode = string.Empty,
                ProvinceCode = string.Empty
            };
            UcNationVM.VisDetail = Visibility.Collapsed;
            wIsSkipNation = "N";

            //if (RollingTranDtlData != null) {
            //    RollingTranDtlData = new ObservableCollection<GetRollTranDtlByTranNoResult>();
            //   __pTranNo = string.Empty;
            //}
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
                LoadRollingCentreDtl(_a.wLst.Select(x => x.wBatchGuid).FirstOrDefault());
            }
        }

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
                    GetRollingCenterSourceHistoryRst = _RstLst;

                    if (_RstLst.Where(x => x.wType == "CASH").Any()) {

                        TypeCR = "CASH";
                        wDrawAmount = _RstLst.Where(x => x.wType == "CASH").Select(x => x.wAmount).FirstOrDefault();

                    } else if (_RstLst.Where(x => x.wType == "CARD").Any()) {

                        TypeCR = "CARD";
                        wDrawAmount = _RstLst.Where(x => x.wType == "CARD").Select(x => x.wAmount).FirstOrDefault();

                    } else if (_RstLst.Where(x => x.wType == "ECHIP_B").Any()) {

                        RateType = "D";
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


                    }


                    ChipILst = new DataList<GetRollingCenterSourceHistoryResult>(_RstLst.Where(x => x.wType == "ECHIP_I"));
                    IOULst = new DataList<GetRollingCenterSourceHistoryResult>(_RstLst.Where(x => x.wType == "EIOU" || x.wType == "ESPIOU"));




                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }

        //private async void LoadCardDtl(string pBatchGuid) {

        //    try {

        //        GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
        //            pBatchGuid = pBatchGuid,
        //            pStatus = 'O'
        //        };

        //        GetRollingCenterSourceHistory_RollingCardRp _a = await _repository.GetRollingCenterSourceHistory_RollingCardAsync(_rt);
        //        if (_a.msg == "OK" && _a.wRecordCount > 0) {


        //            //GetRollingCenterSourceHistory_RollingCardRst = _a.wLst.ToList();


        //            List<GetRollTranDtlByTranNoResult> RollingLst = new List<GetRollTranDtlByTranNoResult>();

        //            int _SeqNo = 0;
        //            foreach (var item in _a.wLst) {

        //                _SeqNo = _SeqNo + 1;
        //                RollingLst.Add(new GetRollTranDtlByTranNoResult() {


        //                    RowID = item.RowID,
        //                    wCompNo = LoginInfo.wCompNo,
        //                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
        //                    wCardCode = item.wCardCode,
        //                    wCashAmt = 0,
        //                    wCapitalAmt = 0,
        //                    wIOUAmt = 0,
        //                    wCIOUAmt = 0,
        //                    wMIOUAmt = 0,
        //                    wSetType = "NORM",
        //                    wIsKeyType = false,
        //                    wInDateTime = item.wInDateTime,
        //                    wSeqNo = _SeqNo


        //                });
        //            }

        //            CardListData = new DataList<GetRollTranDtlByTranNoResult>(RollingLst);


        //        }


        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, ex.Message);
        //    }
        //}

        private void Call_FinancialCentre() {
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                    bAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pDisplayType = FinancialDisplayType.ALL,
                    wCurrCode = UcCompanyCurrVM.wCurrCode,
                    wRollingBatchGuid = curBatchGuid
                }, true, ActionType.NONE, false);
            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private void OnAddNewIOUCommand() {
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {

                    CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2,
                       new ModelBase() { bAgentCodeIn = UcAgentVM.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROLLCENTERDTL, bRollingBatchGuid = curBatchGuid, bCurrCode = UcCompanyVM.wCurrCode }, true, ActionType.INSERT, false);

                }
            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private void OnOutsideCommand(object pObject) {
            string pRtnToken = "CounterRollOutSide";
            GetRollingCenterSourceHistoryModel pRecord = (GetRollingCenterSourceHistoryModel)pObject;

            string[] RefNoLst = IOULst.Select(x => x.wRefNo).ToArray();

            CreatePopup(typeof(PopupRollingCenterLeaveView), pRtnToken, new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wRefNo,
                wAgentCardCodeDisplay = pRecord.wCardCode,
                wAgentCode_Display = pRecord.wAgentCode_Display,
                wAgentCode = pRecord.wAgentCode,
                wRollingKey = pRecord.wCaptialAmount,
                wCurrCode = pRecord.wCurrCode,
                wCName = pRecord.wAgentCName,
                wRareType = Convert.ToChar(RateType),
                wUsedIOU = RefNoLst

                //wShowType = pRecord.wShowType
            }, true);
        }

        private void OnSwitchEditCommand() {
            VisCardDtl = Visibility.Collapsed;
            VisEditForm = Visibility.Visible;
            VisHistoryDtl = Visibility.Collapsed;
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
            //wIsLocalCapital = wLst.OrderBy(q => q.wSeqNo).FirstOrDefault().wIsLocalCapital;
        }



        private void LoadHistoryDtlByType(string pData) {
            VisCardDtl = Visibility.Collapsed;
            VisEditForm = Visibility.Collapsed;
            VisHistoryDtl = Visibility.Visible;



            switch (pData) {
                case "CASH":
                    wHistoryTitle = Lang.txtTransferCentre + Lang.txtAgentSummaryDetail;
                    if (SelectedGetRollingCenterLst_CR != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == SelectedGetRollingCenterLst_CR.wGuid && (x.wType == "CASH" || x.wType == "ECHIP_B")).ToList();
                    break;
                case "ECHIP_I":
                    wHistoryTitle = Lang.type_ICR + Lang.txtAgentSummaryDetail;
                    if (SelectedGetRollingCenterLst_CHIPI != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == SelectedGetRollingCenterLst_CHIPI.wGuid && x.wType == "ECHIP_I").ToList();
                    break;
                case "EIOU":
                    wHistoryTitle = Lang.txtMarker + Lang.txtAgentSummaryDetail;
                    if (SelectedGetRollingCenterLst_IOU != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == SelectedGetRollingCenterLst_IOU.wGuid && x.wType == "EIOU").ToList();
                    break;
                case "FOU":
                    wHistoryTitle = Lang.txtMarker + Lang.txtAgentSummaryDetail;
                    if (SelectedGetRollingCenterLst_FOU != null)
                        this.HistoryDtlLst = this.GetRollingCenterSourceHistoryRst.Where(x => x.wGuid == SelectedGetRollingCenterLst_FOU.wGuid && x.wType == "FIOU").ToList();
                    break;


            }




        }

        private async void OnAddCard() {

            //string _cardCodeType = "";
            //string _refNo = "";

            //Base.BaseService.GetCardCodeRp _lst = await GetCardCode(new Base.BaseService.GetCardCodeRt() {
            //    pCompNo = LoginInfo.wCompNo,
            //    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
            //    pRefNo = _refNo,
            //    pType = _cardCodeType
            //});
            int _SeqNo = 0;

            if (CardListData.Count > 0) {
                if (CardListData.Where(x => x.wCardCode == "").Any()) {
                    ShowMessage(DialogType.Warning, Lang.msgFillCardNo);
                    return;
                }
                _SeqNo = CardListData.Max(x => x.wSeqNo) + 1;
            }

            GetRollTranDtlByTranNoResult NewRst = new GetRollTranDtlByTranNoResult() {
                RowID = 0,
                wCompNo = LoginInfo.wCompNo,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wCardCode = "",
                wCashAmt = 0,
                wCapitalAmt = 0,
                wIOUAmt = 0,
                wCIOUAmt = 0,
                wMIOUAmt = 0,
                wSetType = "KEY",
                wIsKeyType = false,
                wSeqNo = _SeqNo

            };

            CardListData.Add(NewRst);
            RaisePropertyChanged("CardListData");
        }

        private async void GetChipTranList(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                    pStatus = 'O',
                    pType = "ECHIP_B",

                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    List<GetRollingCenterSourceHistoryModel> chipmodelLst = new List<GetRollingCenterSourceHistoryModel>();
                    var _Rst = _a.wLst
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

                    RaisePropertyChanged("ChipTranLst");

                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }

        private async void GetChipIList(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                    pStatus = 'O',
                    pType = "ECHIP_I",

                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    foreach (var item in _a.wLst) {
                        if (!ChipILst.Where(x => x.wGuid == item.wGuid).Any()) {
                            ChipILst.Add(item);
                        }
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }

        private async void GetIOUList(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid,
                    pStatus = 'O',
                    pType = "",

                };

                GetRollingCenterSourceHistoryRp _a = await _repository.GetRollingCenterSourceHistoryAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    foreach (var item in _a.wLst.Where(x => x.wType == "EIOU" || x.wType == "ESPIOU")) {
                        if (!IOULst.Where(x => x.wGuid == item.wGuid).Any()) {
                            IOULst.Add(item);
                        }
                    }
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
                //RollingBatchModel rbm = new RollingBatchModel();
                //rbm.RollingHdr = new List<RollingHeaderModel>();
                //rbm.RollingDtl = new List<RollingDetailModel>();
                //rbm.RollingHdr.Add(new RollingHeaderModel() {
                //    wTmpRowID = 1,
                //    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                //    wCompNo = LoginInfo.wCompNo,
                //    wCageCodeIn = LoginInfo.wCageCodeIn,
                //    wCounter = LoginInfo.wCounter,
                //    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8).Date,
                //    wShift = Convert.ToChar(LoginInfo.wInputShift),
                //    wRollDateTime = DateTime.UtcNow.AddHours(8),
                //    wChipCode = wChipCode,
                //    wCurrCode = UcCompanyCurrVM.wCurrCode,
                //    wStatus = 'O',
                //    wCustType = 'N', //????????????
                //    wPlayType = wPlayType,
                //    wSettleCurrCode = UcCompanyCurrVM.wCurrCode,
                //    wUpdBy = (base.UpdateUserRid ?? AssignUpdateUserRid) ?? 0,
                //    wUpdDt = DateTime.UtcNow.AddHours(8),
                //    wBatchGuid = curBatchGuid,
                //    wIsMthInterestRoll = 'N', //??????????
                //    wIsLocalCapital = 'N', //??????????
                //    wIsSkipNation = Convert.ToChar(wIsSkipNation),
                //    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                //    wIsRealCash = wDrawAmount != 0 ? "Y" : "N",
                //    wCashAmt = wDrawAmount
                //});
                //foreach (GetRollTranDtlByTranNoResult rollData in CardListData) {
                //    if (rollData.wCashAmt != 0 || rollData.wCapitalAmt != 0 || rollData.wIOUAmt != 0 || rollData.wMIOUAmt != 0 || rollData.wCIOUAmt != 0) {
                //        rbm.RollingDtl.Add(new RollingDetailModel() {
                //            wTmpHdrRowID = 1,
                //            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                //            wTranRowID = 0,
                //            wTranNo = "",
                //            wCardCode = rollData.wCardCode,
                //            wCashAmt = rollData.wCashAmt ?? 0,
                //            wCapitalAmt = rollData.wCapitalAmt ?? 0,
                //            wIOUAmt = rollData.wIOUAmt ?? 0,
                //            wCIOUAmt = rollData.wCIOUAmt ?? 0,
                //            wMIOUAmt = rollData.wMIOUAmt,
                //            wSettleInstantTranNo = "",
                //            wRefNoOperate = rollData.wRefNoOperate,
                //            wRefNoForeign = rollData.wRefNoForeign,
                //            wRefNoBPlay = rollData.wRefNoBPlay,
                //            wIOURefNo = rollData.wIOURefNo,
                //            wShowType = "",
                //            wTelbSessionID = rollData.wTelbSessionID ?? 0,
                //            wRemark = rollData.wRemark,
                //            wSetType = rollData.wSetType,
                //            wGuid = __Guid,
                //            wRolling = rollData.wSetType == "KEY" ? ((rollData.wCashAmt ?? 0) + (rollData.wCapitalAmt ?? 0) + (rollData.wIOUAmt ?? 0) + (rollData.wCIOUAmt ?? 0) + (rollData.wMIOUAmt)) : rollData.wRolling,
                //            //wRollSource VARCHAR(15),
                //            wChipType = "A",
                //            wIsOperateTran = 'N',
                //            wPassShowTypeCheck = 'N'
                //        });
                //    }
                //}

                //SetRollingBatchRt rt = new SetRollingBatchRt();
                //rt.pCompNo = LoginInfo.wCompNo;
                //rt.pRollingModel = rbm;
                //rt.pAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //rt.pBatchGuid = curBatchGuid;
                //SetRollingBatchRp _rtn = await _repository.SetRollingV2(rt);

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

            //to do checking

            GetRollTranDtlByTranNoResult SelectData = ((GetRollTranDtlByTranNoResult)sender);

            switch (e.PropertyName) {
                case "wRolling":
                    SelectData.wIsEditTotal = true;
                    //Step:
                    //1. Find Used Amount
                    //2. Find Avaliable Source Amount
                    //3. Set Card Amount
                    decimal wRolling = SelectData.wRolling;
                    decimal ResourceCash_Avaliable = 0;
                    decimal ResourceCapital_Avaliable = 0;
                    decimal ResourceIOU_Avaliable = 0;
                    decimal ResourceMIOU_Avaliable = 0;
                    decimal ResourceCIOU_Avaliable = 0;

                    //1. Find Used Amount
                    decimal ResourceCash_Used = this.CardListData.Where(x => x.wCardCode != SelectData.wCardCode).Select(x => x.wCashAmt).Sum() ?? 0;
                    decimal ResourceCapital_Used = this.CardListData.Where(x => x.wCardCode != SelectData.wCardCode).Select(x => x.wCapitalAmt).Sum() ?? 0;
                    decimal ResourceIOU_Used = this.CardListData.Where(x => x.wCardCode != SelectData.wCardCode).Select(x => x.wIOUAmt).Sum() ?? 0;
                    decimal ResourceMIOU_Used = this.CardListData.Where(x => x.wCardCode != SelectData.wCardCode).Select(x => x.wMIOUAmt).Sum();
                    decimal ResourceCIOU_Used = this.CardListData.Where(x => x.wCardCode != SelectData.wCardCode).Select(x => x.wCIOUAmt).Sum() ?? 0;

                    //2. Find Avaliable Source Amount
                    if (RateType == "D")
                        ResourceCash_Avaliable = wDrawAmount - ResourceCash_Used;
                    else
                        ResourceCash_Avaliable = (ChipTranLst.Select(x => x.wAmount).Sum() + IOULst.Where(x => x.wSourceType == "HOLD_STORE").Select(x => x.wAmount).Sum()) - ResourceCash_Used;

                    ResourceCapital_Avaliable = IOULst.Where(x => (x.wSourceType == "CAPITAL" || x.wSourceType == "CAPITAL_M" ||
                                                                        x.wSourceType == "CREDIT" || x.wSourceType == "HOLD_COMM" || x.wSourceType == "MTHINT_M"))
                                                                .Select(x => x.wAmount).Sum() - ResourceCapital_Used;
                    ResourceIOU_Avaliable = IOULst.Where(x => x.wSourceType == "IOU").Select(x => x.wAmount).Sum() - ResourceIOU_Used;
                    ResourceCIOU_Avaliable = IOULst.Where(x => x.wSourceType == "CIO").Select(x => x.wAmount).Sum() - ResourceCIOU_Used;
                    ResourceMIOU_Avaliable = IOULst.Where(x => x.wSourceType == "MTHINT").Select(x => x.wAmount).Sum() - ResourceMIOU_Used;

                    //3. Set Card Amount

                    //Capital
                    if (ResourceCapital_Avaliable > 0) {
                        if (ResourceCapital_Avaliable >= wRolling) {
                            SelectData.wCapitalAmt = wRolling;
                            return;
                        } else {
                            SelectData.wCapitalAmt = ResourceCapital_Avaliable;
                            wRolling = wRolling - ResourceCapital_Avaliable;
                            if (wRolling == 0) {
                                return;
                            }
                        }
                    }

                    //Cash
                    if (ResourceCash_Avaliable > 0) {
                        if (ResourceCash_Avaliable >= wRolling) {
                            SelectData.wCashAmt = wRolling;
                            return;
                        } else {
                            SelectData.wCashAmt = ResourceCash_Avaliable;
                            wRolling = wRolling - ResourceCash_Avaliable;
                            if (wRolling == 0) {
                                return;
                            }
                        }
                    }

                    //MINT
                    if (ResourceMIOU_Avaliable > 0) {
                        if (ResourceMIOU_Avaliable >= wRolling) {
                            SelectData.wMIOUAmt = wRolling;
                            return;
                        } else {
                            SelectData.wMIOUAmt = ResourceMIOU_Avaliable;
                            wRolling = wRolling - ResourceMIOU_Avaliable;
                            if (wRolling == 0) {
                                return;
                            }
                        }
                    }

                    //IOU
                    if (ResourceIOU_Avaliable > 0) {
                        if (ResourceIOU_Avaliable >= wRolling) {
                            SelectData.wIOUAmt = wRolling;
                            return;
                        } else {
                            SelectData.wIOUAmt = ResourceIOU_Avaliable;
                            wRolling = wRolling - ResourceIOU_Avaliable;
                            if (wRolling == 0) {
                                return;
                            }
                        }
                    }

                    //CIOU
                    if (ResourceCIOU_Avaliable > 0) {
                        if (ResourceIOU_Avaliable >= wRolling) {
                            SelectData.wCIOUAmt = wRolling;
                            return;
                        } else {
                            SelectData.wCIOUAmt = ResourceCIOU_Avaliable;
                            wRolling = wRolling - ResourceCIOU_Avaliable;
                            if (wRolling == 0) {
                                return;
                            }
                        }
                    }
                    //SelectedCardData = SelectData;


                    break;
                case "wCapitalAmt":
                case "wCashAmt":
                case "wMIOUAmt":
                case "wIOUAmt":
                case "wCIOUAmt":
                    if (!SelectData.wIsEditTotal)
                        SelectData.wRolling = (SelectData.wCapitalAmt + SelectData.wCashAmt + SelectData.wMIOUAmt + SelectData.wIOUAmt + SelectData.wCIOUAmt) ?? 0;
                    else
                        SelectData.wIsEditTotal = false;
                    //SelectedCardData = SelectData;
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
            IsSavePrint = true;
            SaveData();
            base.Run_SavePrintCommand();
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
                GetIOUList(curBatchGuid);
                IsEnableAgentInfo = false;
            }

            if (pFunctionCd == ViewModelCode.FINANCIAL_CENTRE.ToString() && pRtnType == PopupResultType.Success) {
                GetChipTranList(curBatchGuid);
                IsEnableAgentInfo = false;
            }

            if (pFunctionCd == ViewModelCode.POPROLLINGCHIPI.ToString() && pRtnType == PopupResultType.Success) {
                //GetChipTranList(curBatchGuid);
                LoadData(curBatchGuid);
                IsEnableAgentInfo = false;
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
                    wRollingKey = pRecord.wCaptialAmount,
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
                    wRollingKey = pRecord.wCaptialAmount,
                    wCurrCode = pRecord.wCurrCode,
                    wCName = pRecord.wAgentCName,
                    wRareType = Convert.ToChar(RateType),
                    wCardCode = pRecord.wCardCode,
                    wShowType = pRecord.wType

                }, true);
            } else {

                GetRollingCenterSourceHistoryResult pRecord = (GetRollingCenterSourceHistoryResult)pObject;
                CreatePopup(typeof(PopupRollingCenterICRView), pRtnToken, new RollingTranModel() {
                    wBatchGuid = curBatchGuid,
                    wGuid = pRecord.wGuid,
                    wAgentCodeIn = pRecord.wAgentCodeIn,
                    bRefNo = pRecord.wRefNo,
                    wAgentCode_Display = pRecord.wAgentCode_Display,
                    wAgentCode = pRecord.wAgentCode,
                    wRollingKey = pRecord.wAmount,
                    wCurrCode = pRecord.wCurrCode,
                    wCName = pRecord.wAgentCName,
                    wRareType = Convert.ToChar(RateType),
                    wShowType = pRecord.wType


                }, true);
            }
        }

        private void Reset() {
            curBatchGuid = "";
            wDrawAmount = 0;
            GetRollingCenterLst_CR = new List<GetRollingCenterSourceHistoryModel>();
            SelectedGetRollingCenterLst_CR = new GetRollingCenterSourceHistoryModel();
            GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryResult>();
            SelectedGetRollingCenterLst_CHIPI = new GetRollingCenterSourceHistoryResult();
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
            OnSwitchEditCommand();
        }


        #endregion


    }
}
