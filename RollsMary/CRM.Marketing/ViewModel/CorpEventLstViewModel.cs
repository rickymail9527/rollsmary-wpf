using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Input;


namespace CRM.Marketing.ViewModel {
    public class CorpEventLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (SearchPanelVM != null) {
                SearchPanelVM.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                SearchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CorpEventLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IMarketingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetCorpEventLstResult> __corpEventLst;
        public ObservableCollection<GetCorpEventLstResult> CorpEventLst {
            get { return __corpEventLst; }
            set { Set(() => CorpEventLst, ref __corpEventLst, value); }
        }

        private ObservableCollection<Option> __corpEventTypeLst;
        public ObservableCollection<Option> CorpEventTypeLst {
            get { return __corpEventTypeLst; }
            set { Set(() => CorpEventTypeLst, ref __corpEventTypeLst, value); }
        }

        private ObservableCollection<Option> __corpEventSubTypeLst;
        public ObservableCollection<Option> CorpEventSubTypeLst {
            get { return __corpEventSubTypeLst; }
            set { Set(() => CorpEventSubTypeLst, ref __corpEventSubTypeLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCorpEventCommand;
        public ICommand EditCorpEventCommand {
            get { return __editCorpEventCommand ?? (__editCorpEventCommand = new RelayCommand<GetCorpEventLstResult>(EditCorpEvent)); }
        }
        #endregion

        #region CONSTRUCTOR
        public CorpEventLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CORPEVENTLST;
            ModuleTitle = "CORPEVENTLST";
            TitleName = Lang.typeCORPEVENTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();

            if (ParamIn != null) {
                SearchPanelVM.UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            } else {
                this.SearchStr = null;
            }

            SearchPanelVM.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
            SearchPanelVM.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() {
                bData = CorpEventLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.CORPEVENTLST
            };
            CreatePopup(typeof(CorpEventDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            // 如果ResetCustomQuery已經搜索過一次，就不再進行搜索
            if (!this.__isResetSearchDone)
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                var _filterLst = new Dictionary<string, string>() {
                    {"pAgentCodeIn",SearchPanelVM.UcAgentCodeVM.wAgentCodeIn },
                    {"pEventName", SearchPanelVM.wText1},
                    {"pDateFrom", SearchPanelVM.UcDateTimePeriod2VM?.wFmDate?.ToString("yyyy-MM-dd")},
                    {"pDateTo", SearchPanelVM.UcDateTimePeriod2VM?.wToDate?.ToString("yyyy-MM-dd")},
                    {"pEventType", SearchPanelVM.UcList1VM.Key},
                    {"pEventSubType", SearchPanelVM.UcList2VM.Key},
                    {"pStatus", SearchPanelVM.UcList3VM.Key.IsNull(" ") }
                };

                var _rt = new GetCorpEventReportRt() {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Where(x => !string.IsNullOrWhiteSpace(x.Value)).Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetCorpEventReport(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wData?.Length > 0) {
                        Open_Files(_rp.wData, this.FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                var _lst = new List<Option> { new Option { Key = string.Empty, Title = string.Empty } };
                _lst.AddRange(this.CorpEventSubTypeLst?.Where(item => item.wDescr == SearchPanelVM.UcList1VM.Key));

                SearchPanelVM.UcList2VM.ItemList = _lst;
                SearchPanelVM.RefreshLayout();
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _corpEventTypeLst = null;
                ObservableCollection<Option> _corpEventSubTypeLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _corpEventTypeLst = this.LoadCorpEventType(),
                        () => _corpEventSubTypeLst = this.LoadCorpEventSubType(),
                        () => _statusLst = this.LoadStatus());
                });

                this.CorpEventTypeLst = _corpEventTypeLst;
                this.CorpEventSubTypeLst = _corpEventSubTypeLst;
                this.StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadCorpEventType() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };

            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "PROGRAMME_TYPE" && string.IsNullOrWhiteSpace(item.wParentCode)).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

            return _lst;

        }

        private ObservableCollection<Option> LoadCorpEventSubType() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };

            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "PROGRAMME_SUB_TYPE" && !string.IsNullOrWhiteSpace(item.wParentCode)).Select(item => new Option { Key = item.wCode, Title = item.wTitle, wDescr = item.wParentCode }));

            return _lst;

        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };

            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    CorpEventLst = new ObservableCollection<GetCorpEventLstResult>(list);
                    UcPagerVM.RecordCount = list.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    CorpEventLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetCorpEventLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetCorpEventLstRt() {
                pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                pEventName = SearchPanelVM.wText1,
                pDateFrom = SearchPanelVM.UcDateTimePeriod2VM?.wFmDate,
                pDateTo = SearchPanelVM.UcDateTimePeriod2VM?.wToDate,
                pEventType = SearchPanelVM.UcList1VM.Key,
                pEventSubType = SearchPanelVM.UcList2VM.Key,
                pStatus = SearchPanelVM.UcList3VM.Key.IsNull(" ").FirstOrDefault(),
                pPageSize = pPageSize,
                pPageNum = pPageNum,
                bMainCompNo = LoginInfo.wCompMainNo,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp

            };

            return __repository.GetCorpEventLst(_rt);
        }

        private GetCorpEventLstResult[] LoadDataCallback(GetCorpEventLstRp _rp) {
            GetCorpEventLstResult[] list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditCorpEvent(GetCorpEventLstResult result) {
            ModelBase _param = new ModelBase() {
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.CORPEVENTLST,
                bRowID = result.RowID
            };
            CreatePopup(typeof(CorpEventDtlView), string.Empty, _param, true, _param.bActionType);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 1,
                    pVisibility = true,
                    pAgentCode_Text = Lang.wAccount
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 2,
                    pText_Text = Lang.wName,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.global_txtType,
                    pVisibility = true,
                    pSeq = 4,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CorpEventTypeLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.global_txtSubType,
                    pVisibility = true,
                    pSeq = 5,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList3,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 6,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            return _spvm;
        }
        #endregion
    }
}
