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
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class HotelSettingLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelSettingLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IMasterRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private char? __isBaseKey;
        private char? __statusKey;
        private string __codeKey;
        private string __currCodeKey;
        private string __districtCdKey;
        private string __eNameKey;
        private string __nameKey;
        private string __regionKey;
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
                    __ucPagerVM = new UcPagerViewModel() { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetHotel_MasterResult> __hotelLst;
        public ObservableCollection<GetHotel_MasterResult> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __isBaseLst;
        public ObservableCollection<Option> IsBaseLst {
            get { return __isBaseLst; }
            set { Set(() => IsBaseLst, ref __isBaseLst, value); }
        }

        #region Custom Query
        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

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

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion
        #endregion

        #region ICOMMAND
        private ICommand __editHotelCommand;
        public ICommand EditHotelCommand {
            get { return __editHotelCommand ?? (__editHotelCommand = new RelayCommand<GetHotel_MasterResult>(EditHotel)); }
        }

        private ICommand __removeHotelCommand;
        public ICommand RemoveHotelCommand {
            get { return __removeHotelCommand ?? (__removeHotelCommand = new RelayCommand<GetHotel_MasterResult>(RemoveHotel)); }
        }
        #endregion

        #region CONTRUCTOR
        public HotelSettingLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELSETTINGLST;
            ModuleTitle = "HOTELSETTINGLST";
            TitleName = Lang.typeHOTELSETTINGLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.SearchStr = null;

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

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() {
                bData = HotelLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.HOTELSETTINGDTL
            };
            CreatePopup(typeof(HotelSettingDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            this.ResetCustomQuery();

            // 如果ResetCustomQuery已經搜索過一次，就不再進行搜索
            if (!this.__isResetSearchDone)
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteHotel(pParam.bData as GetHotel_MasterResult);
        }
        #endregion

        #region PROPERTY CHANGE EVENTS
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
        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _isBaseLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = this.LoadStatus(),
                        () => _regionLst = this.LoadRegion(),
                        () => _isBaseLst = this.LoadIsBase()
                        );
                });

                StatusLst = _statusLst;
                RegionLst = _regionLst;
                IsBaseLst = _isBaseLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
            _lst.Insert(0, new Option() { Title = string.Empty, Key = " " });

            return _lst;
        }

        private ObservableCollection<Option> LoadRegion() {
            return Helper.Utils.GetLookupList("REGION", true, "", true);
        }

        private ObservableCollection<Option> LoadIsBase() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            _lst.AddRange(CRMYesNoOptionLst.Options);

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelLst = new ObservableCollection<GetHotel_MasterResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetHotelRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetHotelRt() {
                pName = __nameKey,
                pEName = __eNameKey,
                pRegion = __regionKey,
                pDistrictCd = __districtCdKey,
                pIsBase = __isBaseKey,
                pCode = __codeKey,
                pCurrCode = __currCodeKey,
                pStatus = __statusKey,
                pSort = SortedCustomQueryColumn,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotel(_rt);
        }

        private GetHotel_MasterResult[] LoadDataCallback(GetHotelRp _rp) {
            GetHotel_MasterResult[] _lst = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                            _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wHasAllotment_DESC|") == 0) { //wHasAllotment
                            _lst = _lst.OrderByDescending(s => s.wIsBase).ToArray();
                        } else if (_sort.IndexOf("|wHasAllotment|") == 0) {
                            _lst = _lst.OrderBy(s => s.wIsBase).ToArray();
                        } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                            _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wJname_DESC|") == 0) {//wJname
                            _lst = _lst.OrderByDescending(s => s.wJname).ToArray();
                        } else if (_sort.IndexOf("|wJname|") == 0) {
                            _lst = _lst.OrderBy(s => s.wJname).ToArray();
                        } else if (_sort.IndexOf("|wThname_DESC|") == 0) {//wThname
                            _lst = _lst.OrderByDescending(s => s.wThname).ToArray();
                        } else if (_sort.IndexOf("|wThname|") == 0) {
                            _lst = _lst.OrderBy(s => s.wThname).ToArray();
                        } else if (_sort.IndexOf("|wKname_DESC|") == 0) {//wKname
                            _lst = _lst.OrderByDescending(s => s.wKname).ToArray();
                        } else if (_sort.IndexOf("|wKname|") == 0) {
                            _lst = _lst.OrderBy(s => s.wKname).ToArray();
                        } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) {//wCurrency
                            _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrency|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                            _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                            _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCreateDate
                            _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region Function
        private async void EditHotel(GetHotel_MasterResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.HOTELSETTINGDTL
            };
            CreatePopup(typeof(HotelSettingDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }


        private void RemoveHotel(GetHotel_MasterResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteHotel(GetHotel_MasterResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0) {
                    throw new ArgumentException(Lang.global_msgMissActionCode);
                } else {
                    this.IsBusy = true;

                    var _rt = new SetHotelRt {
                        bActionType = 'D',
                        bNonceToken = Guid.NewGuid().ToString(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetHotelResult {
                            RowID = result.RowID,
                            wUpdBy = _wUpdBy,
                            wStatus = 'T',
                            wIsBase = '0',
                            wHasWIFI = result.wHasWIFI,
                            wNeedEntrancePaper = result.wNeedEntrancePaper,
                            wNeedPassengerName = result.wNeedPassengerName,
                            wNeedPassengerID = result.wNeedPassengerID,
                            wNeedPassengerBirthday = result.wNeedPassengerBirthday,
                            wNeedUploadID = result.wNeedUploadID,
                            wIsSunTrip = result.wIsSunTrip
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotel(_rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel", ActionType.DELETE.ToString(), _rp.msg));
                    } else {
                        CRM.Share.Global.OptionLst.HotelLst.Clear();//酒店設定有更改就要清空HotelLst,以便從新Load數據

                        await this.LoadData();
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __isBaseKey = null;
            __statusKey = null;
            __codeKey = null;
            __currCodeKey = null;
            __districtCdKey = null;
            __eNameKey = null;
            __nameKey = null;
            __regionKey = null;

            if (!pIsInit) {
                __nameKey = SearchPanelVM.wText1;
                __eNameKey = SearchPanelVM.wText2;
                __regionKey = SearchPanelVM.UcList1VM.Key;

                if (SearchPanelVM.UcList2VM.Key == "Y")
                    __isBaseKey = '1';
                else if (SearchPanelVM.UcList2VM.Key == "N")
                    __isBaseKey = '0';

                __codeKey = SearchPanelVM.wText3;
                __statusKey = char.Parse(SearchPanelVM.UcList3VM.Key);
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pName",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryDisplayName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEName",
                    pControl = SearchControl.Text2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryEName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRegion",
                    pControl = SearchControl.UcList1,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RegionLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryLocation,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsBase",
                    pControl = SearchControl.UcList2,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsBaseLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsBase,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCode",
                    pControl = SearchControl.Text3,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryHotelCode
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStatus",
                    pControl = SearchControl.UcList3,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_ItemListName = Lang.wStatus,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList4,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 7,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            return _spvm;
        }
        #endregion

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList4VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList4VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotel_MasterResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void ResetCustomQuery() {
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotel_MasterResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList4VM.ItemList != null) {
                foreach (var item in SearchPanelVM.UcList4VM.ItemList) {
                    item.PropertyChanged -= OnUcList4VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList4VMItemPropertyChanged;
                }
            }
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotel_MasterResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();

                if (!this.__isResetSearchDone)
                    Run_Base_Command(CommandLst.SearchCommand);

                this.__isResetSearchDone = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var _spvm = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _spvm.SelectedItem == null)
                return;

            _spvm.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _spvm.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion
    }
}