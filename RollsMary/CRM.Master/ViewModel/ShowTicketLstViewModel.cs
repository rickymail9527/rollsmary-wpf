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
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
namespace CRM.Master.ViewModel {
    public class ShowTicketLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowTicketLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private UcPagerViewModel __UcPagerVM;
        private ObservableCollection<Option> __statusLst;
        private ObservableCollection<GetShow_MasterResult> __lvData;
        private string __wHeaderTitle;
        private bool _isVisibleCnt;
        private bool _isHiddenCnt;
        private bool __isSelectedItem;
        private DataList<Option> __venueLst;
        private DataList<Option> __isFullDayLst;
        private string __nameKey;
        private string __venueKey;
        private DateTime? __startDateKey;
        private DateTime? __endDateKey;
        private char? __isFullDayKey;
        private string __contentKey;
        private char? __statusKey;
        #endregion private properties

        #region public Properties
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }

        }
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }

        public bool IsVisibleCnt {
            get {
                return _isVisibleCnt;
            }
            set {
                Set(() => IsVisibleCnt, ref _isVisibleCnt, value);
                this.IsHiddenCnt = !value;
            }
        }

        public bool IsHiddenCnt {
            get {
                return _isHiddenCnt;
            }
            set {
                Set(() => IsHiddenCnt, ref _isHiddenCnt, value);
            }

        }

        public bool IsSelectedItem {
            get {
                return __isSelectedItem;
            }
            set {
                Set(() => IsSelectedItem, ref __isSelectedItem, value);
            }
        }

        public ObservableCollection<GetShow_MasterResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        public DataList<Option> VenueLst {
            get { return __venueLst; }
            set { Set(() => VenueLst, ref __venueLst, value); }
        }

        public DataList<Option> IsFullDayLst {
            get { return __isFullDayLst; }
            set { Set(() => IsFullDayLst, ref __isFullDayLst, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion

        #endregion

        #region constructor
        public ShowTicketLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region Private Function

        private async void LoadTicketSettingData() {
            IsBusy = true;
            try {
                GetShowRt _rt = new GetShowRt() {
                    pName = __nameKey,
                    pVenue = __venueKey,
                    pStartDate = __startDateKey,
                    pEndDate = __endDateKey,
                    pIsFullDay = __isFullDayKey,
                    pContent = __contentKey,
                    pStatus = __statusKey,
                    pSort = SortedCustomQueryColumn,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pLangcd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetShowRp _u = await __repository.GetShowAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetShow_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wShowName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wShowName).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            }
                        }
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                        lvData = new ObservableCollection<GetShow_MasterResult>(_lst);
                        __UcPagerVM.RecordCount = lvData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (lvData != null)
                            lvData.Clear();

                        __UcPagerVM.RecordCount = 0;

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadVenue() {
            IsBusy = true;
            try {
                VenueLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION"));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadIsFullDay() {
            try {
                DataList<Option> _isFullDayLst = new DataList<Option>();
                _isFullDayLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _isFullDayLst.Add(_result);
                }

                IsFullDayLst = _isFullDayLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        #region Custom Query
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetShow_MasterResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList4VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList4VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList4VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList4VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList4VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        private void GetFilterResult(bool pIsInit) {
            __nameKey = null;
            __venueKey = null;
            __startDateKey = null;
            __endDateKey = null;
            __isFullDayKey = null;
            __contentKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __nameKey = __spvm.wText1;
                __venueKey = __spvm.UcList1VM.Key;
                __isFullDayKey = char.Parse(__spvm.UcList2VM.Key);
                __contentKey = __spvm.wText2;
                __statusKey = char.Parse(__spvm.UcList3VM.Key);

                if (__spvm.UcDateVM.wDate != null)
                    __startDateKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __endDateKey = __spvm.UcDate2VM.wDate.Value.Date;
            }
        }

        #endregion Function

        #region public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHOWTICKETLST;
            ModuleTitle = "SHOWTICKETLST";
            TitleName = Lang.typeSHOWTICKETLST_Core;
            base.Set_ViewModel();

        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList4VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList4VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetShow_MasterResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            //LoadTicketSettingData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        #endregion

        #region Command
        #region Search Command
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        #endregion

        #region Run Command
        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadTicketSettingData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion

        #region Add Command
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = lvData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SHOWTICKETDTL };

            CreatePopup(typeof(ShowTicketDtlView), "", _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);

        }
        #endregion

        #region Remove Command
        private ICommand __removeShow;
        public ICommand removeShow {
            get {
                if (__removeShow == null)
                    __removeShow = new RelayCommand<object>((param) => RemoveShow(param));
                return __removeShow;
            }
        }
        private void RemoveShow(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetShow_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetShow_MasterResult result = pRecord;
                List<SetShowDetailsResult> list = new List<SetShowDetailsResult>();
                list.Add(
                    new SetShowDetailsResult {
                        RowID = result.RowID,
                        wName = result.wShowName,
                        wVenue = result.wVenue,
                        wContent = String.IsNullOrEmpty(result.wShowContent) ? " " : result.wShowContent,
                        wStartDate = result.wStartDt,
                        wEndDate = result.wEndDt,
                        wIsExtraName = result.wIsExtraName,
                        wPerformanceArea = string.IsNullOrWhiteSpace(result.wPerformanceArea) ? string.Empty : result.wPerformanceArea,
                        wSupplier = result.wSupplier,
                        wIsFullDay = result.wIsFullDay,
                        wHaveTicket = result.wHaveTicket,
                        wPerformanceDt = result.wPerformanceDt,
                        wSeqNo = result.wSeqNo,
                        wShowCatCode = result.wShowCatCode,
                        wStatus = result.wStatus,
                        wCrtDt = DateTime.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.Now
                    });
                SetShowDetailsRt rt = new SetShowDetailsRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = __repository.SetShowDetails(rt, ActionType.DELETE);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Delete", _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadTicketSettingData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetShow_MasterResult);
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetShow_MasterResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #region EditTikcetSettingCommand

        private ICommand _editTicketSetting;
        public ICommand editTicketSetting {
            get {
                if (_editTicketSetting == null) {
                    _editTicketSetting = new RelayCommand<object>((param) => EditTicketSetting(param));
                }
                return _editTicketSetting;
            }
        }

        private void EditTicketSetting(object pRecord) {
            GetShow_MasterResult _result = pRecord as GetShow_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SHOWTICKETDTL };
            CreatePopup(typeof(ShowTicketDtlView), "", _param, true, ActionType.UPDATE);
            LoadTicketSettingData();
        }
        #endregion

        #endregion

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadVenue();
                    LoadIsFullDay();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pName",
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryShowName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pVenue",
                            pControl = SearchControl.UcList1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = VenueLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryVenue,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStartDate",
                            pControl = SearchControl.Date,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryStartDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEndDate",
                            pControl = SearchControl.Date2,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryEndDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsFullDay",
                            pControl = SearchControl.UcList2,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsFullDayLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsFullDay,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pContent",
                            pControl = SearchControl.Text2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryShowContent
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStatus",
                            pControl = SearchControl.UcList3,
                            pVisibility = true,
                            pSeq = 7,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.txtQueryStatus,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList4,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 8,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });
                }
                return __spvm;
            }
        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadTicketSettingData();
                    }

                    break;
            }
        }

        #endregion

    }
}