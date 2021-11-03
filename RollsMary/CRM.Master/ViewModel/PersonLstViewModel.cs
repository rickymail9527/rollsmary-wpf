using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class PersonLstViewModel : MvvmObserver {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PersonLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private char? __statusKey = ' ';
        private IMasterRepository _repository;
        private string __agentCodeInKey = string.Empty;
        private string __cNameKey = string.Empty;
        private string __eNameKey = string.Empty;
        private string __englishPinyinKey = string.Empty;
        private string __idNoKey = string.Empty;
        private string __roleKey = string.Empty;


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
                    __ucPagerVM = new UcPagerViewModel() { PageNum = 1 };
                    UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetPersonAuth_MasterResult> __PersonData;
        public ObservableCollection<GetPersonAuth_MasterResult> PersonData {
            get { return __PersonData; }
            set { this.SetValue(ref __PersonData, value); }
        }

        private ObservableCollection<Option> _personRoleLst;
        public ObservableCollection<Option> PersonRoleLst {
            get { return _personRoleLst; }
            set { Set(() => PersonRoleLst, ref _personRoleLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private bool __isClientSettingInfo = true;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set { Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumn = string.Empty;
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion

        #endregion

        #region ICOMMAND
        private ICommand __editPersonCommand;
        public ICommand EditPersonCommand {
            get { return __editPersonCommand ?? (__editPersonCommand = new RelayCommand<object>((param) => EditPerson(param))); }
        }

        private ICommand _removePersonCommand;
        public ICommand RemovePersonCommand {
            get { return _removePersonCommand ?? (_removePersonCommand = new RelayCommand<object>((param) => RemovePerson(param))); }
        }


        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowBirthdateColumnCommand { get; private set; }

        private bool __VisBirthdateColumn = false;

        public bool VisBirthdateColumn {
            get { return __VisBirthdateColumn; }
            set { Set(() => VisBirthdateColumn, ref __VisBirthdateColumn, value); }
        }

        public RelayCommand ShowIDNoColumnCommand { get; private set; }

        private bool __VisIDNoColumn = false;

        public bool VisIDNoColumn {
            get { return __VisIDNoColumn; }
            set { Set(() => VisIDNoColumn, ref __VisIDNoColumn, value); }
        }
        
        #endregion

        #region CONSTRUCTOR
        public PersonLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowBirthdateColumnCommand = new RelayCommand(OnShowBirthdateColumnCommand);
            ShowIDNoColumnCommand = new RelayCommand(OnShowIDNoColumnCommand);
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONLST;
            ModuleTitle = "PERSONLST";
            TitleName = Lang.typePERSONLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            IsClientSettingInfo = ParamIn.bFunctionCd == "SETTINGS";

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetPersonAuth_MasterResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);

            Run_Base_Command(CommandLst.SearchCommand);
            #endregion
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadPersonAuthData(); This command is run inside UcPagerVM property changed
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PersonData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONDTL };

            if (IsClientSettingInfo)
                _param.bPageActionType = "ClientSettingPageGridList";

            CreatePopup(typeof(PersonDtlView), "", _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.PERSONLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
                if (pParam.bType == "ShowBirthdateColumn") {
                    VisBirthdateColumn = true;
                    return;
                }
                if (pParam.bType == "ShowIDNoColumn") {
                    VisIDNoColumn = true;
                    return;
                }

            } else if (pParam.bData is GetPersonAuth_MasterResult) {
                OnDeleteData(pParam.bData as GetPersonAuth_MasterResult);
            }   

        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _personRoleLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(1000),
                        () => _statusLst = this.LoadStatus(),
                        () => _personRoleLst = this.LoadPersonRole());
                });

                StatusLst = _statusLst;
                PersonRoleLst = _personRoleLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadPersonRole() {
            return Helper.Utils.GetLookupList("PERSON_ROLE");
        }

        private ObservableCollection<Option> LoadStatus() {
            var _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
            _statusLst.Insert(0, new Option { Title = string.Empty, Key = " " });

            return _statusLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    PersonData = new ObservableCollection<GetPersonAuth_MasterResult>(list);
                    UcPagerVM.RecordCount = PersonData.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    PersonData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetPersonAuthRp LoadData(int pPageNum, int pPageSize) {
            var rt = new GetPersonAuthRt() {
                pAgentCodeIn = __agentCodeInKey,
                pCName = __cNameKey,
                pEName = __eNameKey,
                pEnglishPinyin = __englishPinyinKey,
                pIDNo = __idNoKey,
                pRole = __roleKey,
                pStatus = __statusKey,
                pSort = SortedCustomQueryColumn,
                bPageSize = pPageSize,
                bPageNum = pPageNum,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return _repository.GetPersonAuth(rt);
        }

        private GetPersonAuth_MasterResult[] LoadDataCallback(GetPersonAuthRp _rp) {
            GetPersonAuth_MasterResult[] _list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? "";
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wAgentCodeIn_DESC|") == 0) {//wAgentCodeIn
                            _list = _list.OrderByDescending(s => s.wAgentCodeIn).ToArray();
                        } else if (_sort.IndexOf("|wAgentCodeIn|") == 0) {
                            _list = _list.OrderBy(s => s.wAgentCodeIn).ToArray();
                        } else if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                            _list = _list.OrderByDescending(s => s.wCName).ToArray();
                        } else if (_sort.IndexOf("|wCName|") == 0) {
                            _list = _list.OrderBy(s => s.wCName).ToArray();
                        } else if (_sort.IndexOf("|wEName_DESC|") == 0) { //wEName
                            _list = _list.OrderByDescending(s => s.wEName).ToArray();
                        } else if (_sort.IndexOf("|wEName|") == 0) {
                            _list = _list.OrderBy(s => s.wEName).ToArray();
                        } else if (_sort.IndexOf("|wRole_DESC|") == 0) {//wRole
                            _list = _list.OrderByDescending(s => s.wRole).ToArray();
                        } else if (_sort.IndexOf("|wRole|") == 0) {
                            _list = _list.OrderBy(s => s.wRole).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                            _list = _list.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            _list = _list.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                            _list = _list.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                            _list = _list.OrderBy(s => s.wUpdByCName).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _list;
        }
        #endregion


        #region PRIVATE FUNCTIONS
        private async void EditPerson(object pRecord) {
            var result = pRecord as GetPersonAuth_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONDTL };

            if (IsClientSettingInfo)
                _param.bPageActionType = "ClientSettingPageGridList";

            CreatePopup(typeof(PersonDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemovePerson(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteData(GetPersonAuth_MasterResult result) {
            try {
                this.IsBusy = true;

                var list = new[] {
                    new SetPersonResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wGender = 'M',
                        wUpdBy = base.UpdateUserRid ?? 0,
                    }
                };

                var rt = new SetPersonRt {
                    pLst = list,
                    bActionType = 'D',
                    bIp = LoginInfo.wCurrentIp
                };

                await Task.Factory.StartNew(() => _repository.SetPerson(rt, ActionType.DELETE));
                await this.LoadData();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Person Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __statusKey = null;
            __agentCodeInKey = null;
            __cNameKey = null;
            __eNameKey = null;
            __englishPinyinKey = null;
            __idNoKey = null;
            __roleKey = null;

            if (!pIsInit) {
                __agentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __cNameKey = SearchPanelVM.wText1;
                __eNameKey = SearchPanelVM.wText2;
                __englishPinyinKey = SearchPanelVM.wText3;
                __idNoKey = SearchPanelVM.wText4;
                __roleKey = SearchPanelVM.UcList1VM.Key;
                __statusKey = char.Parse(SearchPanelVM.UcList2VM.Key);
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 1,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_DisplayInPerson
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCName",
                    pControl = SearchControl.Text1,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryCName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEName",
                    pControl = SearchControl.Text2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryEName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEnglishPinyin",
                    pControl = SearchControl.Text3,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryEnglishPinyinInDoc
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIDNo",
                    pControl = SearchControl.Text4,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryIDNoInDoc
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wRole,
                    pUcList_ItemList = PersonRoleLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStatus",
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.txtQueryStatus,
                    pVisibility = true,
                    pSeq = 7,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList3,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 8,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            return _spvm;
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList3VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList3VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetPersonAuth_MasterResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetPersonAuth_MasterResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList3VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList3VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList3VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList3VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList3VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "戶口/客人/推廣 - 客戶管理 - 名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PERSONLST, bType = "ShowNameColumn" }, ViewModelCode.PERSONLST);

                SearchStr = "";

            }
        }

        private void OnShowBirthdateColumnCommand() {

            if (!VisBirthdateColumn) {

                SearchStr = "戶口/客人/推廣 - 客戶管理 - 出生日期";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PERSONLST, bType = "ShowBirthdateColumn" }, ViewModelCode.PERSONLST);

                SearchStr = "";

            }
        }

        private void OnShowIDNoColumnCommand() {

            if (!VisIDNoColumn) {

                SearchStr = "戶口/客人/推廣 - 客戶管理 - 證件號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PERSONLST, bType = "ShowIDNoColumn" }, ViewModelCode.PERSONLST);

                SearchStr = "";

            }
        }





        #endregion
    }

}
