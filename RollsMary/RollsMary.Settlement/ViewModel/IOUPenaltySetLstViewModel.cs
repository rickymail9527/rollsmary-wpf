using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class IOUPenaltySetLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null)
                _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUPenaltySetLstViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository;
        private string __actionType = string.Empty;
        //List for store selected item
        List<GetIOUPenaltySetListResult> __tempResultLst = new List<GetIOUPenaltySetListResult>();
        //Sample Item for checking checkbox can enable
        private GetIOUPenaltySetListResult __tempItem;
        #endregion

        public IOUPenaltySetLstViewModel(ISettlementRepository repository) {
            __repository = repository;
        }

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //地區
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        pCompIsShowComp = false,
                        pCompIsShowDropDownComp = false,
                        pCompIsShowCurrCode = true,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //股東組
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 2,
                        pText_Text = Lang.wIsShareGrp,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //股東
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 3,
                        pAgentCode_Text = Lang.global_txtAgentTypeShare,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //個別戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode2,
                        pVisibility = true,
                        pSeq = 4,
                        pAgentCode_Text = Lang.txtIndividualAgent,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = RollSource.Options_RollSource_IOUPenalty_All
                    });
                    _spvm.UcCompanyVM.IsShowCage = false;
                    _spvm.UcCompanyVM.IsCurrCodeEnabled = true;
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    //包括外團設定
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.CheckBox1,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCheckBox_Text = Lang.txtIncludeOutLineGrp,
                    });
                }

                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }


        private ObservableCollection<GetIOUPenaltySetListResult> _PenaltySetLst;
        public ObservableCollection<GetIOUPenaltySetListResult> PenaltySetLst { get { return _PenaltySetLst; } set { Set(() => PenaltySetLst, ref _PenaltySetLst, value); } }

        private GetIOUPenaltySetListResult _PenaltySet;
        public GetIOUPenaltySetListResult PenaltySet { get { return _PenaltySet; } set { Set(() => PenaltySet, ref _PenaltySet, value); } }

        #endregion

        #region ICommand

        private ICommand _UpdIOU_Day_RateCommand;
        public ICommand UpdIOU_Day_RateCommand {
            get {
                if (_UpdIOU_Day_RateCommand == null) {
                    _UpdIOU_Day_RateCommand = new RelayCommand(OnUpdIOU_Day_Rate);
                }
                return _UpdIOU_Day_RateCommand;
            }
        }

        private ICommand _EditDataCommand;
        public ICommand EditDataCommand {
            get {
                if (_EditDataCommand == null) {
                    _EditDataCommand = new RelayCommand<object>(OnEditData);
                }
                return _EditDataCommand;
            }
        }

        private ICommand _BulkEditDataCommand;
        public ICommand BulkEditDataCommand {
            get {
                if (_BulkEditDataCommand == null) {
                    _BulkEditDataCommand = new RelayCommand<object>(OnBulkEditData);
                }

                return _BulkEditDataCommand;
            }
        }

        private ICommand _MutiSelectItemCommand;
        public ICommand MutiSelectItemCommand {
            get {
                if (_MutiSelectItemCommand == null) {
                    _MutiSelectItemCommand = new RelayCommand<object>(OnMutiSelectItem);
                }

                return _MutiSelectItemCommand;
            }
        }

        private ICommand _UpdIOU_Day_Rate_ListCommand;
        public ICommand UpdIOU_Day_Rate_ListCommand {
            get {
                if (_UpdIOU_Day_Rate_ListCommand == null) {
                    _UpdIOU_Day_Rate_ListCommand = new RelayCommand<object>(OnUpdIOU_Day_Rate_List);
                }
                return _UpdIOU_Day_Rate_ListCommand;
            }
        }

        private RelayCommand<object> __exportCommand;
        public RelayCommand<object> ExportCommand {
            get {
                if (__exportCommand == null) {
                    __exportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
                }
                return __exportCommand;
            }
        }

        private RelayCommand<object> __exportSelectedCommand;
        public RelayCommand<object> ExportSelectedCommand {
            get {
                if (__exportSelectedCommand == null) {
                    __exportSelectedCommand = new RelayCommand<object>((pListView) => OnExportSelectedCommand(pListView));
                }
                return __exportSelectedCommand;
            }
        }

        #endregion

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IOUPENALTYSETLST;
            //@@ModuleTitle = "IOUPenaltySetLst";
            this.TitleName = Lang.typeIOUPENALTYSETLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {

            CreatePage(typeof(IOUPenaltySetDtlView).Module.Name, typeof(IOUPenaltySetDtlView).FullName, ViewModelCode.IOUPENALTYSETDTL, new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT }, ActionType.INSERT);

            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            ClearTempData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }

        public override bool Before_DelCommand() {
            if (__tempResultLst.Count() == 0) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.typeIOUPENALTYSETDTL_Core));

                return false;
            }

            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        private void ExcelReport() {
            //if (_spvm.UcDateTimePeriodVM.wFmDateTime == null || _spvm.UcDateTimePeriodVM.wToDateTime == null) {
            //    ShowMessage(DialogType.Information, Lang.msgRptNeedDate);
            //} else {
            string _pCompLocationGrp;
            if (_spvm.UcCompanyVM.SelectedLocation == null) {
                _pCompLocationGrp = LoginInfo.wCompLocationGrp;
            } else {
                _pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
            }
            string strExtend = string.Format("pReport={0}&pLineGrp={1}&pShareGrp={2}&pAgentCodeIn_Share={3}&pAgentCodeIn={4}&pCompLocationGrp={5}",
               "RIOUPENALTYSET", LoginInfo.wLineGrp, _spvm.wText1, _spvm.UcAgentCodeVM.wAgentCodeIn ?? "", _spvm.UcAgentCodeVM2.wAgentCodeIn ?? "", _pCompLocationGrp);
            Call_ExcelExport(strExtend, base.FunctionCd);
            //}
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (__actionType) {
                case "EditData":

                    CreatePage(typeof(IOUPenaltySetDtlView).Module.Name, typeof(IOUPenaltySetDtlView).FullName, ViewModelCode.IOUPENALTYSETDTL, pParam, ActionType.EDIT);

                    break;
                case "BulkEditData":

                    CreatePage(typeof(IOUPenaltySetDtlView).Module.Name, typeof(IOUPenaltySetDtlView).FullName, ViewModelCode.IOUPENALTYSETDTL, pParam, ActionType.EDIT);

                    break;
                case "UpdIOU_Day_Rate":

                    CreatePage(typeof(IOUPenaltySetUpdView).Module.Name, typeof(IOUPenaltySetUpdView).FullName, ViewModelCode.IOUPENALTYSETUPD, pParam, ActionType.INSERT);

                    break;
                case "UpdIOU_Day_RateList":

                    CreatePage(typeof(IOUPenaltySetUpdView).Module.Name, typeof(IOUPenaltySetUpdView).FullName, ViewModelCode.IOUPENALTYSETUPD, pParam, ActionType.EDIT);

                    break;

            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            //Run_Base_Command(CommandLst.SearchCommand);
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetIOUPenaltySetListResult>(pListView);
        //}



        #endregion public functions

        #region private functions

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                string _pCompLocationGrp;
                if (_spvm.UcCompanyVM.SelectedLocation == null) {
                    _pCompLocationGrp = LoginInfo.wCompLocationGrp;
                } else {
                    _pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                }
                GetIOUPenaltySetListRt _rt = new GetIOUPenaltySetListRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pShareGroup = _spvm.wText1,
                    pAgentCodeIn_Share = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pAgentCodeIn = _spvm.UcAgentCodeVM2.wAgentCodeIn ?? "",
                    pCompLocationGrp = _pCompLocationGrp,
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pRollSource = _spvm.UcList1VM.SelectedValue.ToString(),
                    pIncludeOutLineGrp = (_spvm.wCheckBox1 ?? "").FirstOrDefault(),
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };
                GetIOUPenaltySetListRp _u = await __repository.GetIOUPenaltySetList(_rt);
                if (_u.wRecordCount > 0) {
                    PenaltySetLst = new ObservableCollection<GetIOUPenaltySetListResult>(_u.wLst);
                    UcPagerVM.RecordCount = PenaltySetLst.FirstOrDefault().wCnt ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                    //Match selected record in temp selected list
                    if (__tempResultLst.Count > 0) {
                        foreach (var p in PenaltySetLst) {
                            p.wIsSelected = __tempResultLst.Any(t => t.RowID == p.RowID);
                        }
                        CheckCanSelect();
                    }
                } else {
                    if (PenaltySetLst != null) {
                        PenaltySetLst.Clear();
                    }

                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnEditData(object pData) {
            if (pData != null) {
                __actionType = "EditData";
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pData, bActionType = ActionType.EDIT });
            }
        }

        private void OnBulkEditData(object obj) {
            if (__tempResultLst.Count() > 0) {
                __actionType = "BulkEditData";
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = __tempResultLst, bActionType = ActionType.EDIT });
            }
        }

        private void OnUpdIOU_Day_Rate() {
            __actionType = "UpdIOU_Day_Rate";
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT });
        }

        private void OnUpdIOU_Day_Rate_List(object pData) {
            if (pData != null) {
                __actionType = "UpdIOU_Day_RateList";
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pData, bActionType = ActionType.EDIT });
            }
        }

        private void OnMutiSelectItem(object pData) {
            if (pData != null && pData.GetType() == typeof(GetIOUPenaltySetListResult)) {
                if (((GetIOUPenaltySetListResult)pData).wIsSelected) {
                    __tempResultLst.Add((GetIOUPenaltySetListResult)pData);

                    if (__tempResultLst.Count == 1) {
                        __tempItem = (GetIOUPenaltySetListResult)pData;
                        CheckCanSelect();
                    }
                } else {
                    __tempResultLst.RemoveAll(t => t.RowID == ((GetIOUPenaltySetListResult)pData).RowID);

                    if (__tempResultLst.Count == 0) {
                        __tempItem = null;
                        CheckCanSelect();
                    }
                }

            }
        }

        private void CheckCanSelect() {
            foreach (var p in PenaltySetLst) {
                if (__tempItem != null) {
                    if (p.wAgentCodeIn == __tempItem.wAgentCodeIn && p.wAgentCodeIn_Group == __tempItem.wAgentCodeIn_Group &&
                        p.wAgentCodeIn_Share == __tempItem.wAgentCodeIn_Share) {
                        p.wCanSelect = true;
                    } else {
                        p.wCanSelect = false;
                    }
                } else {
                    p.wCanSelect = true;
                }
            }
        }

        private void ClearTempData() {
            __tempResultLst.Clear();
            __tempItem = null;
        }

        private async void DeleteData() {
            char __pActionType = 'D';
            List<GetIOUPenaltySetListResult> dataLst = new List<GetIOUPenaltySetListResult>();
            dataLst.AddRange(__tempResultLst);
            SetIOUPenalyteSetRt _rt = new SetIOUPenalyteSetRt() { pDataLst = dataLst.ToArray(), bActionType = __pActionType, bMainCompNo = LoginInfo.wCompNo };
            string _u = await __repository.SetIOUPenalyteSet(_rt);
            if (_u == "OK") {
                __tempResultLst.Clear();
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
            }
        }

        private void OnExportCommand(object pListView) {
            Share.Helper.Report.ExportToExcel.ExportFromListView<GetIOUPenaltySetListResult>(pListView as ListView);
        }

        private void OnExportSelectedCommand(object pListView) {
            if (__tempResultLst.Count > 0) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetIOUPenaltySetListResult>(pListView as ListView, __tempResultLst);
            } else {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.typeIOUPENALTYSETDTL_Core));
            }

        }

        #endregion public functions
    }
}
