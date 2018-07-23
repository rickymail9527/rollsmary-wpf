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
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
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
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PromotionSMSAgentLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Property
        private IMarketingRepository __repository;
        // 是否從Excel手動導入戶口
        private bool isAgentCodeImportFromExcel;
        #endregion Private Property

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    var __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                }

                return __searchPanelVM;
            }
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcAgentListViewModel __ucAgentListVM;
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

        private string __accountType = string.Empty;
        public string AccountType {
            get { return __accountType; }
            set { Set(() => AccountType, ref __accountType, value); }
        }

        private string __agentCodeIn = string.Empty;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { Set(() => AgentCodeIn, ref __agentCodeIn, value); }
        }

        private string __manualAgentCodeIn = string.Empty;
        public string ManualAgentCodeIn {
            get { return __manualAgentCodeIn; }
            set { Set(() => ManualAgentCodeIn, ref __manualAgentCodeIn, value); }
        }

        private string __agentType = string.Empty;
        public string AgentType {
            get { return __agentType; }
            set { Set(() => AgentType, ref __agentType, value); }
        }

        private bool __isAllSelected;
        public bool IsAllSelected {
            get { return __isAllSelected; }
            set { Set(() => IsAllSelected, ref __isAllSelected, value); }
        }

        private decimal __rollingAmountOver;
        public decimal RollingAmountOver {
            get { return __rollingAmountOver; }
            set { Set(() => RollingAmountOver, ref __rollingAmountOver, value); }
        }

        private int __rollingMthCnt;
        public int RollingMthCnt {
            get { return __rollingMthCnt; }
            set { Set(() => RollingMthCnt, ref __rollingMthCnt, value); }
        }

        // 發送日期
        private DateTime? __wDate;
        public DateTime? wDate {
            get { return __wDate ?? (__wDate = DateTime.Now.Date); }
            set { Set(() => wDate, ref __wDate, value); }
        }

        // 發送時間段： HH: {00 / 15 / 30 / 45}
        private DateTime? __wTime;
        public DateTime? wTime {
            get { return __wTime ?? (__wTime = DateTime.MinValue.AddHours(DateTime.Now.Hour).AddMinutes((DateTime.Now.Minute / 15 + 1) * 15)); } // 比當前時間所在時刻（Minute / 15）多一刻鐘（1刻鐘 = 15分鐘），例如：CurrMinute = 10, (10 / 15 + 1) * 15 = 15 
            set { Set(() => wTime, ref __wTime, value); }
        }

        // 發送日期時間
        private DateTime SendDateTime => this.wDate.Value.Date.AddHours(this.wTime.Value.Hour).AddMinutes(this.wTime.Value.Minute);

        private string __wMessage = string.Empty;
        public string wMessage {
            get { return __wMessage; }
            set { Set(() => wMessage, ref __wMessage, value); }
        }

        private DataList<Option> __tabButtonLst;
        public DataList<Option> TabButtonLst {
            get { return __tabButtonLst; }
            set { Set(() => TabButtonLst, ref __tabButtonLst, value); }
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

        private ObservableCollection<GetPromotionSMSAgentLstResult> __promotionSMSAgentData;
        public ObservableCollection<GetPromotionSMSAgentLstResult> PromotionSMSAgentData {
            get { return __promotionSMSAgentData; }
            set { Set(() => PromotionSMSAgentData, ref __promotionSMSAgentData, value); }
        }

        private ObservableCollection<PromotionSMSAgentLstResultHolder> __promotionSMSAgentDataHolder;
        public ObservableCollection<PromotionSMSAgentLstResultHolder> PromotionSMSAgentDataHolder {
            get { return __promotionSMSAgentDataHolder; }
            set { Set(() => PromotionSMSAgentDataHolder, ref __promotionSMSAgentDataHolder, value); }
        }
        #endregion Public Property

        #region ICOMMAND
        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<object>((param) => ProcessingSMS(param))); }
        }

        private ICommand __tagButtonCommand;
        public ICommand TagButtonCommand {
            get { return __tagButtonCommand ?? (__tagButtonCommand = new RelayCommand<object>((param) => AddTag(param))); }
        }

        private ICommand __importAgentCommand;
        public ICommand ImportAgentCommand {
            get { return __importAgentCommand ?? (__importAgentCommand = new RelayCommand(ImportAgent)); }
        }

        private ICommand __downloadAgentTemplateCommand;
        public ICommand DownloadAgentTemplateCommand {
            get { return __downloadAgentTemplateCommand ?? (__downloadAgentTemplateCommand = new RelayCommand(DownloadAgentTemplate)); }
        }

        private ICommand __checkAllCommand;
        public ICommand CheckAllCommand {
            get { return __checkAllCommand ?? (__checkAllCommand = new RelayCommand(() => CheckAll())); }
        }

        private ICommand __uncheckAllCommand;
        public ICommand UncheckAllCommand {
            get { return __uncheckAllCommand ?? (__uncheckAllCommand = new RelayCommand(() => UncheckAll())); }
        }
        #endregion

        #region Constructor
        static PromotionSMSAgentLstViewModel() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
        }

        public PromotionSMSAgentLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PROMOTIONSMSAGENTLST;
            ModuleTitle = "PROMOTIONSMSAGENTLST";
            TitleName = Lang.typeCRM_PromotionSMSAgentLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            PromotionSMSAgentDataHolder = new DataList<PromotionSMSAgentLstResultHolder>();
            TabButtonLst = PromotionSMSAgentTabButtonLst.Options;
            SearchPanelVM = GetSearchPanelVM();

            base.Preload();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            UcAgentListVM?.Reset();
            PromotionSMSAgentDataHolder?.Clear();
            // 重新獲取當前日期時間
            wDate = null;
            wTime = null;
            wMessage = string.Empty;

            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            DateTime yearMth = $"{SearchPanelVM.UcDateVM?.wYear}-{SearchPanelVM.UcDateVM?.wMonth}-01".TryParse<DateTime>();
            decimal avgRollingAmt = SearchPanelVM.wText1.TryParse<decimal>();
            decimal totalRollingAmt = SearchPanelVM.wText2.TryParse<decimal>();

            SetCondition("",
                         SearchPanelVM.UcAgentCodeVM.wAgentCodeIn ?? "",
                         0,
                         0,
                         SearchPanelVM.UcList3VM?.Key,
                         SearchPanelVM.UcList4VM?.Key,
                         SearchPanelVM.UcList1VM?.Key,
                         SearchPanelVM.UcDateTimePeriodVM?.wFmDate,
                         SearchPanelVM.UcDateTimePeriodVM?.wToDate,
                         yearMth,
                         SearchPanelVM.wCheckBox1?[0],
                         SearchPanelVM.UcList2VM?.Key,
                         avgRollingAmt,
                         totalRollingAmt,
                         SearchPanelVM.wCheckBox2?[0],
                         SearchPanelVM.wText3);

            LoadData(false);
            base.Run_SearchCommand();
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private SearchPanelViewModel GetSearchPanelVM(bool isFilterEnabled = true) {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>(),
                VisFilterBtn = Visibility.Visible,
                IsFilterEnabled = isFilterEnabled
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.AgentCode,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                });

            //有轉碼
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHasRolling",
                    pControl = SearchControl.CheckBox1,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pCheckBox_Text = Lang.txtHaveRolling
                });

            //日期類別
            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pDateType",
                   pControl = SearchControl.UcList1,
                   pSeq = 3,
                   pVisibility = false,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = new List<Option> {
                               new Option { Key = "", Title = "" },
                               new Option { Key = "pDatePeriod", Title = Lang.txtDatetime },
                               new Option { Key = "pDateCycle", Title = Lang.txtYearMth }
                   },
                   pUcList_ItemListName = Lang.txtDateType,
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            // 日期範圍
            _spvm.SearchPanelModel.Add(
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
            _spvm.SearchPanelModel.Add(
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
            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pRollingType",
                   pControl = SearchControl.UcList2,
                   pSeq = 6,
                   pVisibility = false,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = new List<Option> {
                               new Option { Key = "", Title = "" },
                               new Option { Key = "pAvgRollingAmt", Title = Lang.txtAvgRolling },
                               new Option { Key = "pTotalRollingAmt", Title = Lang.txtTotalRolling }
                   },
                   pUcList_ItemListName = Lang.global_txtRolling,
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAvgRollingAmt",
                    pControl = SearchControl.Text1,
                    pSeq = 7,
                    pVisibility = false,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = string.Empty,
                    pText_Text_Ext = Lang.global_txtTenk
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTotalRollingAmt",
                    pControl = SearchControl.Text2,
                    pSeq = 8,
                    pVisibility = false,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = string.Empty,
                    pText_Text_Ext = Lang.global_txtTenk
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pExcludeExtGrp",
                    pControl = SearchControl.CheckBox6,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pCheckBox_Text = Lang.txtExcludeExtGrp
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pExcludeLineGrp",
                    pControl = SearchControl.Text3,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtExcludeLineGrp
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList3,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = AgentTypeOptLst.Options,
                    pUcList_ItemListName = Lang.txtAgentType
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList4,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = AgentAccountTypeLst.Options_All,
                    pUcList_ItemListName = Lang.txtAccount_Type
                });

            _spvm.UcAgentCodeVM.wAgentCodeText = Lang.txtUpper;
            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            _spvm.UcList1VM.PropertyChanged += this.SearchPanel_PropertyChanged;
            _spvm.UcList2VM.PropertyChanged += this.SearchPanel_PropertyChanged;
            _spvm.PropertyChanged += this.SearchPanel_PropertyChanged;

            return _spvm;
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
                                pLangCd = LoginInfo.wUsrSysLang,
                                bIp = LoginInfo.wCurrentIp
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

                            // 如果有非手動添加的，清空
                            if (PromotionSMSAgentDataHolder?.Any(item => item.wAddManually != true) == true)
                                PromotionSMSAgentDataHolder.Clear();

                            LoadIntoHolder(true);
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
            if (sfd.ShowDialog() == true) {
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
            wMessage += param as string;
        }

        private void CheckAll() {
            PromotionSMSAgentDataHolder.Foreach(item => item.wSelected = true);
        }

        private void UncheckAll() {
            PromotionSMSAgentDataHolder.Foreach(obj => obj.wSelected = false);
        }

        private async void LoadData(bool pAddManually) {
            try {
                this.IsBusy = true;

                // 前后兩次操作方式不一樣，清空舊記錄
                if (PromotionSMSAgentDataHolder?.Any(item => item.wAddManually != pAddManually) == true)
                    PromotionSMSAgentDataHolder.Clear();

                if (!pAddManually)
                    this.UcAgentListVM.AgentList.Clear();

                var _rt = new GetPromotionSMSAgentLstRt() {
                    pManaualAgentCodeIn = ManualAgentCodeIn,
                    pAgentCodeIn = AgentCodeIn,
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
                    bPageSize = Int32.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Factory.StartNew(() => __repository.GetPromotionSMSAgentLst(_rt));

                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        PromotionSMSAgentData = new DataList<GetPromotionSMSAgentLstResult>(_rp.wLst);
                        LoadIntoHolder(pAddManually);
                    } else {
                        PromotionSMSAgentData?.Clear();
                        PromotionSMSAgentDataHolder?.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private void LoadIntoHolder(bool pAddManually) {
            if (!pAddManually)
                PromotionSMSAgentDataHolder?.Clear();

            foreach (var item in PromotionSMSAgentData.Where(item => !PromotionSMSAgentDataHolder.Any(index => index.wAgentCodeIn == item.wAgentCodeIn)).ToList()) {
                var obj = new PromotionSMSAgentLstResultHolder(item);
                obj.wAddManually = pAddManually;
                PromotionSMSAgentDataHolder.Add(obj);
            }

            PromotionSMSAgentData.Clear();
        }

        private void AddPromotionSMSAgentData(string pAgentCodeIn) {
            SetCondition(pManualAgentCodeIn: pAgentCodeIn, pHasRolling: 'N');
            LoadData(true);
        }

        private void RemovePromotionSMSAgentData(string pAgentCodeIn) {
            if (PromotionSMSAgentDataHolder == null)
                return;

            var _item = PromotionSMSAgentDataHolder.FirstOrDefault(item => item.wAgentCodeIn == pAgentCodeIn);
            if (_item != null)
                PromotionSMSAgentDataHolder.Remove(_item);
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

        private void SearchPanel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (sender is SearchPanelViewModel && e.PropertyName == "IsFilterEnabled") {
                SearchPanelVM = GetSearchPanelVM((sender as SearchPanelViewModel).IsFilterEnabled);
            } else {
                var ucListVM = sender as UcListViewModel;
                if (ucListVM != null) {
                    var keys = ucListVM.ItemList?.Select(item => item.Key).ToArray();
                    foreach (var item in SearchPanelVM.SearchPanelModel.Where(item => keys.Contains(item.pName)))
                        item.pVisibility = item.pName == ucListVM.SelectedValue;
                }

                var spvm = sender as SearchPanelViewModel;
                if (spvm != null) {
                    if (e.PropertyName == "wCheckBox1") {
                        var keys = new[] { "pDateType", "pDatePeriod", "pDateCycle", "pRollingType", "pAvgRollingAmt", "pTotalRollingAmt" };
                        foreach (var item in SearchPanelVM.SearchPanelModel.Where(item => keys.Contains(item.pName)))
                            item.pVisibility = spvm.wCheckBox1 == "Y" && (item.pName == "pRollingType" || item.pName == "pDateType" || item.pName == spvm.UcList1VM.SelectedValue || item.pName == spvm.UcList2VM.SelectedValue);
                    }
                }

                // 先刪除屬性監聽再更新layout，否則進入死循環，內存溢出
                SearchPanelVM.UcList1VM.PropertyChanged -= this.SearchPanel_PropertyChanged;
                SearchPanelVM.UcList2VM.PropertyChanged -= this.SearchPanel_PropertyChanged;
                SearchPanelVM.PropertyChanged -= this.SearchPanel_PropertyChanged;
                SearchPanelVM.RefreshLayout();
                SearchPanelVM.UcList1VM.PropertyChanged += this.SearchPanel_PropertyChanged;
                SearchPanelVM.UcList2VM.PropertyChanged += this.SearchPanel_PropertyChanged;
                SearchPanelVM.PropertyChanged += this.SearchPanel_PropertyChanged;
            }
        }

        /// <summary>
        /// UcAgentListVM subscribes this event handler, only AgentList will be handled
        /// </summary>
        /// <param name="sender">UcAgentListVM reference</param>
        /// <param name="e">UcAgentListVM data</param>
        private void OnAgentListChanged(object sender, PropertyChangedEventArgs e) {
            UcAgentListViewModel _item = sender as UcAgentListViewModel;
            if (e.PropertyName == "AgentList") {
                //Occurs when a item in AgentList is inserted, deleted, updated.
                if (_item?.AgentList != null)
                    _item.AgentList.CollectionChanged += OnAgentListCollectionChanged;
            }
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
                    AddPromotionSMSAgentData(_item.wAgentCodeIn);
                    break;

                case NotifyCollectionChangedAction.Remove:
                    _item = e.OldItems[0] as GetAgentByAgentCodeResult;
                    RemovePromotionSMSAgentData(_item.wAgentCodeIn);
                    break;

                default:
                    break;
            }
        }
        #endregion

        #region SMS
        private void CreateMessage(Dictionary<string, string> ptagDict) {
            var _items = new DataList<PromotionSMSAgentLstResultHolder>(PromotionSMSAgentDataHolder.Where(item => item.wSelected == true));

            foreach (PromotionSMSAgentLstResultHolder _item in _items) {
                _item.wMessage = wMessage;
                _item.wDate = this.SendDateTime;

                foreach (var _tag in ptagDict.Where(item => item.Value != "")) {
                    var _tmpItem = _item.GetType().GetProperty(_tag.Value).GetValue(_item, null);
                    _item.wMessage = _item.wMessage.Replace(_tag.Key, (_tmpItem ?? "").ToString());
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
            List<string> _tagKey = ptagDict.Keys.ToList();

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
        private Dictionary<string, string> FindTags() {
            Regex _pattern = new Regex(@"\{(.+?)\}");
            // To avoid connected phrase cannot be split
            string newMessage = wMessage.Replace("}{", "} {");
            MatchCollection _matchList = _pattern.Matches(newMessage);
            return _matchList.Cast<Match>().Select(match => match.Value.ToString()).ToDictionary(match => match, match => "");
        }

        private void ProcessingSMS(object param) {
            try {
                DataList<PromotionSMSAgentLstResultHolder> _items = new DataList<PromotionSMSAgentLstResultHolder>(PromotionSMSAgentDataHolder.Where(obj => obj.wSelected == true));

                if (wMessage == "" || wMessage == string.Empty) {
                    ShowMessage(DialogType.Information, Lang.global_msgNoMessage);
                    return;
                } else if (_items == null || _items.Count() == 0) {
                    ShowMessage(DialogType.Information, Lang.txtAgentNotFound);
                    return;
                } else {
                    IsBusy = true;
                    Dictionary<string, string> _tagDict = FindTags();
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
