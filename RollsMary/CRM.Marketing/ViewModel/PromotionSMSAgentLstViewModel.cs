using CRM.Marketing.MarketingService;
using CRM.Marketing.Model;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using GemBox.Spreadsheet;
using Microsoft.Win32;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Diagnostics;
using System.Drawing;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {

    public class PromotionSMSAgentLstViewModel : ViewModelBase {
        /// <summary>
        /// Cleanup Action
        /// </summary>
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PromotionSMSAgentLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Property
        private BaseRepository __baseRepository = new BaseRepository();
        private IMarketingRepository __repository;
        private string __accountType = "";
        private string __agentCodeIn = "";
        private string __manualAgentCodeIn = "";
        private string __agentType = "";
        private DataList<GetPromotionSMSAgentLstResult> __promotionSMSAgentData;
        private DataList<PromotionSMSAgentLstResultHolder> __promotionSMSAgentDataHolder;
        private decimal __rollingAmountOver = 0;
        private Int32 __rollingMthCnt = 0;
        private DateTime __wDate;
        private string __wMessage;
        private bool __isAllSelected;
        private DataList<Option> __tabButtonLst;
        private bool isAgentCodeImportFromExcel;
        #endregion Private Property

        #region Public Property
        public PromotionSMSAgentLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public string AccountType {
            get { return __accountType; }
            set { Set(() => AccountType, ref __accountType, value); }
        }

        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { Set(() => AgentCodeIn, ref __agentCodeIn, value); }
        }

        public string AgentType {
            get { return __agentType; }
            set { Set(() => AgentType, ref __agentType, value); }
        }

        public bool IsAllSelected {
            get { return __isAllSelected; }
            set { Set(() => IsAllSelected, ref __isAllSelected, value); }
        }

        public DataList<GetPromotionSMSAgentLstResult> PromotionSMSAgentData {
            get { return __promotionSMSAgentData; }
            set { Set(() => PromotionSMSAgentData, ref __promotionSMSAgentData, value); }
        }

        public DataList<PromotionSMSAgentLstResultHolder> PromotionSMSAgentDataHolder {
            get { return __promotionSMSAgentDataHolder; }
            set { Set(() => PromotionSMSAgentDataHolder, ref __promotionSMSAgentDataHolder, value); }
        }

        public decimal RollingAmountOver {
            get { return __rollingAmountOver; }
            set { Set(() => RollingAmountOver, ref __rollingAmountOver, value); }
        }

        public Int32 RollingMthCnt {
            get { return __rollingMthCnt; }
            set { Set(() => RollingMthCnt, ref __rollingMthCnt, value); }
        }

        public DateTime WDate {
            get { return __wDate; }
            set { Set(() => WDate, ref __wDate, value); }
        }

        public string WMessage {
            get { return __wMessage; }
            set { Set(() => WMessage, ref __wMessage, value); }
        }

        public DataList<Option> TabButtonLst {
            get { return __tabButtonLst; }
            set { Set(() => TabButtonLst, ref __tabButtonLst, value); }
        }

        public string ManualAgentCodeIn {
            get { return __manualAgentCodeIn; }
            set { Set(() => ManualAgentCodeIn, ref __manualAgentCodeIn, value); }
        }

        private string __dateType;
        public string DateType {
            get { return __dateType; }
            set { Set(() => DateType, ref __dateType, value); }
        }

        private DateTime? __fmDatePeriod;
        public DateTime? FmDatePeriod {
            get { return __fmDatePeriod; }
            set { Set(() => FmDatePeriod, ref __fmDatePeriod, value); }
        }

        private DateTime? __toDatePeriod;
        public DateTime? ToDatePeriod {
            get { return __toDatePeriod; }
            set { Set(() => ToDatePeriod, ref __toDatePeriod, value); }
        }

        private DateTime? __dateCycle;
        public DateTime? DateCycle {
            get { return __dateCycle; }
            set { Set(() => DateCycle, ref __dateCycle, value); }
        }

        private char? __hasRolling;
        public char? HasRolling {
            get { return __hasRolling; }
            set { Set(() => HasRolling, ref __hasRolling, value); }
        }

        private string __rollingType;
        public string RollingType {
            get { return __rollingType; }
            set { Set(() => RollingType, ref __rollingType, value); }
        }

        private decimal __avgRollingAmt;
        public decimal AvgRollingAmt {
            get { return __avgRollingAmt; }
            set { Set(() => AvgRollingAmt, ref __avgRollingAmt, value); }
        }

        private decimal __totalRollingAmt;
        public decimal TotalRollingAmt {
            get { return __totalRollingAmt; }
            set { Set(() => TotalRollingAmt, ref __totalRollingAmt, value); }
        }

        private char? __excludeExtGrp;
        public char? ExcludeExtGrp {
            get { return __excludeExtGrp; }
            set { Set(() => ExcludeExtGrp, ref __excludeExtGrp, value); }
        }

        private string __excludeLineGrp;
        public string ExcludeLineGrp {
            get { return __excludeLineGrp; }
            set { Set(() => ExcludeLineGrp, ref __excludeLineGrp, value); }
        }
        #endregion Public Property

        #region Constructor
        static PromotionSMSAgentLstViewModel() {
            SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");
        }
        #endregion

        #region Command
        private ICommand __sendSMSCommand;
        private ICommand __tagButtonCommand;

        public ICommand SendSMSCommand {
            get {
                if (__sendSMSCommand == null) {
                    __sendSMSCommand = new RelayCommand<object>((param) => ProcessingSMS(param));
                }
                return __sendSMSCommand;
            }
        }

        public ICommand TagButtonCommand {
            get {
                if (__tagButtonCommand == null) {
                    __tagButtonCommand = new RelayCommand<object>((param) => AddTag(param));
                }
                return __tagButtonCommand;
            }
        }

        private ICommand __importAgentCommand;
        public ICommand ImportAgentCommand {
            get { return __importAgentCommand ?? (__importAgentCommand = new RelayCommand(ImportAgent)); }
        }

        private ICommand __downloadAgentTemplateCommand;
        public ICommand DownloadAgentTemplateCommand {
            get { return __downloadAgentTemplateCommand ?? (__downloadAgentTemplateCommand = new RelayCommand(DownloadAgentTemplate)); }
        }

        private void ImportAgent() {
            OpenFileDialog ofd = new OpenFileDialog();
            ofd.Title = Lang.txtImportFromExcel;
            ofd.Filter = "Excel|*.xls;*.xlsx";
            ofd.Multiselect = false;
            if (ofd.ShowDialog(Application.Current.MainWindow) == true) {
                this.IsBusy = true;
                GetPromotionSMSAgentByAgentCodeLstRp _rtn = null;
                var worker = new BackgroundWorker();
                worker.DoWork += (sender, e) => {
                    try {
                        var excel = ExcelFile.Load(ofd.FileName);
                        List<string> agent = new List<string>();
                        foreach (var ws in excel.Worksheets) {
                            agent.AddRange(ws.Rows.SelectMany(row => row.AllocatedCells, (cells, cell) => cell.Value?.ToString().Trim()).Where(item => !string.IsNullOrWhiteSpace(item)).Distinct());
                        }

                        if (agent.Count > 0) {
                            _rtn = this.__repository.GetPromotionSMSAgentByAgentCodeLst(new GetPromotionSMSAgentByAgentCodeLstRt {
                                pAgentCode = string.Join(",", agent),
                                pRollingMthCnt = RollingMthCnt,
                                pRollingAmountOver = RollingAmountOver,
                                pAgentType = AgentType,
                                pAccountType = AccountType,
                                pLangCd = LoginInfo.wUsrSysLang
                            });
                        }
                    } catch (Exception ex) {
                        _rtn = new GetPromotionSMSAgentByAgentCodeLstRp {
                            msg = ex.Message
                        };
                    }
                };
                worker.RunWorkerCompleted += (sender, e) => {
                    if (_rtn?.msg == "OK") {
                        if (_rtn.wLst?.Any() == true) {
                            this.isAgentCodeImportFromExcel = true;
                            foreach (var item in _rtn.wLst.Where(item => !this.UcAgentListVM.AgentList.Any(x => x.wAgentCodeIn == item.wAgentCodeIn))) {
                                this.UcAgentListVM.AgentList.Add(new GetAgentByAgentCodeResult {
                                    wAgentCode = item.wAgentCode,
                                    wAgentCodeIn = item.wAgentCodeIn,
                                    wCName = item.wName
                                });
                            }

                            PromotionSMSAgentData = new DataList<GetPromotionSMSAgentLstResult>(_rtn.wLst.Select(item => new GetPromotionSMSAgentLstResult {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wAgentCode_Display = item.wAgentCode_Display,
                                wCName = item.wName,
                                wNickName = item.wNickName,
                                wRolling = item.wRolling,
                                wSex = item.wSex,
                                wSMSTel = item.wSMSTel
                            }));
                            loadIntoHolder(true);
                            this.isAgentCodeImportFromExcel = false;
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rtn.msg);
                    }

                    worker.Dispose();
                    this.IsBusy = false;
                };
                worker.RunWorkerAsync();
            }
        }

        private void DownloadAgentTemplate() {
            SaveFileDialog sfd = new SaveFileDialog();
            sfd.Title = Lang.txtDownloadTemplate;
            sfd.Filter = "Excel|*.xls;*.xlsx";
            if (sfd.ShowDialog(Application.Current.MainWindow) == true) {
                var excel = new ExcelFile();
                //添加一張excel表單
                var sheet = excel.Worksheets.Add("Sheet1");
                //第一個單元格
                var cell = sheet.Cells[0, 0];
                cell.Style.FillPattern.SetSolid(Color.FromArgb(166, 166, 166));
                cell.Style.Font.Weight = ExcelFont.BoldWeight;
                cell.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                cell.Value = $"{Lang.mAgent}/{Lang.mAgentCode} (e.g. {Lang.txtAgentCodeTemplateExample})";
                //第一列自適應寬度
                sheet.Columns[0].AutoFit();

                excel.Save(sfd.FileName);
                //自動打開excel文件
                Process.Start(sfd.FileName);
            }
        }

        private void AddTag(object param) {
            string tag = param as string;
            WMessage += tag;
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null)
                __spvm.Reset();

            if (__ucAgentListVM != null)
                __ucAgentListVM.Reset();

            if (PromotionSMSAgentDataHolder != null)
                PromotionSMSAgentDataHolder.Clear();

            WDate = DateTime.UtcNow;
            WMessage = "";

            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            DateTime yearMth = DateTime.Now;
            DateTime.TryParse($"{__spvm.UcDateVM?.wYear}-{__spvm.UcDateVM?.wMonth}-01", out yearMth);
            decimal avgRollingAmt = 0;
            decimal totalRollingAmt = 0;
            decimal.TryParse(__spvm.wText1, out avgRollingAmt);
            decimal.TryParse(__spvm.wText2, out totalRollingAmt);


            SetCondition("",
                         __spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                         0,
                         0,
                         __spvm.UcList3VM?.Key,
                         __spvm.UcList4VM?.Key,
                         __spvm.UcList1VM?.Key,
                         __spvm.UcDateTimePeriodVM?.wFmDate,
                         __spvm.UcDateTimePeriodVM?.wToDate,
                         yearMth,
                         __spvm.wCheckBox1?[0],
                         __spvm.UcList2VM?.Key,
                         avgRollingAmt,
                         totalRollingAmt,
                         __spvm.wCheckBox2?[0],
                         __spvm.wText3);

            LoadData(false);
            base.Run_SearchCommand();
        }

        public override void Run_SMSCommand() {
            base.Run_SMSCommand();
        }
        #endregion Command

        #region Grid Command
        private ICommand __checkAllCommand;
        private ICommand __uncheckAllCommand;

        public ICommand CheckAllCommand {
            get {
                if (__checkAllCommand == null) {
                    __checkAllCommand = new RelayCommand(() => CheckAll());
                }
                return __checkAllCommand;
            }
        }

        public ICommand UncheckAllCommand {
            get {
                if (__uncheckAllCommand == null) {
                    __uncheckAllCommand = new RelayCommand(() => UncheckAll());
                }
                return __uncheckAllCommand;
            }
        }

        private void CheckAll() {
            PromotionSMSAgentDataHolder.ToList().ForEach(obj => obj.wSelected = true);
        }

        private void UncheckAll() {
            PromotionSMSAgentDataHolder.ToList().ForEach(obj => obj.wSelected = false);
        }
        #endregion Grid Command

        #region Function

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            WMessage = "";
            WDate = DateTime.UtcNow;
            PromotionSMSAgentDataHolder = new DataList<PromotionSMSAgentLstResultHolder>();
            TabButtonLst = PromotionSMSAgentTabButtonLst.Options;

            base.Preload();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PROMOTIONSMSAGENTLST;
            ModuleTitle = "PROMOTIONSMSAGENTLST";
            TitleName = Lang.typeCRM_PromotionSMSAgentLST_Core;
            base.Set_ViewModel();
        }

        private void addPromotionSMSAgentData(string pAgentCodeIn) {
            SetCondition(pAgentCodeIn);
            LoadData(true);
        }

        private async void LoadData(bool pAddManually) {
            IsBusy = true;
            try {
                GetPromotionSMSAgentLstRt _rt = new GetPromotionSMSAgentLstRt() {
                    pManaualAgentCodeIn = ManualAgentCodeIn,
                    pAgentCodeIn = AgentCodeIn,
                    pRollingMthCnt = RollingMthCnt,
                    pRollingAmountOver = RollingAmountOver,
                    pAgentType = AgentType,
                    pAccountType = AccountType,
                    pDateType = DateType,
                    pFmDatePeriod = FmDatePeriod,
                    pToDatePeriod = ToDatePeriod,
                    pDateCycle = DateCycle,
                    pHasRolling = HasRolling,
                    pRollingType = RollingType,
                    pAvgRollingAmt = AvgRollingAmt,
                    pTotalRollingAmt = TotalRollingAmt,
                    pExcludeExtGrp = ExcludeExtGrp,
                    pExcludeLineGrp = ExcludeLineGrp,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };
                GetPromotionSMSAgentLstRp _u = await Task.Factory.StartNew(() => __repository.GetPromotionSMSAgentLst(_rt));

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPromotionSMSAgentLstResult[] _lst = _u.wLst;
                        PromotionSMSAgentData = new DataList<GetPromotionSMSAgentLstResult>(_lst);
                        loadIntoHolder(pAddManually);

                    } else {
                        PromotionSMSAgentData?.Clear();
                        PromotionSMSAgentDataHolder?.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void loadIntoHolder(bool pAddManually) {
            if (!pAddManually)
                PromotionSMSAgentDataHolder?.Clear();

            PromotionSMSAgentData.ToList().ForEach(obj => {
                if (!PromotionSMSAgentDataHolder.Where(index => index.wAgentCodeIn == obj.wAgentCodeIn).Any()) {
                    PromotionSMSAgentLstResultHolder item = new PromotionSMSAgentLstResultHolder(obj);
                    item.wAddManually = pAddManually;
                    PromotionSMSAgentDataHolder.Add(item);
                }
            });
            PromotionSMSAgentData.Clear();
        }

        private void removePromotionSMSAgentData(string pAgentCodeIn) {
            if (PromotionSMSAgentDataHolder == null)
                return;

            PromotionSMSAgentLstResultHolder _item = PromotionSMSAgentDataHolder.FirstOrDefault(obj => obj.wAgentCodeIn == pAgentCodeIn);
            if (_item != null) {
                PromotionSMSAgentDataHolder.Remove(_item);
            }
        }

        private void SetCondition(
            string pManualAgentCodeIn = "",
            string pAgentCodeIn = "",
            int pRollingMthCnt = 0,
            decimal pRollingAmountOver = 0,
            string pAgentType = "",
            string pAccountType = "",
            string pDateType = null,
            DateTime? pFmDatePeriod = null,
            DateTime? pToDatePeriod = null,
            DateTime? pDateCycle = null,
            char? pHasRolling = null,
            string pRollingType = null, // AVG、TOTAL、NULL
            decimal pAvgRollingAmt = 0,
            decimal pTotalRollingAmt = 0,
            char? pExcludeExtGrp = null, // Y、N、NULL
            string pExcludeLineGrp = null
        ) {
            ManualAgentCodeIn = pManualAgentCodeIn;
            AgentCodeIn = pAgentCodeIn;
            RollingMthCnt = pRollingMthCnt;
            RollingAmountOver = pRollingAmountOver;
            AgentType = pAgentType;
            AccountType = pAccountType;
            DateType = pDateType;
            FmDatePeriod = pFmDatePeriod;
            ToDatePeriod = pToDatePeriod;
            DateCycle = pDateCycle;
            HasRolling = pHasRolling;
            RollingType = pRollingType;
            AvgRollingAmt = pAvgRollingAmt;
            TotalRollingAmt = pTotalRollingAmt;
            ExcludeExtGrp = pExcludeExtGrp;
            ExcludeLineGrp = pExcludeLineGrp;
        }
        #endregion Function

        #region UC
        private SearchPanelViewModel __spvm;
        private UcAgentListViewModel __ucAgentListVM;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.AgentCode,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                        });

                    //有轉碼
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHasRolling",
                            pControl = SearchControl.CheckBox1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.txtHaveRolling
                        });

                    //日期類別
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pDateType",
                           pControl = SearchControl.UcList1,
                           pSeq = 3,
                           pVisibility = false,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = new List<Option> { new Option { Key = "", Title = "" }, new Option { Key = "pDatePeriod", Title = Lang.txtDatetime }, new Option { Key = "pDateCycle", Title = Lang.txtYearMth } },
                           pUcList_ItemListName = Lang.txtDateType,
                           pUcList_SelectionMode = SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    // 日期範圍
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDatePeriod",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 4,
                            pVisibility = false,
                            pDatePeriod_txtDatePeriod = string.Empty,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    //週期
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDateCycle",
                            pControl = SearchControl.Date,
                            pSeq = 5,
                            pVisibility = false,
                            pDate_YearMthText = string.Empty,
                            pDateIsShowYearMth = true,
                            pDateIsShowDate = false
                        });

                    //轉碼數
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pRollingType",
                           pControl = SearchControl.UcList2,
                           pSeq = 6,
                           pVisibility = false,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = new List<Option> { new Option { Key = "", Title = "" }, new Option { Key = "pAvgRollingAmt", Title = Lang.txtAvgRolling }, new Option { Key = "pTotalRollingAmt", Title = Lang.txtTotalRolling } },
                           pUcList_ItemListName = Lang.global_txtRolling,
                           pUcList_SelectionMode = SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pAvgRollingAmt",
                            pControl = SearchControl.Text1,
                            pSeq = 7,
                            pVisibility = false,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = string.Empty,
                            pText_Text_Ext = Lang.global_txtTenk
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTotalRollingAmt",
                            pControl = SearchControl.Text2,
                            pSeq = 8,
                            pVisibility = false,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = string.Empty,
                            pText_Text_Ext = Lang.global_txtTenk
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pExcludeExtGrp",
                            pControl = SearchControl.CheckBox6,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.txtExcludeExtGrp
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pExcludeLineGrp",
                            pControl = SearchControl.Text3,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtExcludeLineGrp
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList3,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.AdvPanel,
                            pUcList_ItemList = AgentTypeOptLst.Options,
                            pUcList_ItemListName = Lang.txtAgentType
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList4,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.AdvPanel,
                            pUcList_ItemList = AgentAccountTypeLst.Options_All,
                            pUcList_ItemListName = Lang.txtAccount_Type
                        });

                    __spvm.UcAgentCodeVM.wAgentCodeText = Lang.txtUpper;
                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                    __spvm.UcList1VM.PropertyChanged += this.SearchPanel_PropertyChanged;
                    __spvm.UcList2VM.PropertyChanged += this.SearchPanel_PropertyChanged;
                    __spvm.PropertyChanged += this.SearchPanel_PropertyChanged;
                }

                return __spvm;
            }
        }

        public UcAgentListViewModel UcAgentListVM {
            get {
                if (__ucAgentListVM == null) {
                    __ucAgentListVM = new UcAgentListViewModel();

                    //AgentList must be initialized first because of Property Changed notification
                    __ucAgentListVM.AgentList = new ObservableCollection<GetAgentByAgentCodeResult>();

                    //Remove original event Handler
                    __ucAgentListVM.PropertyChanged -= OnAgentListChanged;

                    //UcAgentListVM is given an event handler but only used to give its child, AgentList another event handler.
                    __ucAgentListVM.PropertyChanged += OnAgentListChanged;
                }

                return __ucAgentListVM;
            }
        }

        private void SearchPanel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var ucListVM = sender as UcListViewModel;
            if (ucListVM != null) {
                var keys = ucListVM.ItemList?.Select(item => item.Key).ToArray();
                foreach (var item in __spvm.SearchPanelModel.Where(item => keys.Contains(item.pName)))
                    item.pVisibility = item.pName == ucListVM.SelectedValue;
            }

            var spvm = sender as SearchPanelViewModel;
            if (spvm != null) {
                if (e.PropertyName == "wCheckBox1") {
                    var keys = new[] { "pDateType", "pDatePeriod", "pDateCycle", "pRollingType", "pAvgRollingAmt", "pTotalRollingAmt" };
                    foreach (var item in __spvm.SearchPanelModel.Where(item => keys.Contains(item.pName)))
                        item.pVisibility = spvm.wCheckBox1 == "Y" && (item.pName == "pRollingType" || item.pName == "pDateType" || item.pName == spvm.UcList1VM.SelectedValue || item.pName == spvm.UcList2VM.SelectedValue);
                }
            }

            // 先刪除屬性監聽再更新layout，否則進入死循環，內存溢出
            __spvm.UcList1VM.PropertyChanged -= this.SearchPanel_PropertyChanged;
            __spvm.UcList2VM.PropertyChanged -= this.SearchPanel_PropertyChanged;
            __spvm.PropertyChanged -= this.SearchPanel_PropertyChanged;
            __spvm.RefreshLayout();
            __spvm.UcList1VM.PropertyChanged += this.SearchPanel_PropertyChanged;
            __spvm.UcList2VM.PropertyChanged += this.SearchPanel_PropertyChanged;
            __spvm.PropertyChanged += this.SearchPanel_PropertyChanged;
        }

        /// <summary>
        /// UcAgentListVM subscribes this event handler, only AgentList will be handled
        /// </summary>
        /// <param name="sender">UcAgentListVM reference</param>
        /// <param name="e">UcAgentListVM data</param>
        private void OnAgentListChanged(object sender, PropertyChangedEventArgs e) {
            UcAgentListViewModel _item = sender as UcAgentListViewModel;
            if (e.PropertyName != "AgentList")
                return;

            //Occurs when a item in AgentList is inserted, deleted, updated.
            if (_item != null && _item.AgentList != null) { _item.AgentList.CollectionChanged += OnAgentListCollectionChanged; }
        }

        /// <summary>
        /// UcAgentListVM.AgentList subscribes this event handler
        /// </summary>
        /// <param name="sender">AgentList reference</param>
        /// <param name="e">AgentList data</param>
        private void OnAgentListCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (isAgentCodeImportFromExcel) return;

            GetAgentByAgentCodeResult _item;
            switch (e.Action) {
                case NotifyCollectionChangedAction.Add:
                    _item = e.NewItems[0] as GetAgentByAgentCodeResult;
                    addPromotionSMSAgentData(_item.wAgentCodeIn);
                    break;

                case NotifyCollectionChangedAction.Remove:
                    _item = e.OldItems[0] as GetAgentByAgentCodeResult;
                    removePromotionSMSAgentData(_item.wAgentCodeIn);
                    break;

                default:
                    break;
            }
        }

        #endregion UC

        #region SMS
        private void CreateMessage(Dictionary<string, string> ptagDict) {
            DataList<PromotionSMSAgentLstResultHolder> _items = new DataList<PromotionSMSAgentLstResultHolder>(PromotionSMSAgentDataHolder.Where(obj => obj.wSelected == true));

            foreach (PromotionSMSAgentLstResultHolder _item in _items) {
                _item.wMessage = WMessage;
                object _tmpItem;

                foreach (KeyValuePair<String, String> _tag in ptagDict) {
                    if (_tag.Value != "") {
                        _tmpItem = _item.GetType().GetProperty(_tag.Value).GetValue(_item, null);
                        _item.wMessage = _item.wMessage.Replace(_tag.Key, (_tmpItem ?? "").ToString());
                        _item.wDate = WDate;
                    }
                }
            }
        }

        /// <summary>
        /// Find out all the column paths by the column names used in the tags
        /// </summary>
        /// <param name="param">The grid stored all agent information</param>
        /// <param name="ptagDict">The Dictionary stored all and column name and the column path used in tag</param>
        private void FindColumnPath(object param, ref Dictionary<string, string> ptagDict) {
            Regex _pattern = new Regex(@"\{|\}");
            GridView _element = param as GridView;
            GridViewColumnCollection _gvColumns = _element.Columns;
            Binding _resultBinding;
            string _tagNoBracket;
            List<String> _tagKey = ptagDict.Keys.ToList();

            try {
                foreach (string _tag in _tagKey) {
                    _tagNoBracket = _pattern.Replace(_tag, "");
                    _resultBinding = _gvColumns.Where(obj => (string)obj.Header == _tagNoBracket).Select(s => (Binding)s.DisplayMemberBinding).FirstOrDefault();
                    if (_resultBinding != null)
                        ptagDict[_tag] = _resultBinding.Path.Path;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Find out all the tags in the message, and assign it as a key to dictionary
        /// </summary>
        /// <returns></returns>
        private Dictionary<String, String> FindTags() {
            Regex _pattern = new Regex(@"\{(.+?)\}");
            // To avoid connected phrase cannot be split
            string newMessage = WMessage.Replace("}{", "} {");
            MatchCollection _matchList = _pattern.Matches(newMessage);
            return _matchList.Cast<Match>().Select(match => match.Value.ToString()).ToDictionary(match => match, match => "");
        }

        private void ProcessingSMS(object param) {
            try {
                DataList<PromotionSMSAgentLstResultHolder> _items = new DataList<PromotionSMSAgentLstResultHolder>(PromotionSMSAgentDataHolder.Where(obj => obj.wSelected == true));

                if (WMessage == "" || WMessage == string.Empty) {
                    ShowMessage(DialogType.Information, Lang.global_msgNoMessage);
                    return;
                } else if (_items == null || _items.Count() == 0) {
                    ShowMessage(DialogType.Information, Lang.txtAgentNotFound);
                    return;
                } else {
                    IsBusy = true;
                    Dictionary<String, String> _tagDict = FindTags();
                    FindColumnPath(param, ref _tagDict);
                    CreateMessage(_tagDict);

                    ModelBase _param = new ModelBase() {
                        bData = _items,
                        bPageActionType = ActionType.UPDATE,
                        bFunctionCd = ViewModelCode.PROMOTIONSMSAGENTPREVIEW
                    };
                    CreatePopup(typeof(PromotionSMSAgentPreviewView), "", _param);

                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}