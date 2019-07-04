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
    public class HotelRoomNameSettingLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelRoomNameSettingLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IMasterRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private char? __statusKey;
        private string __codeKey;
        private string __hotelENameKey;
        private string __hotelNameKey;
        private string __nameKey;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetHotelRoom_MasterResult> __hotelRoomLst;
        public ObservableCollection<GetHotelRoom_MasterResult> HotelRoomLst {
            get { return __hotelRoomLst; }
            set { Set(() => HotelRoomLst, ref __hotelRoomLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        #region Custom Query
        private string __sortedCustomQueryColumn;
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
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

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }
        #endregion
        #endregion

        #region ICOMMAND
        private ICommand __editHotelRoomCommand;
        public ICommand EditHotelRoomCommand {
            get { return __editHotelRoomCommand ?? (__editHotelRoomCommand = new RelayCommand<GetHotelRoom_MasterResult>(EditHotelRoom)); }
        }

        private ICommand __removeHotelRoomCommand;
        public ICommand RemoveHotelRoomCommand {
            get { return __removeHotelRoomCommand ?? (__removeHotelRoomCommand = new RelayCommand<GetHotelRoom_MasterResult>(RemoveHotelRoom)); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelRoomNameSettingLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELROOMNAMESETTINGLST;
            ModuleTitle = "HOTELROOMNAMESETTINGLST";
            TitleName = Lang.typeHOTELROOMNAMESETTINGLST_Core;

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
            ModelBase _param = new ModelBase() { bData = HotelRoomLst, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELROOMNAMESETTINGDTL };
            CreatePopup(typeof(HotelRoomNameSettingDtlView), string.Empty, _param, true, ActionType.UPDATE);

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
            OnDeleteHotelRoom(pParam.bData as GetHotelRoom_MasterResult);
        }
        #endregion

        #region PROPERTY CHANGE EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _hotelLst = this.LoadHotel(),
                        () => _statusLst = this.LoadStatus());
                });

                StatusLst = _statusLst;
                HotelLst = _hotelLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadHotel() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

            try {
                var _rt = new GetHotelRt {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp,
                    bLangCd = LoginInfo.wUsrSysLang,
                };

                var _rp = __repository.GetHotel(_rt);

                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    _lst.AddRange(_rp.wLst.OrderBy(item => item.wHotelCode).Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() }));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

            return _lst;
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
            _lst.Insert(0, new Option() { Title = string.Empty, Key = " " });

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelRoomLst = new ObservableCollection<GetHotelRoom_MasterResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelRoomLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetHotelRoomRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetHotelRoomRt() {
                pHotelName = __hotelNameKey,
                pHotelEName = __hotelENameKey,
                pCode = __codeKey,
                pName = __nameKey,
                pStatus = __statusKey,
                pSort = SortedCustomQueryColumn,
                bPageNum = UcPagerVM.PageNum,
                bPageSize = UcPagerVM.PageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelRoom(_rt);
        }

        private GetHotelRoom_MasterResult[] LoadDataCallback(GetHotelRoomRp rp) {
            GetHotelRoom_MasterResult[] _lst = null;

            if (rp?.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    _lst = rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|txtHotelName_DESC|") == 0) {//wHotelName
                            _lst = _lst.OrderByDescending(s => s.wHotelName).ToArray();
                        } else if (_sort.IndexOf("|txtHotelName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wHotelName).ToArray();
                        } else if (_sort.IndexOf("|wEname_DESC|") == 0) {//wEname
                            _lst = _lst.OrderByDescending(s => s.wEname).ToArray();
                        } else if (_sort.IndexOf("|wEname|") == 0) {
                            _lst = _lst.OrderBy(s => s.wEname).ToArray();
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
                        } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                            _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|txtRoomNameCode_DESC|") == 0) {//wCode
                            _lst = _lst.OrderByDescending(s => s.wRoomCode).ToArray();
                        } else if (_sort.IndexOf("|txtRoomNameCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRoomCode).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
            }

            return _lst;
        }
        #endregion

        #region Function
        private async void EditHotelRoom(GetHotelRoom_MasterResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.HOTELROOMNAMESETTINGDTL
            };
            CreatePopup(typeof(HotelRoomNameSettingDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveHotelRoom(GetHotelRoom_MasterResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteHotelRoom(GetHotelRoom_MasterResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0) {
                    throw new ArgumentException(Lang.global_msgMissActionCode);
                } else {
                    this.IsBusy = true;

                    var _rt = new SetHotelRoomRt {
                        bActionType = 'D',
                        bNonceToken = Guid.NewGuid().ToString(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetHotelRoomResult {
                            RowID = result.RowID,
                            wUpdBy = _wUpdBy,
                            wStatus = 'T',
                            wCanExtBedType = result.wCanExtBedType,
                            wIsSunTrip = result.wIsSunTrip,
                            wIsMinibarFree = result.wIsMinibarFree,
                            wIsMinibarLock = result.wIsMinibarLock,
                            wIsSmoking = result.wIsSmoking,
                            wIsNoSmoking  = result.wIsNoSmoking
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotelRoom(_rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Delete", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        await this.LoadData();
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __hotelNameKey = null;
            __hotelENameKey = null;
            __codeKey = null;
            __nameKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __hotelNameKey = SearchPanelVM.wText1;
                __hotelENameKey = SearchPanelVM.wText2;
                __codeKey = SearchPanelVM.wText3;
                __nameKey = SearchPanelVM.wText4;
                __statusKey = char.Parse(SearchPanelVM.UcList2VM.Key);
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
                    pName = "pHotelName",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryHotelName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHotelEName",
                    pControl = SearchControl.Text2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRoomEname
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCode",
                    pControl = SearchControl.Text3,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRoomCode
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pName",
                    pControl = SearchControl.Text4,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRoomName
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pStatus",
                   pControl = SearchControl.UcList2,
                   pUcList_ItemListName = Lang.wStatus,
                   pVisibility = true,
                   pSeq = 6,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = StatusLst.ToList(),
                   pUcList_SelectionMode = SelectionMode.Single,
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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList3VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList3VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelRoom_MasterResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelRoom_MasterResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList3VM.ItemList != null) {
                foreach (var item in SearchPanelVM.UcList3VM.ItemList) {
                    item.PropertyChanged -= OnUcList3VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList3VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelRoom_MasterResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList3VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList3VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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