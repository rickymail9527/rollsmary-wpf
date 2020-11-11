using CRM.Other.OtherService;
using CRM.Other.Service;
using CRM.Other.View;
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
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Other.ViewModel {
    class AdviceLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AdviceLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository __repository;
        #endregion private properties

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

        public AdviceLstViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADVICELST;
            ModuleTitle = "ADVICELST";
            TitleName = Lang.typeADVICELST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            __statusKey = "OPEN";
            __deptKey = LoginInfo.wDept;
            __spvm.UcList1VM.SelectedValue = __statusKey;
            __spvm.UcList2VM.SelectedValue = __deptKey;
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();

            base.Preload();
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
            __statusKey = __spvm.UcList1VM.Key;
            __typeKey = __spvm.UcList3VM.Key;
            __deptKey = __spvm.UcList2VM.Key;
            __UcPagerVM.PageNum = 1;
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = AdviceLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ADVICELST };
            CreatePopup(typeof(AdviceDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                var _rt = new GetRptAdviceRt {
                    pAdviceStatus = __spvm.UcList1VM.Key,
                    pDeptCd = __spvm.UcList2VM.Key,
                    pFromDate = __spvm.UcDateTimePeriod2VM.wFmDate,
                    pToDate = __spvm.UcDateTimePeriod2VM.wToDate,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Factory.StartNew(() => __repository.GetRptAdvice(_rt));

                if (_rp.msg == "OK") {
                    if (_rp.wData?.Length > 0) {
                        Open_Files(_rp.wData, FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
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
            GetAdviceLstResult _rec = pRecord as GetAdviceLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ADVICELST, bRowID = (pRecord as GetAdviceLstResult).RowID };
            CreatePopup(typeof(AdviceDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetAdviceLstResult> __AdviceLstData;
        public ObservableCollection<GetAdviceLstResult> AdviceLstData {
            get { return __AdviceLstData; }
            set { Set(() => AdviceLstData, ref __AdviceLstData, value); }
        }

        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref __DepartmentLst, value);
            }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<Option> __TypeLst;
        public ObservableCollection<Option> TypeLst {
            get { return this.__TypeLst; }
            set {
                Set(() => TypeLst, ref __TypeLst, value);
            }
        }
        #endregion

        #region Function
        private string __deptKey = "";
        private string __statusKey = "";
        private string __typeKey = "";

        private async void LoadData() {

            IsBusy = true;
            try {

                GetAdviceLstRt _rt = new GetAdviceLstRt() {

                    pAdviceStatus = __statusKey,
                    pType = __typeKey,
                    pDeptCd = __deptKey,
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pFromDate = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null,
                    pToDate = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageSize = __UcPagerVM.PageSize,
                    pPageNum = __UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp

                };
                GetAdviceLstRp _u = await __repository.GetAdviceLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetAdviceLstResult[] _lst = _u.wLst;
                        /*
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wTranDt_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wTranDt).ToArray();
                            } else if (_sort.IndexOf("|wRefNo_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRefNo).ToArray();
                            } else if (_sort.IndexOf("|wAgentCode_Display_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wAgentCode_Display).ToArray();
                            } else if (_sort.IndexOf("|wComplainantName_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wComplainantName).ToArray();
                            } else if (_sort.IndexOf("|wType_Desc|") == 0) { 
                                _lst = _lst.OrderBy(s => s.wType).ToArray();
                            } else if (_sort.IndexOf("|wChannel_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wChannel).ToArray();
                            } else if (_sort.IndexOf("|wComplaintContenl_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wContent).ToArray();
                            } else if (_sort.IndexOf("|wComplaintStatus_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wComplaintStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }

                        }
                        */

                        AdviceLstData = new ObservableCollection<GetAdviceLstResult>(_lst);
                        __UcPagerVM.RecordCount = AdviceLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (AdviceLstData != null)
                            AdviceLstData.Clear();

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
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "ADVICE_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadDepartment() {
            IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
                DepartmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadType() {
            try {

                ObservableCollection<Option> optList = new ObservableCollection<Option>();
                optList.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "ADVICE_TYPE").ToList())
                        optList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                TypeLst = optList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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

                    LoadDepartment();
                    LoadStatus();
                    LoadType();

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pUcList_ItemListName = Lang.wStatus,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = __statusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.UcList3,
                       pUcList_ItemListName = Lang.global_txtTypeCode,
                       pVisibility = true,
                       pSeq = 2,
                       pParentPanel = ParentPanel.NormalPanel,
                       pUcList_ItemList = __TypeLst.ToList(),
                       pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                       pUcList_ShowType = UcListShowType.ComboBox
                   });

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pUcList_ItemListName = Lang.wCollectDeptCd,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = __DepartmentLst.OrderBy(s => s.Key).ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wCollectDt,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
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
