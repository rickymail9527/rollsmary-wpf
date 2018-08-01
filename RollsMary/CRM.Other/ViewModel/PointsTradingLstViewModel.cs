using CRM.Other.OtherService;
using CRM.Other.Service;
using CRM.Other.View;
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
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Other.ViewModel {
    class PointsTradingLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _ucPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __searchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository __repository;
        private string __agentCodeIn = "";
        private string __statusKey = "";
        #endregion private properties


        public PointsTradingLstViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 999;
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += _ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGLST;
            ModuleTitle = "POINTSTRADINGLST";
            TitleName = Lang.typePOINTSTRADINGLST_Core;
            base.Set_ViewModel();
        }


        public override void Preload() {

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await LoadSearchPanelData();

            __statusKey = "INPROGRESS";
            __searchPanelVM.UcList1VM.SelectedValue = __statusKey;

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        private async Task LoadSearchPanelData() {
            try {

                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _tradingTypeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _tradingTypeLst = this.LoadTradingType());

                });

                StatusLst = _statusLst;
                TradingTypeLst = _tradingTypeLst;
                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        #region Command
        public override void Run_ResetCommand() {
            __searchPanelVM?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {


            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __searchPanelVM.GetSearchStr();
            SearchStr_Org = __searchPanelVM.GetSearchStr();
            __agentCodeIn = __searchPanelVM.UcAgentCodeVM.wAgentCodeIn;
            __statusKey = __searchPanelVM.UcList1VM.Key;
            __ucPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PointsTradingLst, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POINTSTRADINGLST };
            CreatePopup(typeof(PointsTradingDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                GetRptPointsTradingRt _rt = new GetRptPointsTradingRt() {
                    pAgentCodeIn = (__agentCodeIn == null) ? "" : __agentCodeIn,
                    pTradingStatus = __statusKey,
                    pTradingType = __searchPanelVM.UcList2VM?.Key,
                    pFromDateTime = (__searchPanelVM.UcDateTimePeriod2VM != null) ? __searchPanelVM.UcDateTimePeriod2VM.wFmDate : null,
                    pToDateTime = (__searchPanelVM.UcDateTimePeriod2VM != null) ? __searchPanelVM.UcDateTimePeriod2VM.wToDate : null,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageSize = __ucPagerVM.PageSize,
                    pPageNum = __ucPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp

                };
                var _rp = await Task.Factory.StartNew(() => __repository.GetRptPointsTrading(_rt));
                if (_rp.msg == "OK") {
                    if (_rp.pData == null || _rp.pData.Length == 0) {
                        throw new CustomException(Lang.global_msgNoRecord);
                    }
                    Open_Files(_rp.pData, FunctionCd, ExportFileType.EXCEL, 0);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        #endregion      

        #region GridCommand


        #endregion

        #region Edit Command

        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private async void EditData(object pRecord) {
            GetPointsTradingLstResult _rec = pRecord as GetPointsTradingLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.POINTSTRADINGLST, bRowID = (pRecord as GetPointsTradingLstResult).RowID };
            CreatePopup(typeof(PointsTradingDtlView), "", _param, true, _param.bActionType);

            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadData());
            this.LoadDataCallback(_rp);
            this.IsBusy = false;
        }

        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetPointsTradingLstResult> __pointsTradingLst;
        public ObservableCollection<GetPointsTradingLstResult> PointsTradingLst {
            get { return __pointsTradingLst; }
            set { Set(() => PointsTradingLst, ref __pointsTradingLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __tradingTypeLst;
        public ObservableCollection<Option> TradingTypeLst {
            get { return __tradingTypeLst; }
            set { Set(() => TradingTypeLst, ref __tradingTypeLst, value); }
        }

        #endregion

        #region Function       

        private GetPointsTradingLstRp LoadData() {
            GetPointsTradingLstRt _rt = new GetPointsTradingLstRt() {
                pAgentCodeIn = (__agentCodeIn == null) ? "" : __agentCodeIn,
                pTradingStatus = __statusKey,
                pTradingType = __searchPanelVM.UcList2VM?.Key,
                pFromDateTime = (__searchPanelVM.UcDateTimePeriod2VM != null) ? __searchPanelVM.UcDateTimePeriod2VM.wFmDate : null,
                pToDateTime = (__searchPanelVM.UcDateTimePeriod2VM != null) ? __searchPanelVM.UcDateTimePeriod2VM.wToDate : null,
                pLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pPageSize = __ucPagerVM.PageSize,
                pPageNum = __ucPagerVM.PageNum,
                bIp = LoginInfo.wCurrentIp

            };

            return __repository.GetPointsTradingLst(_rt);
        }

        private void LoadDataCallback(GetPointsTradingLstRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    GetPointsTradingLstResult[] _lst = _rp.wLst;
                    PointsTradingLst = new ObservableCollection<GetPointsTradingLstResult>(_lst);
                    __ucPagerVM.RecordCount = PointsTradingLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (__searchPanelVM != null) {
                        __searchPanelVM.ShowShortSearchPanel();
                    }
                } else {
                    __ucPagerVM.RecordCount = 0;
                    if (PointsTradingLst != null)
                        PointsTradingLst.Clear();

                    __ucPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private ObservableCollection<Option> LoadStatus() {

            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_STATUS"))
                    statusList.Add(new Option { Title = result.wTitle, Key = result.wCode });
            }
            return statusList;
        }

        private ObservableCollection<Option> LoadTradingType() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (var result in SysInfo.mCRMDBLookup.Where(item => item.wType == "POINTS_TRADING_TYPE")) {
                    _lst.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
            }
            return _lst;
        }

        #endregion

        #region UC
        //Search Panel Binding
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
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.AgentCode,
                    pUcList_ItemListName = Lang.txtAgentCode,
                    pVisibility = true,
                    pSeq = 1,
                    pParentPanel = ParentPanel.NormalPanel
                });
            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pControl = SearchControl.DateTimePeriod2,
                pSeq = 2,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pDatePeriod_txtDatePeriod = Lang.wCollectDt,
                pDatePeriod_IsShowDateShift = false,
                pDatePeriod_IsShowTime = false
            });
            _spvm.SearchPanelModel.Add(
            new SearchPanelModel {
                pControl = SearchControl.UcList2,
                pUcList_ItemListName = Lang.wTradingType,
                pVisibility = true,
                pSeq = 3,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = TradingTypeLst.ToList(),
                pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });
            _spvm.SearchPanelModel.Add(
            new SearchPanelModel {
                pControl = SearchControl.UcList1,
                pUcList_ItemListName = Lang.wStatus,
                pVisibility = true,
                pSeq = 4,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = __statusLst.ToList(),
                pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });
            return _spvm;
        }

        #endregion

        #region UcPagerVM
        private async void _ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;

                    if (SearchStr_Org != __searchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        var _rp = await Task.Factory.StartNew(() => this.LoadData());
                        this.LoadDataCallback(_rp);
                    }

                    this.IsBusy = false;

                    break;
            }
        }

        #endregion

    }
}
