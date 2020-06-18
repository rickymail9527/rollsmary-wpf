using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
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
    public class ServiceCounterLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;

        private string __hotel = string.Empty;
        private string __region = string.Empty;
        private string __name = string.Empty;
        private string __status = string.Empty;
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
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetServiceCounterLstResult> __serviceCounterLst;
        public ObservableCollection<GetServiceCounterLstResult> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetServiceCounterLstResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetServiceCounterLstResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public ServiceCounterLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SERVICECOUNTERLST;
            ModuleTitle = "SERVICECOUNTERLST";
            TitleName = Lang.typeSERVICECOUNTERLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bData = ServiceCounterLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.SERVICECOUNTERDTL
            };
            CreatePopup(typeof(ServiceCounterDtlView), string.Empty, _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            __hotel = SearchPanelVM.UcList1VM.Key;
            __region = SearchPanelVM.UcList2VM.Key;
            __name = SearchPanelVM.wText1;
            __status = SearchPanelVM.UcList3VM.Key;

            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteServiceCounter(pParam.bData as GetServiceCounterLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENT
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

        #region LOAD DATA
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _hotelLst = this.LoadHotelLst(null),
                        () => _regionLst = new ObservableCollection<Option>(LookupLst.Get("REGION").OrderBy(item => item.Title)),
                        () => _statusLst = LookupLst.Get("COMMON_STATUS"));
                });

                this.RegionLst = _regionLst;
                this.StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadHotelLst(string region) {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(CRM.Share.Global.OptionLst.HotelLst.GetHotelLst(false, region));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageSize, UcPagerVM.PageNum));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    ServiceCounterLst = new ObservableCollection<GetServiceCounterLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    ServiceCounterLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetServiceCounterLstRp LoadData(int pPageSize, int pPageNum) {
            var _rt = new GetServiceCounterLstRt() {
                pDefaultHotelCode = __hotel.IsNull(string.Empty),
                pRegion = __region.IsNull(string.Empty),
                pName = __name.IsNull(string.Empty),
                pStatus = __status.IsNull(" ")[0],
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetServiceCounterLst(_rt);
        }

        private GetServiceCounterLstResult[] LoadDataCallback(GetServiceCounterLstRp _rp) {
            var _lst = default(GetServiceCounterLstResult[]);

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp?.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wSmsRoomID_DESC|") == 0) {//wSmsRoomID
                            _lst = _lst.OrderByDescending(s => s.wSmsRoomID).ToArray();
                        } else if (_sort.IndexOf("|wSmsRoomID|") == 0) {
                            _lst = _lst.OrderBy(s => s.wSmsRoomID).ToArray();
                        } else if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                            _lst = _lst.OrderByDescending(s => s.wRollexCompNo).ToArray();
                        } else if (_sort.IndexOf("|wCName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRollexCompNo).ToArray();
                        } else if (_sort.IndexOf("|wRegion_DESC|") == 0) { //wRegion
                            _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                        } else if (_sort.IndexOf("|wRegion|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                        } else if (_sort.IndexOf("|wDefaultHotelCode_DESC|") == 0) { //wDefaultHotelCode
                            _lst = _lst.OrderByDescending(s => s.wDefaultHotelCode).ToArray();
                        } else if (_sort.IndexOf("|wDefaultHotelCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wDefaultHotelCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) { //wCurrCode
                            _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                            _lst = _lst.OrderByDescending(s => s.wRemark).ToArray();
                        } else if (_sort.IndexOf("|wRemark|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRemark).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                            _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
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

        #region PRIVATE FUNCTION
        private async void Edit(GetServiceCounterLstResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.SERVICECOUNTERDTL
            };
            CreatePopup(typeof(ServiceCounterDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetServiceCounterLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteServiceCounter(GetServiceCounterLstResult _result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetServiceCounterRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetServiceCounterResult {
                        RowID = _result.RowID,
                        wStatus = 'T',
                        wUpdBy = pUpdBy,
                    }
                };

                var _rp = await Task.Run(() => __repository.SetServiceCounter(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    //当服務櫃臺有更新，則要重新Load 服務櫃臺
                    CRM.Share.Global.OptionLst.ServiceCounterLst.Cleanup();

                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.wDefaultHotelCode,
                    pVisibility = true,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option> { },
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.wRegion,
                    pVisibility = true,
                    pSeq = 1,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RegionLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wName
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList3,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wStatus,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
            _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

            return _spvm;
        }

        private void UcList2VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelVM.UcList1VM.ItemList = this.LoadHotelLst(SearchPanelVM.UcList2VM.Key).ToList();
        }
        #endregion
    }
}