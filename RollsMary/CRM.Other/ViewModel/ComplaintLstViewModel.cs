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
    class ComplaintLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ComplaintLstViewModel>(TypeKey);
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

        public ComplaintLstViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPLAINTLST;
            ModuleTitle = "COMPLAINTLST";
            TitleName = Lang.typeCOMPLAINTLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);            

            Run_Base_Command(CommandLst.SearchCommand);
            // LoadData();

            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __refno = "";
            __agentCodeIn = "";
            __statusKey = "";
            __complaintStatusKey = "";
            __complainCompNoKey = "";
            __complainDeptCdKey = "";
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __refno = __spvm.wText1;
            __agentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;
            __complainCompNoKey = __spvm.UcList4VM.Key;
            __complainDeptCdKey = __spvm.UcList5VM.Key;
            __complaintStatusKey = __spvm.UcList2VM.Key;
            __statusKey = __spvm.UcList3VM.Key;
            __UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ComplaintLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.COMPLAINTLST };
            CreatePopup(typeof(ComplaintDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                var _rt = new GetRptComplaintRt {
                    pRefNo = __spvm.wText1,
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pFromDate = __spvm.UcDateTimePeriod2VM.wFmDate,
                    pToDate = __spvm.UcDateTimePeriod2VM.wToDate,
                    pComplaintStatus = __spvm.UcList2VM.Key,
                    pStatus = string.IsNullOrEmpty(__spvm.UcList3VM.Key) ? ' ' : Convert.ToChar(__spvm.UcList3VM.Key),
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Factory.StartNew(() => __repository.GetRptComplaint(_rt));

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
            GetComplaintLstResult _rec = pRecord as GetComplaintLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (pRecord as GetComplaintLstResult).RowID };
            CreatePopup(typeof(ComplaintDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetComplaintLstResult> __ComplaintLstData;
        public ObservableCollection<GetComplaintLstResult> ComplaintLstData {
            get { return __ComplaintLstData; }
            set { Set(() => ComplaintLstData, ref __ComplaintLstData, value); }
        }

        private ObservableCollection<Option> __CorpEventTypeLst;
        public ObservableCollection<Option> CorpEventTypeLst {
            get { return this.__CorpEventTypeLst; }
            set {
                Set(() => CorpEventTypeLst, ref __CorpEventTypeLst, value);
            }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<Option> __complaintstatusLst;
        public ObservableCollection<Option> ComplaintStatusLst {
            get { return this.__complaintstatusLst; }
            set {
                Set(() => ComplaintStatusLst, ref __complaintstatusLst, value);
            }
        }
        private ObservableCollection<Option> __ComplainCompNoLst;
        public ObservableCollection<Option> ComplainCompNoLst {
            get { return this.__ComplainCompNoLst; }
            set {
                Set(() => ComplainCompNoLst, ref __ComplainCompNoLst, value);
            }
        }
        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }
        #endregion

        #region Function
        private string __refno = "";
        private string __agentCodeIn = "";
        private string __statusKey = "";
        private string __complaintStatusKey = "";
        private string __complainCompNoKey = "";
        private string __complainDeptCdKey = "";

        private async void LoadData() {

            IsBusy = true;
            try {

                GetComplaintLstRt _rt = new GetComplaintLstRt() {
                    pRefNo = __refno ?? "",
                    pDateFrom = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null,
                    pDateTo = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null,
                    pAgentCodeIn = (__agentCodeIn == null) ? "" : __agentCodeIn,
                    pComplainCompNo = (__complainCompNoKey == null) ? "" : __complainCompNoKey,
                    pComplainDeptCd = (__complainDeptCdKey == null) ? "" : __complainDeptCdKey,
                    pComplaintStatus = (__complaintStatusKey == null) ? "" : __complaintStatusKey,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageSize = __UcPagerVM.PageSize,
                    pPageNum = __UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp
                };
                GetComplaintLstRp _u = await __repository.GetComplaintLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetComplaintLstResult[] _lst = _u.wLst;

                        _u.wLst.ToList().ForEach(fe => fe.wComplaintStatusName = ComplaintStatusLst.Where(v => v.Key == fe.wComplaintStatus).Select(s => s.Title).FirstOrDefault() ?? "");

                        //string _sort = __UcPagerVM.SortParam ?? "";


                        ComplaintLstData = new ObservableCollection<GetComplaintLstResult>(_lst);
                        __UcPagerVM.RecordCount = ComplaintLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (ComplaintLstData != null)
                            ComplaintLstData.Clear();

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
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadComplaintStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "OTHER_COMPLAINT";
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                ComplaintStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadCompany() {
            ObservableCollection<Option> strList = new ObservableCollection<Option>();
            strList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                    if (result.wCageCodeIn != null) {
                        if (LoginInfo.wUsrSysLang.ToLower().Equals("en-gb")) {
                            strList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            strList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                    }
            }
            ComplainCompNoLst = strList;

        }
        private void LoadDepartment() {
            ObservableCollection<Option> List = new ObservableCollection<Option>();
            List.Add(new Option { Title = string.Empty, Key = "" });
            List.AddRange(new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode));
            DepartmentLst = List;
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
                    LoadComplaintStatus();
                    LoadCompany();
                    LoadDepartment();

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 1,
                        pText_Text = Lang.txtNumber,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.AgentCode,
                          pUcList_ItemListName = Lang.txtAgentCode,
                          pVisibility = true,
                          pSeq = 3,
                          pParentPanel = ParentPanel.NormalPanel
                      });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList4,
                          pUcList_ItemListName = Lang.wComplainCompNo,
                          pVisibility = true,
                          pSeq = 4,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = ComplainCompNoLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList5,
                          pUcList_ItemListName = Lang.wComplainDeptCd,
                          pVisibility = true,
                          pSeq = 5,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = DepartmentLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList2,
                           pUcList_ItemListName = Lang.wComplaintStatus,
                           pVisibility = true,
                           pSeq = 6,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = __complaintstatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList3,
                         pUcList_ItemListName = Lang.wStatus,
                         pVisibility = true,
                         pSeq = 7,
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
