using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View;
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
using System.Reflection;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    public class PokerSettleItemSetLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null)
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            if (_spvm != null) {
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerSettleItemSetLstViewModel>(TypeKey);
        }

        #region properties
        private IPokerRepository __repository;
        //用於存全部的記錄        
        private List<GetAgentByCodeResult> __AgentLst = new List<GetAgentByCodeResult>();
        private string __isOverseaLocation = "N";
        private int __pxCompNo = 0;

        private string __playTypeCode;
        private string __currCode;
        private string __chipCode;

        private string __pxCageCodeIn = string.Empty;

        private string __nuName;
        private decimal __rateTot;
        private decimal __defCommTot, __defDrinkTot = 0;
        private string __gridAgentField, __tbAgentFieldCheck;
        private DataList<GetPokerSettleItemSetResult> __SettleItemSetTot;
        private DataList<GetPokerSettleItemSetResult> __origSettleItemSetTot;
        private bool _isAutoLoad = false;

        private TextBox __tbAgentCode;
        private string __focusTextBox = string.Empty;
        #endregion

        public PokerSettleItemSetLstViewModel(IPokerRepository pRepository) {
            __repository = pRepository;
            //config event
            ChipCodeChange = new RelayCommand(LoadMCurrLst);
            RollTypeChanged = new RelayCommand<string>(RollType_Changed);
            lvSettleItemSetDefLoad = new RelayCommand(InitLvSettleItemSetDef);
            lvSettleItemSetLoad = new RelayCommand(InitLvSettleItemSet);
            //ChkCommand = new RelayCommand<bool>(ChkRecord);
            ChkAllCommand = new RelayCommand<bool>(ChkAllRecord);
        }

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
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //連下線,單一,介紹人
                    List<Option> options1 = new List<Option>();
                    options1.Add(new Option() { Key = "0", Title = Lang.txtWithDownLv });
                    options1.Add(new Option() { Key = "1", Title = Lang.global_txtStanda });
                    options1.Add(new Option() { Key = "2", Title = Lang.wIntroducerCodeIn });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 4,
                        pUcList_ItemList = options1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //中文姓名
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 5,
                        pText_Text = Lang.global_txtCName,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //英文姓名
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 6,
                        pText_Text = Lang.global_txtEName,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //開戶日期-至
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pVisibility = true,
                        pSeq = 7,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pDatePeriod_txtDatePeriod = Lang.wAgentCreateDate,
                        pParentPanel = ParentPanel.AdvPanel

                    });
                    //電話
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text3,
                        pVisibility = true,
                        pSeq = 8,
                        pText_Text = Lang.wTel,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //主要語言
                    List<Option> options2 = RollsMary.Share.Global.OptionLst.MainLangTypeLst.OptionsCH;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 9,
                        pUcList_ItemListName = Lang.wLang1,
                        pUcList_ItemList = options2,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //類型
                    List<Option> options3 = new List<Option>();
                    options3.Add(new Option() { Key = "", Title = Lang.txtAll });
                    options3.Add(new Option() { Key = "C", Title = Lang.global_btnEnter });
                    options3.Add(new Option() { Key = "O", Title = Lang.txtSettleSetNotConfirm });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList3,
                        pVisibility = true,
                        pSeq = 10,
                        pUcList_ItemList = options3,
                        pUcList_ItemListName = Lang.wTranType,
                        pParentPanel = ParentPanel.AdvPanel

                    });
                    //本月有轉碼
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.CheckBox1,
                        pVisibility = true,
                        pSeq = 11,
                        pCheckBox_Content = Lang.txtHavePokerRollOnly,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //佣金率
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text4,
                        pVisibility = true,
                        pSeq = 12,
                        pText_Text = Lang.wCommRate,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //飲食率
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text5,
                        pVisibility = false,
                        pSeq = 13,
                        pText_Text = Lang.wDrinkRate,
                        pParentPanel = ParentPanel.AdvPanel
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

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 15;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        //RollTypeCodeLst
        private ObservableCollection<Option> _RollTypeCodeLst;
        public ObservableCollection<Option> RollTypeCodeLst { get { return _RollTypeCodeLst; } set { Set(() => RollTypeCodeLst, ref _RollTypeCodeLst, value); } }
        //ChipCodeLst
        //private ObservableCollection<GetChipResult> _ChipCodeLst;
        //public ObservableCollection<GetChipResult> ChipCodeLst { get { return _ChipCodeLst; } set { Set(() => ChipCodeLst, ref _ChipCodeLst, value); } }
        //CurrCodeLst
        private ObservableCollection<CurrencyModel> _CurrCodeLst;
        public ObservableCollection<CurrencyModel> CurrCodeLst { get { return _CurrCodeLst; } set { Set(() => CurrCodeLst, ref _CurrCodeLst, value); } }

        //ListView
        private DataList<GetPokerSettleItemSetResult> _SettleItemSetDefLst;
        public DataList<GetPokerSettleItemSetResult> SettleItemSetDefLst { get { return _SettleItemSetDefLst; } set { Set(() => SettleItemSetDefLst, ref _SettleItemSetDefLst, value); } }

        private DataList<GetPokerSettleItemSetResult> _SettleItemSetLst;
        public DataList<GetPokerSettleItemSetResult> SettleItemSetLst { get { return _SettleItemSetLst; } set { Set(() => SettleItemSetLst, ref _SettleItemSetLst, value); } }

        private DataList<GetPokerSettleItemSetResult> _LastSettleItemSetLst;
        public DataList<GetPokerSettleItemSetResult> LastSettleItemSetLst { get { return _LastSettleItemSetLst; } set { Set(() => LastSettleItemSetLst, ref _LastSettleItemSetLst, value); } }


        private GetPokerSettleItemSetResult _SettleItemSetDef, _SettleItemSet;
        public GetPokerSettleItemSetResult SettleItemSetDef { get { return _SettleItemSetDef; } set { Set(() => SettleItemSetDef, ref _SettleItemSetDef, value); } }
        public GetPokerSettleItemSetResult SettleItemSet { get { return _SettleItemSet; } set { Set(() => SettleItemSet, ref _SettleItemSet, value); } }

        //ListView上面幾個控件的可見性
        private Visibility _VisSpChip = Visibility.Collapsed;
        public Visibility VisSpChip { get { return _VisSpChip; } set { Set(() => VisSpChip, ref _VisSpChip, value); } }

        private Visibility _VisSpCurr = Visibility.Collapsed;
        public Visibility VisSpCurr { get { return _VisSpCurr; } set { Set(() => VisSpCurr, ref _VisSpCurr, value); } }

        private Visibility _VisSpPlayType = Visibility.Collapsed;
        public Visibility VisSpPlayType { get { return _VisSpPlayType; } set { Set(() => VisSpPlayType, ref _VisSpPlayType, value); } }

        //private Visibility _VisSpRefresh = Visibility.Collapsed;
        //public Visibility VisSpRefresh { get { return _VisSpRefresh; } set { Set(() => VisSpRefresh, ref _VisSpRefresh, value); } }

        private Visibility _VisSpAction = Visibility.Visible;
        public Visibility VisSpAction { get { return _VisSpAction; } set { Set(() => VisSpAction, ref _VisSpAction, value); } }

        private Visibility _VisSettleItemSetLst = Visibility.Visible;
        public Visibility VisSettleItemSetLst { get { return _VisSettleItemSetLst; } set { Set(() => VisSettleItemSetLst, ref _VisSettleItemSetLst, value); } }

        private Visibility _VisLastSettleItemSetLst = Visibility.Collapsed;
        public Visibility VisLastSettleItemSetLst { get { return _VisLastSettleItemSetLst; } set { Set(() => VisLastSettleItemSetLst, ref _VisLastSettleItemSetLst, value); } }

        private bool __isPreLoad = false;


        #region 設置列名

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

        #region 控制lvSettleItemSet的列名
        private string _txtAgentCode01 = Lang.wTopShare;
        public string txtAgentCode01 { get { return _txtAgentCode01; } set { Set(() => txtAgentCode01, ref _txtAgentCode01, value); } }

        private string _txtAgentCode02 = Lang.global_txtShare;
        public string txtAgentCode02 { get { return _txtAgentCode02; } set { Set(() => txtAgentCode02, ref _txtAgentCode02, value); } }

        private string _txtAgentCode03 = Lang.global_txtShare;
        public string txtAgentCode03 { get { return _txtAgentCode03; } set { Set(() => txtAgentCode03, ref _txtAgentCode03, value); } }

        private string _txtAgentCode04 = Lang.txtUpLvAgent;
        public string txtAgentCode04 { get { return _txtAgentCode04; } set { Set(() => txtAgentCode04, ref _txtAgentCode04, value); } }

        private string _txtAgentCode05 = Lang.txtUpLvAgent;
        public string txtAgentCode05 { get { return _txtAgentCode05; } set { Set(() => txtAgentCode05, ref _txtAgentCode05, value); } }

        private string _txtAgentCode06 = Lang.txtUpLvAgent;
        public string txtAgentCode06 { get { return _txtAgentCode06; } set { Set(() => txtAgentCode06, ref _txtAgentCode06, value); } }

        private string _txtAgentCode07 = Lang.txtUpLvAgent;
        public string txtAgentCode07 { get { return _txtAgentCode07; } set { Set(() => txtAgentCode07, ref _txtAgentCode07, value); } }

        private string _txtAgentCode08 = Lang.txtUpLvAgent;
        public string txtAgentCode08 { get { return _txtAgentCode08; } set { Set(() => txtAgentCode08, ref _txtAgentCode08, value); } }

        private string _txtAgentCode = Lang.wAgent;
        public string txtAgentCode { get { return _txtAgentCode; } set { Set(() => txtAgentCode, ref _txtAgentCode, value); } }

        private string _txtIntroAgent01 = Lang.txtOtherCodeIn1;
        public string txtIntroAgent01 { get { return _txtIntroAgent01; } set { Set(() => txtIntroAgent01, ref _txtIntroAgent01, value); } }

        private string _txtIntroAgent02 = Lang.txtOtherCodeIn2;
        public string txtIntroAgent02 { get { return _txtIntroAgent02; } set { Set(() => txtIntroAgent02, ref _txtIntroAgent02, value); } }

        private string _txtIntroAgent03 = Lang.txtOtherCodeIn3;
        public string txtIntroAgent03 { get { return _txtIntroAgent03; } set { Set(() => txtIntroAgent03, ref _txtIntroAgent03, value); } }

        private string _txtIntroAgent04 = Lang.txtOtherCodeIn4;
        public string txtIntroAgent04 { get { return _txtIntroAgent04; } set { Set(() => txtIntroAgent04, ref _txtIntroAgent04, value); } }

        private string _txtIntroAgent05 = Lang.txtOtherCodeIn5;
        public string txtIntroAgent05 { get { return _txtIntroAgent05; } set { Set(() => txtIntroAgent05, ref _txtIntroAgent05, value); } }

        //private string _txtRewardsAgent01 = Lang.txtRewardsAgent01;
        //public string txtRewardsAgent01 { get { return _txtRewardsAgent01; } set { Set(() => txtRewardsAgent01, ref _txtRewardsAgent01, value); } }
        #endregion

        //控制兩個ListView前三列顯示
        //private string _wDisplayCCP = "N";
        //public string wDisplayCCP { get { return _wDisplayCCP; } set { Set(() => wDisplayCCP, ref _wDisplayCCP, value); } }

        //private string _wDisplayCurr = "N";
        //public string wDisplayCurr { get { return _wDisplayCurr; } set { Set(() => wDisplayCurr, ref _wDisplayCurr, value); } }

        //控制公司的可見
        //private string _wDisplayComp = "Y";
        //public string wDisplayComp { get { return _wDisplayComp; } set { Set(() => wDisplayComp, ref _wDisplayComp, value); } }

        //控制wAgentCode08的可見性
        //private string _wDisplayAgent08 = "Y";
        //public string wDisplayAgent08 { get { return _wDisplayAgent08; } set { Set(() => wDisplayAgent08, ref _wDisplayAgent08, value); } }

        //控制wSttleCurrCode的可見性
        //private string _wDisplaySettleCurrCode = "Y";
        //public string wDisplaySettleCurrCode { get { return _wDisplaySettleCurrCode; } set { Set(() => wDisplaySettleCurrCode, ref _wDisplaySettleCurrCode, value); } }

        //控制wDrinkToCashRate
        //private string _wDisplayDrinkToCashRate = "Y";
        //public string wDisplayDrinkToCashRate { get { return _wDisplayDrinkToCashRate; } set { Set(() => wDisplayDrinkToCashRate, ref _wDisplayDrinkToCashRate, value); } }

        #endregion

        private Option _rollTypeCode;
        public Option rollTypeCode { get { return _rollTypeCode; } set { Set(() => rollTypeCode, ref _rollTypeCode, value); } }

        private string _chipCode = "";
        public string chipCode { get { return _chipCode; } set { Set(() => chipCode, ref _chipCode, value); } }

        private string _currCode = "";
        public string currCode { get { return _currCode; } set { Set(() => currCode, ref _currCode, value); } }

        private string _playTypeCode = "";
        public string playTypeCode { get { return _playTypeCode; } set { Set(() => playTypeCode, ref _playTypeCode, value); } }

        private string _wPeriodSelect;
        public string wPeriodSelect { get { return _wPeriodSelect; } set { Set(() => wPeriodSelect, ref _wPeriodSelect, value); } }

        private bool _isDefBusy;
        public bool IsDefBusy { get { return _isDefBusy; } set { Set(() => IsDefBusy, ref _isDefBusy, value); } }

        private string __HideColumns = "30";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __HideColumnsDef = "30";
        public string HideColumnsDef { get { return __HideColumnsDef; } set { Set(() => HideColumnsDef, ref __HideColumnsDef, value); } }
        #endregion

        #region ICommand
        //cbChipCode_SelectionChanged
        public ICommand ChipCodeChange { get; set; }

        //btnRefersh_Click
        public ICommand RefershCommand { get; set; }

        public ICommand RollTypeChanged { get; set; }

        //DefaultCommRate_ValueChanged
        private ICommand _CommRateLeave;
        public ICommand CommRateLeave {
            get {
                if (_CommRateLeave == null) {
                    _CommRateLeave = new RelayCommand<object>(CommRate_LostFocus);
                }
                return _CommRateLeave;
            }
        }

        private ICommand _RateChange;
        public ICommand RateChange {
            get {
                if (_RateChange == null) {
                    _RateChange = new RelayCommand<object>(SetChangeStatus_Def);
                }
                return _RateChange;
            }
        }

        //DefaultDrinkRate_LostFocus
        private ICommand _DrinkRateLeave;
        public ICommand DrinkRateLeave {
            get {
                if (_DrinkRateLeave == null) {
                    _DrinkRateLeave = new RelayCommand<object>(DrinkRate_LostFocus);
                }
                return _DrinkRateLeave;
            }
        }

        //cbCheckAll_Click
        public ICommand ChkAllCommand { get; set; }

        //cbCheck_Click
        private ICommand __ChkCommand;

        public ICommand ChkCommand {
            get {
                if (__ChkCommand == null) {
                    __ChkCommand = new RelayCommand<object>((param) => ChkRecord((GetPokerSettleItemSetResult)param));
                }
                return __ChkCommand;
            }
        }

        //IndivdualCommRate_LostFocus
        private ICommand _IndivdualCommRateLeave;
        public ICommand IndivdualCommRateLeave {
            get {
                if (_IndivdualCommRateLeave == null) {
                    _IndivdualCommRateLeave = new RelayCommand<object>(IndivdualCommRate_LostFocus);
                }
                return _IndivdualCommRateLeave;
            }
        }

        //IndivdualDrinkRate_LostFocus
        private ICommand _IndivdualDrinkRateLeave;
        public ICommand IndivdualDrinkRateLeave {
            get {
                if (_IndivdualDrinkRateLeave == null) {
                    _IndivdualDrinkRateLeave = new RelayCommand<object>(IndivdualDrinkRate_LostFocus);
                }
                return _IndivdualDrinkRateLeave;
            }
        }

        private ICommand _Rate_IndChange;
        public ICommand Rate_IndChange {
            get {
                if (_Rate_IndChange == null) {
                    _Rate_IndChange = new RelayCommand<object>(SetChangeStatus_Ind);
                }
                return _Rate_IndChange;
            }
        }

        //tbAgentCode08_LostFocus
        private ICommand _AgentCodeLeave;
        public ICommand AgentCodeLeave {
            get {
                if (_AgentCodeLeave == null) {
                    _AgentCodeLeave = new RelayCommand<object>(AgentCode_LostFocus);
                }
                return _AgentCodeLeave;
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

        private ICommand _SettleCodeChange;
        public ICommand SettleCodeChange {
            get {
                if (_SettleCodeChange == null) {
                    _SettleCodeChange = new RelayCommand<object>(SetChangeSettleCode);
                }
                return _SettleCodeChange;
            }
        }

        private ICommand _SettleCodeChangeDef;
        public ICommand SettleCodeChangeDef {
            get {
                if (_SettleCodeChangeDef == null) {
                    _SettleCodeChangeDef = new RelayCommand<object>(SetChangeSettleCodeDef);
                }
                return _SettleCodeChangeDef;
            }
        }

        // dgSettleItemSetDef_Loaded        
        public ICommand lvSettleItemSetDefLoad { get; set; }

        //dgSettleItemSet_Loaded
        public ICommand lvSettleItemSetLoad { get; set; }

        #endregion

        #region public functions

        public override void Preload() {
            if (!base.CheckRollingIsAllowToUseThisFunction()) {
                return;
            }
            __isPreLoad = true;
            LoadRollType();
            LoadMCurrLst();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Set_ViewModel() {
            //FunctionCd = ViewModelCode.SETTLEITEMSETLST;
            FunctionCd = ViewModelCode.POKERSETTLEITEMSETLST;
            TitleName = "SettleItemSetLst";
            this.TitleName = Lang.typePOKERSETTLEITEMSETLST_Core;
            base.Set_ViewModel();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POKERSETTLEITEMSETDTL };
            CreatePopup(typeof(PokerSettleItemSetDtlView), "", _param, true, ActionType.INSERT);

            base.Run_AddCommand();
        }

        public override void Run_ExportCommand() {
            //OnExportData();
            base.Run_ExportCommand();
        }

        public override bool Before_SaveCommand() {
            decimal __IOUCommRate = decimal.Parse(SysInfo.mSysTable.Where(m => m.wItemCode == "POKER_IOU_COMMRATE").Select(s => s.wValue).FirstOrDefault());
            decimal __CashCommRate = decimal.Parse(SysInfo.mSysTable.Where(m => m.wItemCode == "POKER_CASH_COMMRATE").Select(s => s.wValue).FirstOrDefault());

            foreach (GetPokerSettleItemSetResult s in SettleItemSetLst) {

                decimal _totComm = s.CommRateTot.GetValueOrDefault();
                //s.CompCommRate.GetValueOrDefault() +
                //s.CommRate01.GetValueOrDefault() +
                //s.CommRate02.GetValueOrDefault() +
                //s.CommRate03.GetValueOrDefault() +
                //s.CommRate04.GetValueOrDefault() +
                //s.CommRate05.GetValueOrDefault() +
                //s.CommRate06.GetValueOrDefault() +
                //s.CommRate07.GetValueOrDefault() +
                //s.CommRate08.GetValueOrDefault() +
                //s.CommRate09.GetValueOrDefault() +
                //s.CommRate10.GetValueOrDefault() +
                //s.IntroCommRate01.GetValueOrDefault() +
                //s.IntroCommRate02.GetValueOrDefault() +
                //s.IntroCommRate03.GetValueOrDefault() +
                //s.IntroCommRate04.GetValueOrDefault() +
                //s.IntroCommRate05.GetValueOrDefault();

                if (s.RollTypeCode == "I" && _totComm != __IOUCommRate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.poker_msgCommRateMustEqualTo, __IOUCommRate.ToString()));
                    return false;
                }

                if (s.RollTypeCode == "C" && _totComm != __CashCommRate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.poker_msgCommRateMustEqualTo, __CashCommRate.ToString()));
                    return false;
                }

                //SettleItemSetDef = GetPokerSettleItemSetDef(s.wCurrCode, s.wChipCode, s.wPlayTypeCode ?? "");
                //// Check not greater than default setting
                //if (SettleItemSetDef != null) {
                //    SettleItemSetDef.CommRateTot = (decimal)(SettleItemSetDef.CompCommRate + SettleItemSetDef.CommRate01 + SettleItemSetDef.CommRate02 + SettleItemSetDef.CommRate03 + SettleItemSetDef.CommRate04 + SettleItemSetDef.CommRate05 +
                //       (SettleItemSetDef.CommRate06 ?? 0) + (SettleItemSetDef.CommRate07 ?? 0) + (SettleItemSetDef.CommRate08 ?? 0) + (SettleItemSetDef.CommRate09 ?? 0) + (SettleItemSetDef.CommRate ?? 0) +
                //       (SettleItemSetDef.RewardsCommRate01 ?? 0));

                //    SettleItemSetDef.DrinkRateTot = (decimal)(SettleItemSetDef.CompDrinkRate + SettleItemSetDef.DrinkRate01 + SettleItemSetDef.DrinkRate02 + SettleItemSetDef.DrinkRate03 + SettleItemSetDef.DrinkRate04 + SettleItemSetDef.DrinkRate05 +
                //                    (SettleItemSetDef.DrinkRate06 ?? 0) + (SettleItemSetDef.DrinkRate07 ?? 0) + (SettleItemSetDef.DrinkRate08 ?? 0) + (SettleItemSetDef.DrinkRate09 ?? 0) + (SettleItemSetDef.DrinkRate ?? 0) +
                //                    (SettleItemSetDef.RewardsDrinkRate01 ?? 0));

                //    s.wCommRateTot = (decimal)(s.wCompCommRate + s.wCommRate01 + s.wCommRate02 + s.wCommRate03 + s.wCommRate04 + s.wCommRate05 +
                //       (s.wCommRate06 ?? 0) + (s.wCommRate07 ?? 0) + (s.wCommRate08 ?? 0) + (s.wCommRate09 ?? 0) + (s.wCommRate ?? 0) +
                //       (s.wRewardsCommRate01 ?? 0));

                //    s.wDrinkRateTot = (decimal)(s.wCompDrinkRate + s.wDrinkRate01 + s.wDrinkRate02 + s.wDrinkRate03 + s.wDrinkRate04 + s.wDrinkRate05 +
                //        (s.wDrinkRate06 ?? 0) + (s.wDrinkRate07 ?? 0) + (s.wDrinkRate08 ?? 0) + (s.wDrinkRate09 ?? 0) + (s.wDrinkRate ?? 0) +
                //        (s.wRewardsDrinkRate01 ?? 0));
                //}
                //if (s.wCommRateTot > SettleItemSetDef.CommRateTot || s.wCommRateTot < 0) {
                //    ShowMessage(DialogType.Caution, Lang.txtMsgInfoCommRateGreatThanDefaultOrNegative);
                //    return false;
                //}
                //if (s.wDrinkRateTot > SettleItemSetDef.DrinkRateTot || s.wDrinkRateTot < 0) {
                //    ShowMessage(DialogType.Caution, Lang.txtMsgInfoCommRateGreatThanDefaultOrNegative);
                //    return false;
                //}

                //Check Reward Comm || Reward Drink > 0 Then Check Agent Exist
                //if ((s.wRewardsCommRate01 > 0 || s.wRewardsDrinkRate01 > 0) && String.IsNullOrEmpty(s.wRewardsCodeIn01)) {
                //    ShowMessage(DialogType.Caution, Lang.txtCOMP + Lang.txtMDWinLossReportWarningMsg);
                //    return false;
                //}
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetPokerSettleItemSetResult>(pListView);
        //}
        #endregion

        #region private functions

        //ucCompany_SelectedChanged_Completed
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

                //LoadMCurrency(false);
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadByPage();
                    }
                    break;
            }
        }

        private void InitControl() {
            if (LoginInfo.wNotForRolling != "Y") {
                _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(e => e.Key == "0").FirstOrDefault();
                _spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList.Where(e => e.Key == "O").FirstOrDefault();
                _spvm.wCheckBox1 = "Y";
                _spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
                RoleCheck();
            }

            _isAutoLoad = false;
        }

        private void RoleCheck() {
            VersionSetting();
        }
        //加載兩個ListView
        private async void LoadData() {
            await Task.Run(() => HideColumnSetting());
            //HideColumnSetting();

            LoadSettleDefSet();
            LoadSettleSet();
        }

        private async void LoadSettleDefSet() {
            IsDefBusy = true;
            try {
                __pxCompNo = LoginInfo.wCompNo;
                string _compName = "";
                string _locationGrp = string.Empty;
                __isOverseaLocation = LoginInfo.wIsOverseaLocation;
                __pxCageCodeIn = LoginInfo.wCageCodeIn;

                if (_spvm.UcCompanyVM.SelectedCompany != null) {
                    __pxCompNo = (int)_spvm.UcCompanyVM.wCompNo;
                    __pxCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                    _compName = _spvm.UcCompanyVM.SelectedCompany.wCName;
                    _locationGrp = _spvm.UcCompanyVM.SelectedCompany.wLocationGrp;
                    __isOverseaLocation = _spvm.UcCompanyVM.SelectedLocation.wIsOverseaLocation;
                }

                //__periodCodeIn = ucYearMth.BindingPeriodCodeIn;
                string __rollTypeCode = rollTypeCode.Key;
                //__playTypeCode = SysInfo.IsManilaComp(__pxCompNo) ? playTypeCode.Key : null;
                __chipCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) && !string.IsNullOrEmpty(chipCode) ? chipCode : null;
                __currCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) || _locationGrp == "mac01" ? currCode : null;
                GetPokerSettleItemSetRt _rt = new GetPokerSettleItemSetRt() {
                    pCompNo = __pxCompNo,
                    //bCageCodeIn = __pxCageCodeIn,
                    pCageCodeIn = __pxCageCodeIn,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pRollTypeCode = __rollTypeCode,
                    //pPlayTypeCode = playTypeCode,
                    //pChipCode = __chipCode,
                    pCurrCode = __currCode,
                    pType = "D",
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
                    //pDrinkRate = -1,
                    pRollingOnly = "N",
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };
                GetPokerSettleItemSetRp _u = await __repository.GetPokerSettleItemSetAsync(_rt);
                if (_u.wRecordCount > 0) {
                    if (SysInfo.IsAllSelectRollModeComp(__pxCompNo)) {
                        SettleItemSetDefLst = new DataList<GetPokerSettleItemSetResult>(_u.wLst.OrderBy(q => q.AgentCode).ThenBy(q => q.AgentCode09).ThenBy(q => q.AgentCode08).ThenBy(q => q.AgentCode07).ThenBy(q => q.AgentCode06)
                                                                .ThenBy(q => q.AgentCode05).ThenBy(q => q.AgentCode04).ThenBy(q => q.AgentCode03).ThenBy(q => q.AgentCode02).ThenBy(q => q.AgentCode01));
                        SettleItemSetDef = SettleItemSetDefLst.FirstOrDefault();
                    } else {
                        SettleItemSetDefLst = new DataList<GetPokerSettleItemSetResult>(_u.wLst.OrderBy(q => q.AgentCode).ThenBy(q => q.AgentCode09).ThenBy(q => q.AgentCode08).ThenBy(q => q.AgentCode07).ThenBy(q => q.AgentCode06)
                                                .ThenBy(q => q.AgentCode05).ThenBy(q => q.AgentCode04).ThenBy(q => q.AgentCode03).ThenBy(q => q.AgentCode02).ThenBy(q => q.AgentCode01));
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
                IsDefBusy = false;
            }
        }

        private async void LoadSettleSet() {
            try {
                IsBusy = true;

                if (SettleItemSetLst != null) {
                    SettleItemSetLst = null;
                }

                __pxCompNo = LoginInfo.wCompNo;
                string _compName = "";
                string _locationGrp = string.Empty;
                __isOverseaLocation = LoginInfo.wIsOverseaLocation;
                __pxCageCodeIn = LoginInfo.wCageCodeIn;
                if (_spvm.UcCompanyVM.SelectedCompany != null) {
                    __pxCompNo = (int)_spvm.UcCompanyVM.wCompNo;
                    __pxCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                    _compName = _spvm.UcCompanyVM.SelectedCompany.wCageCName;
                    _locationGrp = _spvm.UcCompanyVM.SelectedCompany.wLocationGrp;
                    __isOverseaLocation = _spvm.UcCompanyVM.SelectedLocation.wIsOverseaLocation;
                }
                //InputSetting();
                //__periodCodeIn = ucYearMth.BindingPeriodCodeIn;
                string __rollTypeCode = rollTypeCode == null ? "" : rollTypeCode.Key;
                //__playTypeCode = SysInfo.IsManilaComp(__pxCompNo) ? playTypeCode.Key : null;
                __chipCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) && !string.IsNullOrEmpty(chipCode) ? chipCode : null;
                __currCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) || _locationGrp == "mac01" ? currCode : null;
                string _status = _spvm.UcList3VM.SelectedItem.Key;
                string _agentCodeIn = (_spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.wAgentCodeIn : "";
                string _agentSrcMode = _spvm.UcList1VM.SelectedItem.Key;
                string _agentCName = _spvm.wText1;
                string _agentEName = _spvm.wText2;
                string _tel = _spvm.wText3;
                string _lang = _spvm.UcList2VM.SelectedItem == null ? "" : _spvm.UcList2VM.SelectedItem.Key;
                string _rollingOnly = _spvm.wCheckBox1;
                DateTime? _frDate = _spvm.UcDateTimePeriodVM.wFmDate;
                DateTime? _toDate = _spvm.UcDateTimePeriodVM.wToDate;
                decimal _commRate;
                decimal _drinkRate;
                if (Decimal.TryParse(_spvm.wText4, out _commRate))
                    _commRate = -1;
                if (Decimal.TryParse(_spvm.wText5, out _drinkRate))
                    _drinkRate = -1;
                wPeriodSelect = _spvm.UcDateVM.wYear + " / " + _spvm.UcDateVM.wMonth + "  " + _compName;
                GetPokerSettleItemSetRt _rt = new GetPokerSettleItemSetRt() {
                    pCompNo = __pxCompNo,
                    //bCageCodeIn = __pxCageCodeIn,
                    pCageCodeIn = __pxCageCodeIn,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pRollTypeCode = __rollTypeCode,
                    //pPlayTypeCode = playTypeCode,
                    //pChipCode = __chipCode,
                    pCurrCode = __currCode,
                    pType = "I",
                    pStatus = _status,
                    pAgentCodeIn = _agentCodeIn,
                    pAgentSrcMode = _agentSrcMode,
                    pAgentCName = _agentCName,
                    pAgentEName = _agentEName,
                    pTel = _tel,
                    pLang = _lang,
                    pOpenFrDate = _frDate,
                    pOpenToDate = _toDate,
                    pCommRate = _commRate,
                    //pDrinkRate = _drinkRate,
                    pRollingOnly = _rollingOnly,
                    pLineGrp = LoginInfo.wLineGrp
                };
                GetPokerSettleItemSetRp _u = await __repository.GetPokerSettleItemSetAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        _isAutoLoad = true;
                        __isPreLoad = false;

                        if (SysInfo.IsAllSelectRollModeComp(__pxCompNo)) {
                            __SettleItemSetTot = new DataList<GetPokerSettleItemSetResult>(_u.wLst.OrderBy(q => q.AgentCode).ThenBy(q => q.AgentCode09).ThenBy(q => q.AgentCode08).ThenBy(q => q.AgentCode07).ThenBy(q => q.AgentCode06)
                                                                     .ThenBy(q => q.AgentCode05).ThenBy(q => q.AgentCode04).ThenBy(q => q.AgentCode03).ThenBy(q => q.AgentCode02).ThenBy(q => q.AgentCode01));

                            //__origSettleItemSetTot = new DataList<GetPokerSettleItemSetResult>(_u.wLst.Where(q => (q.wPlayTypeCode ?? "") != "").OrderBy(q => q.AgentCode).ThenBy(q => q.AgentCode09).ThenBy(q => q.AgentCode08).ThenBy(q => q.AgentCode07).ThenBy(q => q.AgentCode06)
                            //                                         .ThenBy(q => q.AgentCode05).ThenBy(q => q.AgentCode04).ThenBy(q => q.AgentCode03).ThenBy(q => q.AgentCode02).ThenBy(q => q.AgentCode01));

                        } else {
                            __SettleItemSetTot = new DataList<GetPokerSettleItemSetResult>(_u.wLst.OrderBy(q => q.AgentCode).ThenBy(q => q.AgentCode09).ThenBy(q => q.AgentCode08).ThenBy(q => q.AgentCode07).ThenBy(q => q.AgentCode06)
                                                    .ThenBy(q => q.AgentCode05).ThenBy(q => q.AgentCode04).ThenBy(q => q.AgentCode03).ThenBy(q => q.AgentCode02).ThenBy(q => q.AgentCode01));

                            //__origSettleItemSetTot = new DataList<GetPokerSettleItemSetResult>(_u.wLst.OrderBy(q => q.AgentCode).ThenBy(q => q.AgentCode09).ThenBy(q => q.AgentCode08).ThenBy(q => q.AgentCode07).ThenBy(q => q.AgentCode06)
                            //                        .ThenBy(q => q.AgentCode05).ThenBy(q => q.AgentCode04).ThenBy(q => q.AgentCode03).ThenBy(q => q.AgentCode02).ThenBy(q => q.AgentCode01));
                        }

                        __origSettleItemSetTot = new DataList<GetPokerSettleItemSetResult>();
                        if (__SettleItemSetTot != null) {
                            foreach (var item in __SettleItemSetTot) {
                                GetPokerSettleItemSetResult _copyItem = new GetPokerSettleItemSetResult();
                                Utils.CopyClassProperties(item, ref _copyItem);
                                __origSettleItemSetTot.Add(_copyItem);
                            }
                        }

                        //LoadByPage();
                        _UcPagerVM.PageNum = 1;
                        UcPagerVM.RecordCount = __SettleItemSetTot.Select(x => x.Cnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (__origSettleItemSetTot != null) {
                            __origSettleItemSetTot = null;
                        }

                        if (__SettleItemSetTot != null) {
                            __SettleItemSetTot = null;
                        }

                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }



        //加載cbChipCode的數據源
        //private async void LoadMCurrency(bool loadData = true) {
        //    //GetChipRt _rt = new GetChipRt() { pCompNo = _spvm.UcCompanyVM.wCompNo == 0 ? LoginInfo.wCompNo : _spvm.UcCompanyVM.wCompNo };
        //    GetChipRt _rt = new GetChipRt() {
        //        pCompNo = _spvm.UcCompanyVM.wCompNo == 0 ? LoginInfo.wCompNo : _spvm.UcCompanyVM.wCompNo//,
        //        //pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn == "" ? LoginInfo.wCageCodeIn : _spvm.UcCompanyVM.wCageCodeIn
        //    };
        //    GetChipRp _u = await __repository.GetChip(_rt);
        //    if (_u.wRecordCount > 0 && _u.msg == "OK") {
        //        List<GetChipResult> _temp = new List<GetChipResult>();
        //        _temp.Add(new GetChipResult { wChipCode = "", wCurrCodeRelate = "", wCName = Lang.global_txtSelectAll });
        //        _temp.AddRange(_u.wLst.ToList());
        //        ChipCodeLst = new ObservableCollection<GetChipResult>(_temp.OrderBy(e => e.wChipCode));
        //    } else {
        //        if (ChipCodeLst != null) {
        //            ChipCodeLst.Clear();
        //        }
        //    }

        //    InputSetting();

        //    //if (loadData == true) {
        //    //    IsBusy = false;
        //    //    Run_Base_Command(CommandLst.SearchCommand);
        //    //}
        //}

        //加載cbCurrCode數據源
        private void LoadMCurrLst() {
            string _chipCodeAvailable = "HKD,CNY";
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
        }

        //加載lbRollTypeCode數據源
        private async void LoadRollType() {
            //GetRollTypeRt _rt = new GetRollTypeRt() { pCompNo = LoginInfo.wCompNo };
            //GetRollTypeRp _u = await __repository.GetRollType(_rt);
            //if (_u.wRecordCount > 0) {
            //    RollTypeCodeLst = new ObservableCollection<GetRollTypeResult>(_u.wLst);
            //    rollTypeCode = RollTypeCodeLst.FirstOrDefault();
            //} else {
            //    if (RollTypeCodeLst != null) {
            //        RollTypeCodeLst.Clear();
            //    }
            //    if (rollTypeCode != null) {
            //        rollTypeCode = null;
            //    }
            //}

            RollTypeCodeLst = new ObservableCollection<Option>(Share.Global.OptionLst.Poker.PokerRollTypeCodeLst.Options);
            rollTypeCode = RollTypeCodeLst.FirstOrDefault();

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

            //LoadMCurrency();
        }

        private void VersionSetting() {
            //wDisplayComp = "Y";
            //wDisplayAgent08 = "Y";

            __isOverseaLocation = LoginInfo.wIsOverseaLocation;
            InputSetting();

            // Setting Base on Rolling System Version
            //if (LoginInfo.wRollVer == AcsRollVer.MVC_SUN01.ToString()) {
            //    // SunCity   
            //    wDisplayComp = "Y";
            //    wDisplayAgent08 = "Y";
            //} else if (LoginInfo.wRollVer == AcsRollVer.MVC_CM01.ToString()) {
            //    // Common
            //    wDisplayComp = "N";
            //    wDisplayAgent08 = "N";

            //}
        }

        private void RollType_Changed(string value) {
            if (SettleItemSetDefLst != null) {
                SettleItemSetDefLst.Clear();
            }

            if (SettleItemSetLst != null) {
                SettleItemSetLst.Clear();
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

        private void InitLvSettleItemSet() {
            if (LoginInfo.wRollVer == AcsRollVer.MVC_SUN01.ToString()) {
                // SunCity
                txtAgentCode01 = Lang.wTopShare;
                txtAgentCode02 = Lang.global_txtShare;
                txtAgentCode03 = Lang.wUpperAgent1;
                txtAgentCode04 = Lang.wUpperAgent2;
                txtAgentCode05 = Lang.wUpperAgent3;
                txtAgentCode06 = Lang.wUpperAgent4;
                txtAgentCode07 = Lang.wUpperAgent5;
                txtAgentCode08 = Lang.wUpperAgent6;

                txtAgentCode = Lang.wAgent;

            } else if (LoginInfo.wRollVer == AcsRollVer.MVC_CM01.ToString()) {
                // Common
                txtAgentCode01 = Lang.wTopShare;
                txtAgentCode02 = Lang.global_txtShare;
                txtAgentCode03 = Lang.txtUpLvAgent;
                txtAgentCode04 = Lang.wAgent;
                txtAgentCode05 = "";
                txtAgentCode = "";

            }
        }

        private async void SaveData() {

            if (SettleItemSetLst != null) {
                foreach (var item in SettleItemSetLst) {
                    var _current = __SettleItemSetTot.Where(s => s.RowID == item.RowID).FirstOrDefault();
                    if (_current != null) {
                        Utils.CopyClassProperties(item, ref _current);
                    }
                }
            }


            List<GetPokerSettleItemSetResult> _tempResult = new List<GetPokerSettleItemSetResult>();
            if (SettleItemSetDefLst != null)
                _tempResult.AddRange(SettleItemSetDefLst.GetChange().ToList());
            if (SettleItemSetLst != null) {
                _tempResult.AddRange(GetPokerSettleItemSetLstChange(__SettleItemSetTot, __origSettleItemSetTot).ToList());
            }

            if (_tempResult.Count > 0) {
                try {
                    IsBusy = true;
                    SetPokerSettleItemSetRt _rt = new SetPokerSettleItemSetRt() { pData = _tempResult.ToArray(), pCompNo = _spvm.UcCompanyVM.wCompNo, bMainCompNo = LoginInfo.wCompMainNo, pLineGrp = LoginInfo.wLineGrp, pUpdBy = base.UpdateUserRid ?? 0, bActionType = 'U' };
                    SetPokerSettleItemSetRp _rtn = await __repository.SetPokerSettleItemSetAsync(_rt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        RefreshData(_rtn.wLst.ToList());
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                } finally {
                    IsBusy = false;
                }
            }

        }


        private DataList<GetPokerSettleItemSetResult> GetPokerSettleItemSetLstChange(DataList<GetPokerSettleItemSetResult> pList, DataList<GetPokerSettleItemSetResult> pOrigList) {
            DataList<GetPokerSettleItemSetResult> _returnList = new DataList<GetPokerSettleItemSetResult>();
            foreach (GetPokerSettleItemSetResult item in pList) {
                GetPokerSettleItemSetResult _orig = pOrigList.Where(s => s.RowID == item.RowID).FirstOrDefault();
                if (_orig != null) {
                    PropertyInfo[] _properties = item.GetType().GetProperties();
                    foreach (PropertyInfo _propCompare in _properties) {
                        if (_propCompare.Name != "RecordState" && _propCompare.Name != "RowID" && _propCompare.Name != "extensionData") {
                            object a = item.GetType().GetProperty(_propCompare.Name).GetValue(item, null);
                            object b = _orig.GetType().GetProperty(_propCompare.Name).GetValue(_orig, null);

                            if (!object.Equals(a, b)) {
                                if (!_returnList.Contains(item))
                                    _returnList.Add(item);
                                continue;
                            }
                        }
                    }
                }
            }
            return _returnList;
        }


        private bool CheckSettleItemSetLstChange(GetPokerSettleItemSetResult item) {
            DataList<GetPokerSettleItemSetResult> _returnList = new DataList<GetPokerSettleItemSetResult>();
            GetPokerSettleItemSetResult _orig = __origSettleItemSetTot.Where(s => s.RowID == item.RowID).FirstOrDefault();
            if (_orig != null) {
                PropertyInfo[] _properties = item.GetType().GetProperties();
                foreach (PropertyInfo _propCompare in _properties) {
                    if (_propCompare.Name != "RecordState" && _propCompare.Name != "RowID" && _propCompare.Name != "extensionData") {
                        object a = item.GetType().GetProperty(_propCompare.Name).GetValue(item, null);
                        object b = _orig.GetType().GetProperty(_propCompare.Name).GetValue(_orig, null);

                        if (!object.Equals(a, b)) {
                            if (!_returnList.Contains(item))
                                _returnList.Add(item);
                            continue;
                        }
                    }
                }
            }

            return _returnList.Count() > 0 ? true : false;
        }

        //對應原來代碼的GetPeriodCodeIn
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

        private void InputSetting() {
            //string _locationGrp = _spvm.UcCompanyVM.CompanyResult.FirstOrDefault().wLocationGrp;
            //bool _isShowAtMacauLocation = __isOverseaLocation == "Y" && (_locationGrp == "aust01" || _locationGrp == "kor01") ? true : false;
            //wDisplaySettleCurrCode = _isShowAtMacauLocation ? "Y" : "N";
            //
            //if (RollTypeCodeLst != null) {
            //    wDisplayDrinkToCashRate = rollTypeCode.wRollTypeCode == "C" ? "Y" : "N";
            //}

            //if (SysInfo.IsManilaComp(_spvm.UcCompanyVM.wCompNo)) {
            chipCode = "";
            currCode = "";
            playTypeCode = "";
            //}
        }

        private void HideColumnSetting() {
            string _locationGrp = _spvm.UcCompanyVM.CompanyResult.FirstOrDefault().wLocationGrp;

            /*
                HideColumnsDef:
                0  <-- 籌碼代號
                1  <-- 貨幣
                2  <-- 投注方法
                4  <-- txtAgentCode08D
                12 <-- txtComp
                14 <-- (股東,代理) 回現金%
                16 <-- 澳門結算

                HideColumns:
                1  <-- 籌碼代號
                2  <-- 貨幣
                3  <-- 投注方法
                5  <-- txtAgentCode08D
                13 <-- 公司
                18 <-- 澳門結算
            */

            //if (SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo)) {
            //    // 馬尼拉 case
            //    HideColumnsDef = "4,12,14,16";
            //    HideColumns = "5,13,18";
            //} else {
            //    if (_locationGrp == "mac01") {
            //        // 澳門 case
            //        HideColumnsDef = "0,2,4,12,14,16";
            //        HideColumns = "1,3,5,13,18";
            //    } else {
            //        // 非 馬尼拉 & 澳門 case
            //        HideColumnsDef = "0,1,2,4,12,13";
            //        HideColumns = "1,2,3,5,13";
            //    }
            //}

            //// Setting Base on Rolling System Version -- not Common case 出返
            //if (LoginInfo.wRollVer != AcsRollVer.MVC_CM01.ToString()) {
            //    HideColumnsDef = HideColumnsDef.Replace(",4", "");
            //    HideColumnsDef = HideColumnsDef.Replace(",12", "");

            //    HideColumns = HideColumns.Replace(",5", "");
            //    HideColumns = HideColumns.Replace(",13", "");
            //}

            //// Roll Type 現金 case 出返
            //if (rollTypeCode.Key == "C") {
            //    HideColumnsDef = HideColumnsDef.Replace(",13", "");
            //}

        }

        #region 導出Excel
        //public void OnExportData() {
        //    __pxCompNo = 0;
        //    __pxCageCodeIn = "";
        //    if (_spvm.UcCompanyVM.SelectedCompany != null) {
        //        __pxCompNo = (int)_spvm.UcCompanyVM.wCompNo;
        //        __pxCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
        //    }
        //    //__playTypeCode = SysInfo.IsManilaComp(__pxCompNo) ? playTypeCode.Key : null;
        //    __chipCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) && !string.IsNullOrEmpty(chipCode) ? chipCode : null;
        //    __currCode = SysInfo.IsAllSelectRollModeComp(__pxCompNo) ? currCode : null;
        //    string _status = _spvm.UcList3VM.SelectedItem.Key;
        //    string _agentCodeIn = (_spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.wAgentCodeIn : "";
        //    string _agentSrcMode = _spvm.UcList1VM.SelectedItem.Key;
        //    string _agentCName = _spvm.wText1;
        //    string _agentEName = _spvm.wText2;
        //    string _tel = _spvm.wText3;
        //    string _lang = _spvm.UcList2VM.SelectedItem.Key ?? "";
        //    string _rollingOnly = _spvm.wCheckBox1;
        //    DateTime? _frDate = _spvm.UcDateTimePeriodVM.wFmDate;
        //    DateTime? _toDate = _spvm.UcDateTimePeriodVM.wToDate;
        //    decimal _commRate = (decimal)((String.IsNullOrWhiteSpace(_spvm.wText4)) ? -1 : Convert.ToDecimal(_spvm.wText4));
        //    decimal _drinkRate = (decimal)((String.IsNullOrWhiteSpace(_spvm.wText5)) ? -1 : Convert.ToDecimal(_spvm.wText5));

        //    string strExtend = string.Format("pCompNo={0}&pYearMth={1}&pRollTypeCode={2}&pPlayTypeCode={3}&pChipCode={4}&pCurrCode={5}&pType={6}&pStatus={7}&pAgentCodeIn={8}&pAgentSrcMode={9}&pAgentCName={10}&" +
        //                                     "pAgentEName={11}&pTel={12}&pLang={13}&pOpenFrDate={14}&pOpenToDate={15}&pCommRate={16}&pDrinkRate={17}&pRollingOnly={18}&pReport={19}&pLineGrp={20}&" +
        //                                     "pCompMainNo={21}&pCageCodeIn={22}",
        //                                    __pxCompNo, _spvm.UcDateVM.wYearMth, rollTypeCode.wRollTypeCode, playTypeCode, __chipCode, __currCode, "I", _status, _agentCodeIn, _agentSrcMode, _agentCName, _agentEName, _tel, _lang,
        //                                    _frDate, _toDate, _commRate, _drinkRate, _rollingOnly, "rSettleItemSet", LoginInfo.wLineGrp, LoginInfo.wCompMainNo, __pxCageCodeIn);
        //    Call_ExcelExport(strExtend, base.FunctionCd);
        //}

        //private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
        //    try {
        //        GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
        //        if (_rp == null) return;
        //        if (_rp.msg == ConstantString.STR_OK) {
        //            GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
        //            if (_grp.msg == "OK") {
        //                if (_grp.pData == null || _grp.pData.Length == 0)
        //                    throw new CustomException(Lang.global_msgNoRecord);
        //                Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
        //            } else {
        //                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
        //            }
        //        } else {
        //            //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
        //        }
        //    } catch (CustomException _ce) {
        //        ShowMessage(_ce.dialogType, _ce.Message);
        //    } catch (Exception ex) {
        //        throw ex;
        //    }
        //}

        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension                
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        Process _process = new Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    } catch (Exception) {
        ////        throw;
        ////    }
        ////}
        #endregion

        //private void ChkRecord(bool flag) {
        //    if (SettleItemSet != null) {
        //        SettleItemSet.Confirm = flag ? 1 : 0;
        //        SettleItemSet.Status = flag ? "CC" : "OC";
        //    }
        //}

        private void ChkRecord(GetPokerSettleItemSetResult pItem) {
            pItem.Status = pItem.Confirm == 1 ? "CC" : "O";
        }

        private void ChkAllRecord(bool flag) {
            if (SettleItemSetLst != null && SettleItemSetLst.Count > 0) {
                foreach (GetPokerSettleItemSetResult obj in SettleItemSetLst) {
                    // Check, Can Pay, Can Bill
                    string str = "|O|CC|";
                    string subStr = "|" + obj.Status + "|";
                    if (str.Contains(subStr)) {
                        obj.Confirm = flag ? 1 : 0;
                        obj.Status = flag ? "CC" : "O";
                    }
                }
            }
        }

        private void CommRate_LostFocus(object pData) {
            SettleItemSetDef = pData as GetPokerSettleItemSetResult;
            if (SettleItemSetDef != null) {
                __rateTot = (decimal)(SettleItemSetDef.CompCommRate + SettleItemSetDef.CommRate01 + SettleItemSetDef.CommRate02 + SettleItemSetDef.CommRate03 + SettleItemSetDef.CommRate04 + SettleItemSetDef.CommRate05 +
                                       (SettleItemSetDef.CommRate06 ?? 0) + (SettleItemSetDef.CommRate07 ?? 0) + (SettleItemSetDef.CommRate08 ?? 0) + (SettleItemSetDef.CommRate09 ?? 0) + (SettleItemSetDef.CommRate ?? 0));
                SettleItemSetDef.CommRateTot = (decimal)(__rateTot);
            }
        }
        private void DrinkRate_LostFocus(object pData) {
            SettleItemSet = pData as GetPokerSettleItemSetResult;
            //if (SettleItemSetDef != null) {
            //    __rateTot = (decimal)(SettleItemSetDef.CompDrinkRate + SettleItemSetDef.DrinkRate01 + SettleItemSetDef.DrinkRate02 + SettleItemSetDef.DrinkRate03 + SettleItemSetDef.DrinkRate04 + SettleItemSetDef.DrinkRate05 +
            //                        (SettleItemSetDef.DrinkRate06 ?? 0) + (SettleItemSetDef.DrinkRate07 ?? 0) + (SettleItemSetDef.DrinkRate08 ?? 0) + (SettleItemSetDef.DrinkRate09 ?? 0) + (SettleItemSetDef.DrinkRate ?? 0) +
            //                        (SettleItemSetDef.RewardsDrinkRate01 ?? 0));

            //    SettleItemSetDef.DrinkRateTot = (decimal)(__rateTot);
            //}
        }
        private void SetChangeStatus_Def(object pData) {
            SettleItemSetDef = pData as GetPokerSettleItemSetResult;
            if (SettleItemSetDef != null) {
                SettleItemSetDef.PeriodCodeIn = GetPeriodCodeIn();
                SettleItemSetDef.Status = "C";

            }

        }
        private void IndivdualCommRate_LostFocus(object param) {
            __tbAgentCode = (param as object[])[0] as TextBox;
            SettleItemSet = (param as object[])[1] as GetPokerSettleItemSetResult;

            decimal __nu = 0;
            if (SettleItemSet != null) {
                __nuName = __tbAgentCode.Name;
                if (__nuName == "nuCompCommRate") {
                    __gridAgentField = "AgentCode00";
                    __nu = SettleItemSet.CommRate ?? 0;
                } else if (__nuName == "nuCommRate01") {
                    __gridAgentField = "AgentCode01";
                    __nu = SettleItemSet.CommRate01 ?? 0;
                } else if (__nuName == "nuCommRate02") {
                    __gridAgentField = "AgentCode02";
                    __nu = SettleItemSet.CommRate02 ?? 0;
                } else if (__nuName == "nuCommRate03") {
                    __gridAgentField = "AgentCode03";
                    __nu = SettleItemSet.CommRate03 ?? 0;
                } else if (__nuName == "nuCommRate04") {
                    __gridAgentField = "AgentCode04";
                    __nu = SettleItemSet.CommRate04 ?? 0;
                } else if (__nuName == "nuCommRate05") {
                    __gridAgentField = "AgentCode05";
                    __nu = SettleItemSet.CommRate05 ?? 0;
                } else if (__nuName == "nuCommRate06") {
                    __gridAgentField = "AgentCode06";
                    __nu = SettleItemSet.CommRate06 ?? 0;
                } else if (__nuName == "nuCommRate07") {
                    __gridAgentField = "AgentCode07";
                    __nu = SettleItemSet.CommRate07 ?? 0;
                } else if (__nuName == "nuCommRate08") {
                    __gridAgentField = "AgentCode08";
                    __nu = SettleItemSet.CommRate08 ?? 0;
                } else if (__nuName == "nuCommRate09") {
                    __gridAgentField = "AgentCode09";
                    __nu = SettleItemSet.CommRate09 ?? 0;
                } else if (__nuName == "nuCommRate") {
                    __gridAgentField = "AgentCode";
                    __nu = SettleItemSet.CommRate ?? 0;
                } else if (__nuName == "nuIntroCommRate01") {
                    __gridAgentField = "IntroAgentCode01";
                    __nu = SettleItemSet.IntroCommRate01 ?? 0;
                } else if (__nuName == "nuIntroCommRate02") {
                    __gridAgentField = "IntroAgentCode02";
                    __nu = SettleItemSet.IntroCommRate02 ?? 0;
                } else if (__nuName == "nuIntroCommRate03") {
                    __gridAgentField = "IntroAgentCode03";
                    __nu = SettleItemSet.IntroCommRate03 ?? 0;
                } else if (__nuName == "nuIntroCommRate04") {
                    __gridAgentField = "IntroAgentCode04";
                    __nu = SettleItemSet.IntroCommRate04 ?? 0;
                } else if (__nuName == "nuIntroCommRate05") {
                    __gridAgentField = "IntroAgentCode05";
                    __nu = SettleItemSet.IntroCommRate05 ?? 0;
                }
                __rateTot = (decimal)(SettleItemSet.CompCommRate + SettleItemSet.CommRate01 + SettleItemSet.CommRate02 + SettleItemSet.CommRate03 + SettleItemSet.CommRate04 + SettleItemSet.CommRate05 +
                                (SettleItemSet.CommRate06 ?? 0) + (SettleItemSet.CommRate07 ?? 0) + (SettleItemSet.CommRate08 ?? 0) + (SettleItemSet.CommRate09 ?? 0) + (SettleItemSet.CommRate ?? 0)
                                + (SettleItemSet.IntroCommRate01 ?? 0) + (SettleItemSet.IntroCommRate02 ?? 0) + (SettleItemSet.IntroCommRate03 ?? 0) + (SettleItemSet.IntroCommRate04 ?? 0) + (SettleItemSet.IntroCommRate05 ?? 0));
                if (__nu != 0) {

                    if (string.IsNullOrEmpty(SettleItemSet.GetType().GetProperty(__gridAgentField).GetValue(SettleItemSet, null).ToString())) {
                        ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.wAgentCode);
                        __tbAgentCode.Text = "0";
                        //__tbAgentCode.Focus();
                        return;
                    }
                }

                SettleItemSet.CommRateTot = (decimal)(__rateTot);
                __defCommTot = 0;

                // Get Def Setting
                SettleItemSetDef = GetPokerSettleItemSetDef(SettleItemSet.CurrCode);
                // Check not greater than default setting
                if (SettleItemSetDef != null) {
                    __defCommTot = SettleItemSetDef.CommRateTot ?? 0;
                }
                if (SettleItemSet.CommRateTot > __defCommTot || SettleItemSet.CommRateTot < 0) {
                    ShowMessage(DialogType.Information, Lang.txtMsgInfoCommRateGreatThanDefaultOrNegative);
                    //__nu.Value = 0;
                    //__nu.Focus();
                }
            }
        }
        private void IndivdualDrinkRate_LostFocus(object param) {
            decimal __nu = 0;
            __tbAgentCode = (param as object[])[0] as TextBox;
            SettleItemSet = (param as object[])[1] as GetPokerSettleItemSetResult;

            __gridAgentField = "";
            //if (SettleItemSet != null) {
            //    if (__tbAgentCode.Name == "nuCompDrinkRate") {
            //        __gridAgentField = "wAgentCode00";
            //        __nu = SettleItemSet.CompDrinkRate ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate01") {
            //        __gridAgentField = "wAgentCode01";
            //        __nu = SettleItemSet.DrinkRate01 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate02") {
            //        __gridAgentField = "wAgentCode02";
            //        __nu = SettleItemSet.DrinkRate02 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate03") {
            //        __gridAgentField = "wAgentCode03";
            //        __nu = SettleItemSet.DrinkRate03 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate04") {
            //        __gridAgentField = "wAgentCode04";
            //        __nu = SettleItemSet.DrinkRate04 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate05") {
            //        __gridAgentField = "wAgentCode05";
            //        __nu = SettleItemSet.DrinkRate05 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate06") {
            //        __gridAgentField = "wAgentCode06";
            //        __nu = SettleItemSet.DrinkRate06 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate07") {
            //        __gridAgentField = "wAgentCode07";
            //        __nu = SettleItemSet.DrinkRate07 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate08") {
            //        __gridAgentField = "wAgentCode08";
            //        __nu = SettleItemSet.DrinkRate08 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate09") {
            //        __gridAgentField = "wAgentCode09";
            //        __nu = SettleItemSet.DrinkRate09 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuDrinkRate") {
            //        __gridAgentField = "wAgentCode";
            //        __nu = SettleItemSet.DrinkRate ?? 0;
            //    } else if (__tbAgentCode.Name == "nuIntroDrinkRate01") {
            //        __gridAgentField = "wIntroAgentCode01";
            //        __nu = SettleItemSet.IntroDrinkRate01 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuIntroDrinkRate02") {
            //        __gridAgentField = "wIntroAgentCode02";
            //        __nu = SettleItemSet.IntroDrinkRate02 ?? 0;
            //    } else if (__tbAgentCode.Name == "nuRewardsDrinkRate01") {
            //        __gridAgentField = "wRewardsAgentCode01";
            //        __nu = SettleItemSet.RewardsDrinkRate01 ?? 0;
            //    }

            //    __rateTot = (decimal)(SettleItemSet.CompDrinkRate + SettleItemSet.DrinkRate01 + SettleItemSet.DrinkRate02 + SettleItemSet.DrinkRate03 + SettleItemSet.DrinkRate04 + SettleItemSet.DrinkRate05 +
            //                      (SettleItemSet.DrinkRate06 ?? 0) + (SettleItemSet.DrinkRate07 ?? 0) + (SettleItemSet.DrinkRate08 ?? 0) + (SettleItemSet.DrinkRate09 ?? 0) + (SettleItemSet.DrinkRate ?? 0)
            //                      + (SettleItemSet.IntroDrinkRate01 ?? 0) + (SettleItemSet.IntroDrinkRate02 ?? 0) + (SettleItemSet.RewardsDrinkRate01 ?? 0));
            //    if (__nu != 0) {
            //        if (string.IsNullOrEmpty(SettleItemSet.GetType().GetProperty(__gridAgentField).GetValue(SettleItemSet, null).ToString())) {
            //            ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.wAgentCode);
            //            __tbAgentCode.Text = "0";
            //            //__tbAgentCode.Focus();
            //            return;
            //        }
            //    }

            //    SettleItemSet.DrinkRateTot = (decimal)(__rateTot);
            //    __defDrinkTot = 0;

            //    // Get Def Setting
            //    SettleItemSetDef = GetPokerSettleItemSetDef(SettleItemSet.CurrCode, SettleItemSet.ChipCode, SettleItemSet.PlayTypeCode ?? "");
            //    if (SettleItemSetDef != null)
            //        __defDrinkTot = SettleItemSetDef.DrinkRateTot ?? 0;
            //    // Check not greater than default setting
            //    if (SettleItemSet.DrinkRateTot > __defDrinkTot || SettleItemSet.DrinkRateTot < 0) {
            //        ShowMessage(DialogType.Information, Lang.txtMsgInfoCommRateGreatThanDefaultOrNegative);
            //        //__nu.Value = 0;
            //        //__nu.Focus();
            //    }
            //}
        }

        private GetPokerSettleItemSetResult GetPokerSettleItemSetDef(string currCode) {
            GetPokerSettleItemSetResult _rtn = new GetPokerSettleItemSetResult();

            if (SettleItemSetDefLst != null) {
                _rtn = SettleItemSetDefLst.Where(s => s.CurrCode == currCode).FirstOrDefault();
            }

            return _rtn;
        }

        private void SetChangeStatus_Ind(object pData) {
            SettleItemSet = pData as GetPokerSettleItemSetResult;
            if (SettleItemSet != null) {
                if (!CheckSettleItemSetLstChange(SettleItemSet))
                    return;

                SettleItemSet.PeriodCodeIn = GetPeriodCodeIn();
                SettleItemSet.Status = (SettleItemSet.Confirm == 1) ? "CC" : "O";
            }

        }

        private void SetChangeSettleCode(object param) {
            var __tbSettleCode = (param as object[])[0] as ComboBox;
            SettleItemSet = (param as object[])[1] as GetPokerSettleItemSetResult;


            SettleItemSet.SettleCurrCode = __tbSettleCode.SelectedValue.ToString();
            SettleItemSet.PeriodCodeIn = GetPeriodCodeIn();
            SettleItemSet.Status = (SettleItemSet.Confirm == 1) ? "CC" : "O";
        }

        private void SetChangeSettleCodeDef(object param) {
            var __tbSettleCode = (param as object[])[0] as ComboBox;
            SettleItemSetDef = (param as object[])[1] as GetPokerSettleItemSetResult;


            SettleItemSetDef.SettleCurrCode = __tbSettleCode.SelectedValue.ToString() == "" ? null : __tbSettleCode.SelectedValue.ToString();
        }

        private void AgentCode_LostFocus(object param) {
            __tbAgentCode = (param as object[])[0] as TextBox;
            SettleItemSet = (param as object[])[1] as GetPokerSettleItemSetResult;

            if (SettleItemSet != null) {
                string _agentCode = __tbAgentCode.Text;
                if (_agentCode != "") {
                    LoadAgentLst(_agentCode);
                } else {
                    __tbAgentCode.Text = "";
                    updateAgentCodeData("", "");
                }
            }
        }

        private void OnTextFocusCommand(object param) {
            var textBox = param as TextBox;
            if (textBox != null && __focusTextBox != textBox.Name) {
                __focusTextBox = textBox.Name;
                textBox.SelectAll();
            }
        }

        private async void LoadAgentLst(string wAgentCode) {
            GetAgentByCodeRt _rt = new GetAgentByCodeRt() { pAgentCode = wAgentCode, pLineGrp = LoginInfo.wLineGrp };
            GetAgentByCodeRp _u = await __repository.GetAgentByCodeAsync(_rt);
            if (_u.wRecordCount > 0) {
                __AgentLst = _u.wLst.ToList();
                OnCheckAgentCodeCompleted();
            }
        }

        private void OnCheckAgentCodeCompleted() {
            string _agentCodeIn = "";
            GetAgentByCodeResult _selectedAgent = __AgentLst.FirstOrDefault();
            if (_selectedAgent == null) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoAgentNotFound);
                //__tbAgentCode.Focus();
            } else {
                // Check Duplicate
                string[] _checkStr = { "AgentCodeIn", "AgentCodeIn01", "AgentCodeIn02", "AgentCodeIn03", "AgentCodeIn04", "AgentCodeIn05",
                                           "AgentCodeIn06", "AgentCodeIn07", "AgentCodeIn08", "AgentCodeIn09", "AgentCodeIn10",
                                            "IntroAgentCode01", "IntroAgentCode02", "IntroAgentCode03", "IntroAgentCode04", "IntroAgentCode05"};
                __tbAgentFieldCheck = __tbAgentCode.Name.Replace("tbAgentCode", "wAgentCodeIn");

                if (__tbAgentFieldCheck != "tbRewardAgentCode01") {
                    foreach (string sField in _checkStr) {
                        if (sField != __tbAgentFieldCheck) {
                            _agentCodeIn = SettleItemSet.GetType().GetProperty(sField).GetValue(SettleItemSet, null).ToString() ?? "";
                            if (_agentCodeIn == _selectedAgent.wAgentCodeIn) {
                                ShowMessage(DialogType.Information, Lang.txtMsgInfoAgentExisted);
                                //__tbAgentCode.Focus();
                                return;
                            }
                        }
                    }
                }

                string _agentCode = !string.IsNullOrEmpty(_selectedAgent.wAgentCode_Old) ? _selectedAgent.wAgentCode_Old : _selectedAgent.wAgentCode;
                updateAgentCodeData(_selectedAgent.wAgentCodeIn, _agentCode);
                // Update common setting on UI
                //foreach (GetPokerSettleItemSetResult _tempItemSet in SettleItemSetLst) {
                //    if (_tempItemSet.AgentCodeIn == SettleItemSet.AgentCodeIn) {
                //        switch (__tbAgentCode.Name) {
                //            case "tbAgentCode04":
                //                _tempItemSet.AgentCodeIn04 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.AgentCode04 = _agentCode;
                //                break;
                //            case "tbAgentCode05":
                //                _tempItemSet.AgentCodeIn05 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.AgentCode05 = _agentCode;
                //                break;
                //            case "tbAgentCode06":
                //                _tempItemSet.AgentCodeIn06 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.AgentCode06 = _agentCode;
                //                break;
                //            case "tbAgentCode07":
                //                _tempItemSet.AgentCodeIn07 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.AgentCode07 = _agentCode;
                //                break;
                //            case "tbAgentCode08":
                //                _tempItemSet.AgentCodeIn08 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.AgentCode08 = _agentCode;
                //                break;
                //            case "tbAgentCode09":
                //                _tempItemSet.AgentCodeIn09 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.AgentCode09 = _agentCode;
                //                break;
                //            case "tbIntroAgentCode01":
                //                _tempItemSet.IntroducerCodeIn01 = _selectedAgent.wAgentCodeIn;
                //                _tempItemSet.IntroAgentCode01 = _agentCode;
                //                break;
                //        }
                //    }
                //}
            }
        }

        private void updateAgentCodeData(string pAgentCodeIn, string pAgentCode) {
            // Update common setting on UI
            foreach (GetPokerSettleItemSetResult _tempItemSet in _SettleItemSetLst) {
                if (_tempItemSet.AgentCodeIn == SettleItemSet.AgentCodeIn) {
                    switch (__tbAgentCode.Name) {
                        case "tbAgentCode04":
                            _tempItemSet.AgentCodeIn04 = pAgentCodeIn;
                            _tempItemSet.AgentCode04 = pAgentCode;
                            break;
                        case "tbAgentCode05":
                            _tempItemSet.AgentCodeIn05 = pAgentCodeIn;
                            _tempItemSet.AgentCode05 = pAgentCode;
                            break;
                        case "tbAgentCode06":
                            _tempItemSet.AgentCodeIn06 = pAgentCodeIn;
                            _tempItemSet.AgentCode06 = pAgentCode;
                            break;
                        case "tbAgentCode07":
                            _tempItemSet.AgentCodeIn07 = pAgentCodeIn;
                            _tempItemSet.AgentCode07 = pAgentCode;
                            break;
                        case "tbAgentCode08":
                            _tempItemSet.AgentCodeIn08 = pAgentCodeIn;
                            _tempItemSet.AgentCode08 = pAgentCode;
                            break;
                        case "tbAgentCode09":
                            _tempItemSet.AgentCodeIn09 = pAgentCodeIn;
                            _tempItemSet.AgentCode09 = pAgentCode;
                            break;
                        case "tbIntroAgentCode01":
                            _tempItemSet.IntroducerCodeIn01 = pAgentCodeIn;
                            _tempItemSet.IntroAgentCode01 = pAgentCode;
                            break;
                        case "tbIntroAgentCode02":
                            _tempItemSet.IntroducerCodeIn02 = pAgentCodeIn;
                            _tempItemSet.IntroAgentCode02 = pAgentCode;
                            break;
                        case "tbIntroAgentCode03":
                            _tempItemSet.IntroducerCodeIn03 = pAgentCodeIn;
                            _tempItemSet.IntroAgentCode03 = pAgentCode;
                            break;
                        case "tbIntroAgentCode04":
                            _tempItemSet.IntroducerCodeIn04 = pAgentCodeIn;
                            _tempItemSet.IntroAgentCode04 = pAgentCode;
                            break;
                        case "tbIntroAgentCode05":
                            _tempItemSet.IntroducerCodeIn05 = pAgentCodeIn;
                            _tempItemSet.IntroAgentCode05 = pAgentCode;
                            break;
                    }
                }
            }
        }

        private void LoadByPage() {
            if (__SettleItemSetTot == null)
                return;

            // IEnumerable<GetPokerSettleItemSetResult> _temp = __SettleItemSetTot.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize);
            //  SettleItemSetLst = new DataList<GetPokerSettleItemSetResult>(_temp);

            //先將原來的copy到__SettleItemSetTot，用于以后對數據是否修改
            if (SettleItemSetLst != null) {
                foreach (var item in SettleItemSetLst) {
                    var _current = __SettleItemSetTot.Where(s => s.RowID == item.RowID).FirstOrDefault();
                    if (_current != null) {
                        Utils.CopyClassProperties(item, ref _current);
                    }
                }
            }
            //Load新頁
            int _totalPage = ((__SettleItemSetTot.Count() + UcPagerVM.PageSize - 1) / UcPagerVM.PageSize);
            List<GetPokerSettleItemSetResult> _temp = __SettleItemSetTot.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize).ToList();
            List<GetPokerSettleItemSetResult> _LastTemp = __SettleItemSetTot.Skip(UcPagerVM.PageSize * (_totalPage - 1)).Take(UcPagerVM.PageSize).ToList();
            if (SettleItemSetLst == null) {
                SettleItemSetLst = new DataList<GetPokerSettleItemSetResult>(_temp);
                LastSettleItemSetLst = new DataList<GetPokerSettleItemSetResult>(_LastTemp);
                SetVisSettleItemSetLst();
                // SettleItemSetLst.ItemPropertyChanged += SettleItemSetLst_ItemPropertyChanged;
            } else {
                // SettleItemSetLst.ItemPropertyChanged -= SettleItemSetLst_ItemPropertyChanged;
                //替換法后續的頁
                int _restRecordCnt = _temp.Count();
                int _pageSize = UcPagerVM.PageSize;
                int _currentCnt = SettleItemSetLst.Count();

                if (SettleItemSetLst.Count == 0) {
                    LastSettleItemSetLst = new DataList<GetPokerSettleItemSetResult>(_LastTemp);
                }
                //最後一頁
                if (UcPagerVM.PageNum == (_totalPage)) {
                    VisSettleItemSetLst = Visibility.Collapsed;
                    VisLastSettleItemSetLst = Visibility.Visible;

                } else {

                    for (int i = 0; i < _restRecordCnt; i++) {
                        if (i < _currentCnt) {
                            SettleItemSetLst[i] = _temp[i];
                        } else {
                            SettleItemSetLst.Add(_temp[i]);
                        }

                    }

                    SetVisSettleItemSetLst();

                }
                //SettleItemSetLst.ItemPropertyChanged += SettleItemSetLst_ItemPropertyChanged;
            }
        }

        private void SetVisSettleItemSetLst() {
            if (VisSettleItemSetLst == Visibility.Collapsed || VisLastSettleItemSetLst == Visibility.Visible) {
                VisSettleItemSetLst = Visibility.Visible;
                VisLastSettleItemSetLst = Visibility.Collapsed;
            }

        }

        //private void SettleItemSetLst_ItemPropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    GetPokerSettleItemSetResult _copyCurrent = sender as GetPokerSettleItemSetResult;
        //    if (_copyCurrent != null) {
        //        GetPokerSettleItemSetResult _current = __SettleItemSetTot.Where(s => s.RowID == _copyCurrent.RowID).FirstOrDefault();
        //        if (_current != null) {
        //            Utils.CopyClassProperties(_copyCurrent, ref _current);
        //        }

        //    }
        //}

        private void RefreshData(List<SetPokerSettleItemSetResult> _lst) {
            if (_lst != null) {
                foreach (var item in _lst) {
                    var _current = __SettleItemSetTot.Where(s => s.RowID == item.OrgRowID).FirstOrDefault();
                    if (_current != null) {
                        Utils.CopyClassProperties(item, ref _current);
                    }
                }

                __origSettleItemSetTot = new DataList<GetPokerSettleItemSetResult>();
                if (__SettleItemSetTot != null) {
                    foreach (var item in __SettleItemSetTot) {
                        GetPokerSettleItemSetResult _copyItem = new GetPokerSettleItemSetResult();
                        Utils.CopyClassProperties(item, ref _copyItem);
                        __origSettleItemSetTot.Add(_copyItem);
                    }
                }

                LoadByPage();
            }
        }
        #endregion
    }
}
