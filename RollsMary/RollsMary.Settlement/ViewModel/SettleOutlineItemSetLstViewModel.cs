using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleOutlineItemSetLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemSetLstViewModel>(TypeKey);
        }

        #region properties
        private ISettlementRepository __repository;

        private int __pxCompNo = 0;

        private string __playTypeCode;
        private string __currCode;
        private string __chipCode;
        private decimal __rateTot;
        private string __pxCageCodeIn = string.Empty;
        private string __focusTextBox = string.Empty;
        //用於存全部的記錄

        private bool _isAutoLoad = false;
        #endregion

        public SettleOutlineItemSetLstViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
            //config event
            ChipCodeChange = new RelayCommand<object>(LoadMCurrLst);
            RollTypeChanged = new RelayCommand<string>(RollType_Changed);
            lvSettleItemSetDefLoad = new RelayCommand(InitLvSettleItemSetDef);
        }

        #region ICommand
        //cbChipCode_SelectionChanged
        public ICommand ChipCodeChange { get; set; }

        public ICommand RollTypeChanged { get; set; }

        public ICommand lvSettleItemSetDefLoad { get; set; }

        public ICommand ChkAllCommand { get; set; }

        private ICommand _RateChange;
        public ICommand RateChange {
            get {
                if (_RateChange == null) {
                    _RateChange = new RelayCommand<object>(SetChangeStatus_Def);
                }
                return _RateChange;
            }
        }

        private ICommand _CommRateLeave;
        public ICommand CommRateLeave {
            get {
                if (_CommRateLeave == null) {
                    _CommRateLeave = new RelayCommand<object>(CommRate_LostFocus);
                }
                return _CommRateLeave;
            }
        }

        private ICommand __textFocusCommand;
        public ICommand TextFocusCommand {
            get {
                if (__textFocusCommand == null) {
                    __textFocusCommand = new RelayCommand<object>(OnTextFocusCommand);
                }
                return __textFocusCommand;
            }
        }

        private ICommand _DrinkRateLeave;
        public ICommand DrinkRateLeave {
            get {
                if (_DrinkRateLeave == null) {
                    _DrinkRateLeave = new RelayCommand<object>(DrinkRate_LostFocus);
                }
                return _DrinkRateLeave;
            }
        }
        #endregion

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();

                    //公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        //pCompIsShowAllCompany = false,
                        //pCompIsShowComp = false,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false,
                        pCompIsShowAllCompany = false,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.global_txtYearMth,
                        pParentPanel = ParentPanel.NormalPanel,
                    });
                    //線組
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtLineGrp,
                        pText_Text_Ext = "(A-Z)"
                    });
                    _spvm.UcCompanyVM.IsShowAllLocation = false;
                    _spvm.UcCompanyVM.IsShowAllCompany = false;
                    _spvm.UcCompanyVM.IsCurrCodeEnabled = false;
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    //_spvm.UcCompanyVM.IsCompanyAll = false;
                    //_spvm.UcCompanyVM.IsCompanyAllGrp = false;
                    _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
                }
                InitControl();
                return _spvm;
            }
        }

        //ListView
        private DataList<GetOutLineSettleItemSetResult> _SettleItemSetDefLst;
        public DataList<GetOutLineSettleItemSetResult> SettleItemSetDefLst { get { return _SettleItemSetDefLst; } set { Set(() => SettleItemSetDefLst, ref _SettleItemSetDefLst, value); } }
        //RollTypeCodeLst
        private ObservableCollection<GetRollTypeResult> _RollTypeCodeLst;
        public ObservableCollection<GetRollTypeResult> RollTypeCodeLst { get { return _RollTypeCodeLst; } set { Set(() => RollTypeCodeLst, ref _RollTypeCodeLst, value); } }
        //ChipCodeLst
        private ObservableCollection<GetChipResult> _ChipCodeLst;
        public ObservableCollection<GetChipResult> ChipCodeLst { get { return _ChipCodeLst; } set { Set(() => ChipCodeLst, ref _ChipCodeLst, value); } }
        //CurrCodeLst
        private ObservableCollection<CurrencyModel> _CurrCodeLst;
        public ObservableCollection<CurrencyModel> CurrCodeLst { get { return _CurrCodeLst; } set { Set(() => CurrCodeLst, ref _CurrCodeLst, value); } }

        private GetOutLineSettleItemSetResult _SettleItemSetDef;
        public GetOutLineSettleItemSetResult SettleItemSetDef { get { return _SettleItemSetDef; } set { Set(() => SettleItemSetDef, ref _SettleItemSetDef, value); } }

        private GetRollTypeResult _rollTypeCode;
        public GetRollTypeResult rollTypeCode { get { return _rollTypeCode; } set { Set(() => rollTypeCode, ref _rollTypeCode, value); } }

        private string _chipCode = "";
        public string chipCode { get { return _chipCode; } set { Set(() => chipCode, ref _chipCode, value); } }

        private string _currCode = "";
        public string currCode { get { return _currCode; } set { Set(() => currCode, ref _currCode, value); } }

        private string _playTypeCode = "";
        public string playTypeCode { get { return _playTypeCode; } set { Set(() => playTypeCode, ref _playTypeCode, value); } }

        private bool _isDefBusy;
        public bool IsDefBusy { get { return _isDefBusy; } set { Set(() => IsDefBusy, ref _isDefBusy, value); } }

        private Visibility _VisSpChip = Visibility.Collapsed;
        public Visibility VisSpChip { get { return _VisSpChip; } set { Set(() => VisSpChip, ref _VisSpChip, value); } }

        private Visibility _VisSpCurr = Visibility.Collapsed;
        public Visibility VisSpCurr { get { return _VisSpCurr; } set { Set(() => VisSpCurr, ref _VisSpCurr, value); } }

        private Visibility _VisSpPlayType = Visibility.Collapsed;
        public Visibility VisSpPlayType { get { return _VisSpPlayType; } set { Set(() => VisSpPlayType, ref _VisSpPlayType, value); } }

        private bool __isPreLoad = false;

        private string __HideColumnsDef = "30";
        public string HideColumnsDef { get { return __HideColumnsDef; } set { Set(() => HideColumnsDef, ref __HideColumnsDef, value); } }
        #endregion

        #region 控制lvSettleItemSetDef的列名
        private string _txtComp = Lang.wComp;
        public string txtComp { get { return _txtComp; } set { Set(() => txtComp, ref _txtComp, value); } }

        private string _txtAgentCode01D = Lang.wTopShare;
        public string txtAgentCode01D { get { return _txtAgentCode01D; } set { Set(() => txtAgentCode01D, ref _txtAgentCode01D, value); } }

        private string _txtAgentCode02D = Lang.global_txtAgentTypeShare;
        public string txtAgentCode02D { get { return _txtAgentCode02D; } set { Set(() => txtAgentCode02D, ref _txtAgentCode02D, value); } }

        private string _txtAgentCode03D = Lang.wUpperAgent1;
        public string txtAgentCode03D { get { return _txtAgentCode03D; } set { Set(() => txtAgentCode03D, ref _txtAgentCode03D, value); } }

        private string _txtAgentCode04D = Lang.wUpperAgent2;
        public string txtAgentCode04D { get { return _txtAgentCode04D; } set { Set(() => txtAgentCode04D, ref _txtAgentCode04D, value); } }

        private string _txtAgentCode05D = Lang.wUpperAgent3;
        public string txtAgentCode05D { get { return _txtAgentCode05D; } set { Set(() => txtAgentCode05D, ref _txtAgentCode05D, value); } }

        private string _txtAgentCode06D = Lang.wUpperAgent4;
        public string txtAgentCode06D { get { return _txtAgentCode06D; } set { Set(() => txtAgentCode06D, ref _txtAgentCode06D, value); } }

        private string _txtAgentCode07D = Lang.wUpperAgent5;
        public string txtAgentCode07D { get { return _txtAgentCode07D; } set { Set(() => txtAgentCode07D, ref _txtAgentCode07D, value); } }

        private string _txtAgentCode08D = Lang.wUpperAgent6;
        public string txtAgentCode08D { get { return _txtAgentCode08D; } set { Set(() => txtAgentCode08D, ref _txtAgentCode08D, value); } }

        private string _txtAgentCodeD = Lang.wAgent;
        public string txtAgentCodeD { get { return _txtAgentCodeD; } set { Set(() => txtAgentCodeD, ref _txtAgentCodeD, value); } }
        #endregion

        #region public functions

        public override void Preload() {
            if (!base.CheckRollingIsAllowToUseThisFunction()) {
                return;
            }
            __isPreLoad = true;
            LoadRollType();
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEOUTLINEITEMSETLST;
            TitleName = "SETTLEOUTLINEITEMSETLST";
            this.TitleName = Lang.typeSETTLEOUTLINEITEMSETLST_Core;
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region prviate functions

        void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //if (e.PropertyName == "wLocation") {
            //    _spvm.UcCompanyVM.wCageCodeIn = _spvm.UcCompanyVM.CompanyResult.Select(m => m.wCageCodeIn).FirstOrDefault();
            //}

            if (e.PropertyName == "wCompNo") {
                //if (e.PropertyName == "wCageCodeIn") {
                if (SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo)) {
                    VisSpPlayType = Visibility.Visible;
                    VisSpChip = Visibility.Visible;
                    //VisSpRefresh = Visibility.Visible;
                } else {
                    VisSpPlayType = Visibility.Collapsed;
                    VisSpChip = Visibility.Collapsed;
                    //VisSpRefresh = Visibility.Collapsed;
                }

                if (_spvm.UcCompanyVM.SelectedLocation.wLocationGrp == "mac01" || SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo)) {
                    VisSpCurr = Visibility.Visible;
                } else {
                    VisSpCurr = Visibility.Collapsed;
                }
                //}

                LoadMCurrency(false);
            }
        }

        //加載cbCurrCode數據源
        private void LoadMCurrLst(object chipCode) {
            GetChipResult _selectItem = chipCode as GetChipResult;
            if (_selectItem != null) {
                string _chipCodeAvailable = _selectItem.wCurrCodeRelate;
                List<CurrencyModel> _currList = new List<CurrencyModel>();
                _currList.Add(new CurrencyModel { wCurrCode = "", wCName = Lang.global_txtSelectAll });
                if (_chipCodeAvailable != "") {
                    string[] _includeCurrCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    foreach (string i in _includeCurrCode) {
                        _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
                    }
                } else {
                    if (_spvm.UcCompanyVM.SelectedCompany != null) {
                        UcCompanyModel _Company = SysInfo.UcCompany.Where(e => e.wCompNo == _spvm.UcCompanyVM.wCompNo).FirstOrDefault();
                        _chipCodeAvailable = _Company.wCurrCodeAvailable;
                        string[] _includeCurrCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        foreach (string i in _includeCurrCode) {
                            _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
                        }
                    }
                }
                CurrCodeLst = new ObservableCollection<CurrencyModel>(_currList);
                currCode = "";
            } else {
                if (CurrCodeLst != null) {
                    CurrCodeLst.Clear();
                }
            }
        }

        private async void LoadMCurrency(bool loadData = true) {
            GetChipRt _rt = new GetChipRt() {
                pCompNo = _spvm.UcCompanyVM.wCompNo == 0 ? LoginInfo.wCompNo : _spvm.UcCompanyVM.wCompNo
            };
            GetChipRp _u = await __repository.GetChip(_rt);
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                List<GetChipResult> _temp = new List<GetChipResult>();
                _temp.Add(new GetChipResult { wChipCode = "", wCurrCodeRelate = "", wCName = Lang.global_txtSelectAll });
                _temp.AddRange(_u.wLst.ToList());
                ChipCodeLst = new ObservableCollection<GetChipResult>(_temp.OrderBy(e => e.wChipCode));
            } else {
                if (ChipCodeLst != null) {
                    ChipCodeLst.Clear();
                }
            }

            InputSetting();
        }

        private void InputSetting() {
            chipCode = "";
            currCode = "";
            playTypeCode = "";
        }

        private void InitControl() {
            if (LoginInfo.wNotForRolling != "Y") {
                _spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
                InputSetting();
            }

            _isAutoLoad = false;
        }

        private void RollType_Changed(string value) {
            if (SettleItemSetDefLst != null) {
                SettleItemSetDefLst.Clear();
            }

            if (value != null)
                InputSetting();

            if (_isAutoLoad && (!__isPreLoad))
                LoadData();
            __isPreLoad = false;
        }

        private void InitLvSettleItemSetDef() {
            if (LoginInfo.wRollVer == AcsRollVer.MVC_SUN01.ToString()) {
                // SunCity
                txtComp = Lang.wComp;
                txtAgentCode01D = Lang.wTopShare;
                txtAgentCode02D = Lang.global_txtShare;
                txtAgentCode03D = Lang.wUpperAgent1;
                txtAgentCode04D = Lang.wUpperAgent2;
                txtAgentCode05D = Lang.wUpperAgent3;
                txtAgentCode06D = Lang.wUpperAgent4;
                txtAgentCode07D = Lang.wUpperAgent5;
                txtAgentCode08D = Lang.wUpperAgent6;

                txtAgentCodeD = Lang.wAgent;
            } else if (LoginInfo.wRollVer == AcsRollVer.MVC_CM01.ToString()) {
                // Common
                txtComp = "";
                txtAgentCode01D = Lang.wTopShare;
                txtAgentCode02D = Lang.global_txtShare;
                txtAgentCode03D = Lang.wUpperAgent1;
                txtAgentCode04D = Lang.wAgent;
                txtAgentCode05D = "";

                txtAgentCodeD = "";
            }
        }

        private async void LoadData() {
            await Task.Run(() => HideColumnSetting());
            //HideColumnSetting();

            LoadSettleDefSet();
        }

        private async void LoadSettleDefSet() {
            IsBusy = true;
            try {
                __pxCompNo = LoginInfo.wCompNo;
                string _compName = "";
                string _locationGrp = string.Empty;
                __pxCageCodeIn = LoginInfo.wCageCodeIn;

                if (_spvm.UcCompanyVM.SelectedCompany != null) {
                    __pxCompNo = (int)_spvm.UcCompanyVM.wCompNo;
                    __pxCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                    _compName = _spvm.UcCompanyVM.SelectedCompany.wCName;
                    _locationGrp = _spvm.UcCompanyVM.SelectedCompany.wLocationGrp;
                }

                //__periodCodeIn = ucYearMth.BindingPeriodCodeIn;
                string __rollTypeCode = rollTypeCode.wRollTypeCode;
                //__playTypeCode = SysInfo.IsManilaComp(__pxCompNo) ? playTypeCode.Key : null;
                __chipCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) && !string.IsNullOrEmpty(chipCode) ? ChipCodeLst.Where(e => e.wCurrCodeRelate == chipCode).Select(e => e.wChipCode).FirstOrDefault() : null;
                __currCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) || _locationGrp == "mac01" ? currCode : null;
                GetOutLineSettleItemSetRt _rt = new GetOutLineSettleItemSetRt() {
                    pCompNo = __pxCompNo,
                    //bCageCodeIn = __pxCageCodeIn,
                    pCageCodeIn = __pxCageCodeIn,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pRollTypeCode = __rollTypeCode,
                    pPlayTypeCode = playTypeCode,
                    pChipCode = __chipCode,
                    pCurrCode = __currCode,
                    pType = "OD",
                    pStatus = "",
                    pAgentCodeIn = "",
                    pAgentSrcMode = "0",
                    pAgentCName = "",
                    pAgentEName = "",
                    pTel = "",
                    pLang = "",
                    pOpenFrDate = null,
                    pOpenToDate = null,
                    pCommRate = -1,
                    pDrinkRate = -1,
                    pRollingOnly = "N",
                    pLineGrp = String.IsNullOrWhiteSpace(SearchPanelVM.wText1) ? LoginInfo.wLineGrp : SearchPanelVM.wText1,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };
                GetOutLineSettleItemSetRp _u = await __repository.GetOutLineSettleItemSet(_rt);
                if (_u.wRecordCount > 0) {
                    _isAutoLoad = true;

                    if (SysInfo.IsAllSelectRollModeComp(__pxCompNo)) {
                        SettleItemSetDefLst = new DataList<GetOutLineSettleItemSetResult>(_u.wLst.Where(q => (q.wPlayTypeCode ?? "") != "").OrderBy(q => q.wAgentCode).ThenBy(q => q.wAgentCode09).ThenBy(q => q.wAgentCode08).ThenBy(q => q.wAgentCode07).ThenBy(q => q.wAgentCode06)
                                                                .ThenBy(q => q.wAgentCode05).ThenBy(q => q.wAgentCode04).ThenBy(q => q.wAgentCode03).ThenBy(q => q.wAgentCode02).ThenBy(q => q.wAgentCode01));
                        SettleItemSetDef = SettleItemSetDefLst.FirstOrDefault();
                    } else {
                        SettleItemSetDefLst = new DataList<GetOutLineSettleItemSetResult>(_u.wLst.OrderBy(q => q.wAgentCode).ThenBy(q => q.wAgentCode09).ThenBy(q => q.wAgentCode08).ThenBy(q => q.wAgentCode07).ThenBy(q => q.wAgentCode06)
                                                .ThenBy(q => q.wAgentCode05).ThenBy(q => q.wAgentCode04).ThenBy(q => q.wAgentCode03).ThenBy(q => q.wAgentCode02).ThenBy(q => q.wAgentCode01));
                        SettleItemSetDef = SettleItemSetDefLst.FirstOrDefault();
                    }
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (SettleItemSetDefLst != null) {
                        SettleItemSetDefLst.Clear();
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void HideColumnSetting() {
            string _locationGrp = _spvm.UcCompanyVM.CompanyResult.FirstOrDefault().wLocationGrp;

            /*
                HideColumnsDef:
                1  <-- 籌碼代號
                2  <-- 貨幣
                3  <-- 投注方法
                5  <-- txtAgentCode08D
                13 <-- txtComp
                15 <-- (股東,代理) 回現金%
                17 <-- 澳門結算
            */

            if (SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo)) {
                // 馬尼拉 case
                HideColumnsDef = "5,13,15,17";
            } else {
                if (_locationGrp == "mac01") {
                    // 澳門 case
                    HideColumnsDef = "1,3,5,13,15,17";
                } else {
                    // 非 馬尼拉 & 澳門 case
                    HideColumnsDef = "1,2,3,5,13,14";
                }
            }

            // Setting Base on Rolling System Version -- not Common case 出返
            if (LoginInfo.wRollVer != AcsRollVer.MVC_CM01.ToString()) {
                HideColumnsDef = HideColumnsDef.Replace(",5", "");
                HideColumnsDef = HideColumnsDef.Replace(",13", "");
            }

            // Roll Type 現金 case 出返
            if (rollTypeCode.wRollTypeCode == "C") {
                HideColumnsDef = HideColumnsDef.Replace(",14", "");
            }

        }

        private async void LoadRollType() {
            GetRollTypeRt _rt = new GetRollTypeRt() { pCompNo = LoginInfo.wCompNo };
            GetRollTypeRp _u = await __repository.GetRollType(_rt);
            if (_u.wRecordCount > 0) {
                RollTypeCodeLst = new ObservableCollection<GetRollTypeResult>(_u.wLst);
                rollTypeCode = RollTypeCodeLst.FirstOrDefault();
            } else {
                if (RollTypeCodeLst != null) {
                    RollTypeCodeLst.Clear();
                }
                if (rollTypeCode != null) {
                    rollTypeCode = null;
                }
            }

            if (SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo)) {
                VisSpPlayType = Visibility.Visible;
                VisSpChip = Visibility.Visible;
                //VisSpRefresh = Visibility.Visible;
            } else {
                VisSpPlayType = Visibility.Collapsed;
                VisSpChip = Visibility.Collapsed;
                //VisSpRefresh = Visibility.Collapsed;
            }

            if (_spvm.UcCompanyVM.SelectedLocation.wLocationGrp == "mac01" || SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo)) {
                VisSpCurr = Visibility.Visible;
            } else {
                VisSpCurr = Visibility.Collapsed;
            }

            LoadMCurrency();
        }

        private async void SaveData() {

            List<GetOutLineSettleItemSetResult> _tempResult = new List<GetOutLineSettleItemSetResult>();
            if (SettleItemSetDefLst != null)
                _tempResult.AddRange(SettleItemSetDefLst.GetChange().ToList());

            if (_tempResult.Count > 0) {
                try {
                    IsBusy = true;
                    List<GetSettleItemSetResult> _saveLst = new List<GetSettleItemSetResult>();
                    _tempResult.ForEach(e => _saveLst.Add(e.CastWithPropertyNames<GetSettleItemSetResult>()));
                    SetSettleItemSetRt _rt = new SetSettleItemSetRt() { pData = _saveLst.ToArray(), pCompNo = _spvm.UcCompanyVM.wCompNo, bMainCompNo = LoginInfo.wCompMainNo, pLineGrp = LoginInfo.wLineGrp, pUpdBy = base.UpdateUserRid ?? 0, bActionType = 'U' };
                    SetSettleItemSetRp _rtn = await __repository.SetSettleItemSet(_rt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        LoadData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                } finally {
                    IsBusy = false;
                }
            }

        }

        private void CommRate_LostFocus(object pData) {
            SettleItemSetDef = pData as GetOutLineSettleItemSetResult;
            if (SettleItemSetDef != null) {
                __rateTot = (decimal)(SettleItemSetDef.wCompCommRate + SettleItemSetDef.wCommRate01 + SettleItemSetDef.wCommRate02 + SettleItemSetDef.wCommRate03 + SettleItemSetDef.wCommRate04 + SettleItemSetDef.wCommRate05 +
                                       (SettleItemSetDef.wCommRate06 ?? 0) + (SettleItemSetDef.wCommRate07 ?? 0) + (SettleItemSetDef.wCommRate08 ?? 0) + (SettleItemSetDef.wCommRate09 ?? 0) + (SettleItemSetDef.wCommRate ?? 0) +
                                       (SettleItemSetDef.wRewardsCommRate01 ?? 0));
                SettleItemSetDef.wCommRateTot = (decimal)(__rateTot);
            }
        }

        private void DrinkRate_LostFocus(object pData) {
            SettleItemSetDef = pData as GetOutLineSettleItemSetResult;
            if (SettleItemSetDef != null) {
                __rateTot = (decimal)(SettleItemSetDef.wCompDrinkRate + SettleItemSetDef.wDrinkRate01 + SettleItemSetDef.wDrinkRate02 + SettleItemSetDef.wDrinkRate03 + SettleItemSetDef.wDrinkRate04 + SettleItemSetDef.wDrinkRate05 +
                                    (SettleItemSetDef.wDrinkRate06 ?? 0) + (SettleItemSetDef.wDrinkRate07 ?? 0) + (SettleItemSetDef.wDrinkRate08 ?? 0) + (SettleItemSetDef.wDrinkRate09 ?? 0) + (SettleItemSetDef.wDrinkRate ?? 0) +
                                    (SettleItemSetDef.wRewardsDrinkRate01 ?? 0));

                SettleItemSetDef.wDrinkRateTot = (decimal)(__rateTot);
            }
        }

        private void SetChangeStatus_Def(object pData) {
            SettleItemSetDef = pData as GetOutLineSettleItemSetResult;
            if (SettleItemSetDef != null) {
                SettleItemSetDef.wPeriodCodeIn = GetPeriodCodeIn();
                SettleItemSetDef.wStatus = "C";

            }
        }

        private string GetPeriodCodeIn() {
            DateTime _cutOff = new DateTime(2017, 03, 31, 7, 59, 59);

            string _codeIn = "";
            string _cageCode = "_00";

            if (System.DateTime.Now > _cutOff)
                _cageCode = "_" + LoginInfo.wCageCode;

            string __periodCodeIn = LoginInfo.wCompNo.ToString() + "_" + _spvm.UcDateVM.wYear + _spvm.UcDateVM.wMonth + _cageCode;
            string[] _periodCodeInAry = __periodCodeIn.Split("_".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            _periodCodeInAry[0] = _spvm.UcCompanyVM.wCompNo.ToString();
            _codeIn = string.Join("_", _periodCodeInAry);
            return _codeIn;

        }

        private void OnTextFocusCommand(object param) {
            var textBox = param as TextBox;
            if (textBox != null && __focusTextBox != textBox.Name) {
                __focusTextBox = textBox.Name;
                textBox.SelectAll();
            }
        }
        #endregion
    }
}
