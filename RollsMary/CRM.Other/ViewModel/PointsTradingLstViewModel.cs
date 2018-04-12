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
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository __repository;
        #endregion private properties


        public PointsTradingLstViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGLST;
            ModuleTitle = "POINTSTRADINGLST";
            TitleName = Lang.typePOINTSTRADINGLST_Core;
            base.Set_ViewModel();
        }


        public override void Preload() {

            __statusKey = "INPROGRESS";
            __spvm.UcList1VM.SelectedValue = __statusKey;
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }


        #region Command
        public override void Run_ResetCommand() {
            __spvm?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {


            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __agentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;
            __statusKey = __spvm.UcList1VM.Key;
            __UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PointsTradingLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POINTSTRADINGLST };
            CreatePopup(typeof(PointsTradingDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                GetRptPointsTradingRt _rt = new GetRptPointsTradingRt() {
                    pAgentCodeIn = (__agentCodeIn == null) ? "" : __agentCodeIn,
                    pTradingStatus = __statusKey,
                    pFromDateTime = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null,
                    pToDateTime = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageSize = __UcPagerVM.PageSize,
                    pPageNum = __UcPagerVM.PageNum,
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

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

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

        private void EditData(object pRecord) {
            GetPointsTradingLstResult _rec = pRecord as GetPointsTradingLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.POINTSTRADINGLST, bRowID = (pRecord as GetPointsTradingLstResult).RowID };
            CreatePopup(typeof(PointsTradingDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetPointsTradingLstResult> __PointsTradingLstData;
        public ObservableCollection<GetPointsTradingLstResult> PointsTradingLstData {
            get { return __PointsTradingLstData; }
            set { Set(() => PointsTradingLstData, ref __PointsTradingLstData, value); }
        }

        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref __DepartmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }


        #endregion

        #region Function

        private string __agentCodeIn = "";
        private string __statusKey = "";

        private async void LoadData() {

            IsBusy = true;
            try {
                GetPointsTradingLstRt _rt = new GetPointsTradingLstRt() {
                    pAgentCodeIn = (__agentCodeIn == null) ? "" : __agentCodeIn,
                    pTradingStatus = __statusKey,
                    pFromDateTime = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null,
                    pToDateTime = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageSize = __UcPagerVM.PageSize,
                    pPageNum = __UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp

                };
                GetPointsTradingLstRp _u = await __repository.GetPointsTradingLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetPointsTradingLstResult[] _lst = _u.wLst;


                        PointsTradingLstData = new ObservableCollection<GetPointsTradingLstResult>(_lst);
                        __UcPagerVM.RecordCount = PointsTradingLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (PointsTradingLstData != null)
                            PointsTradingLstData.Clear();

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
                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        #region UC
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pUcList_ItemListName = Lang.txtAgentCode,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wCollectDt,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });
                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pUcList_ItemListName = Lang.wStatus,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = __statusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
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
                        LoadData();
                    }

                    break;
            }
        }

        #endregion

    }
}
