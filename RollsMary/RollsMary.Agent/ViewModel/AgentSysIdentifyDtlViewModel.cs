
using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.OleDb;
using System.Linq;
using System.Windows;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentSysIdentifyDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            if (_spvm != null) {
                _spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentSysIdentifyLstViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public AgentSysIdentifyDtlViewModel() {

            //_repository = pRepository;
        }



        #region "Command"

        private ICommand _ImportCommand;

        public ICommand ImportCommand {
            get {
                if (_ImportCommand == null) {
                    _ImportCommand = new RelayCommand(OnImportCommand);
                }
                return _ImportCommand;
            }
        }

        private ICommand _ExportSampleCommand;

        public ICommand ExportSampleCommand {
            get {
                if (_ExportSampleCommand == null) {
                    _ExportSampleCommand = new RelayCommand(OnExcelReport);
                }
                return _ExportSampleCommand;
            }
        }

        private ICommand _ClearFilterCommand;

        public ICommand ClearFilterCommand {
            get {
                if (_ClearFilterCommand == null) {
                    _ClearFilterCommand = new RelayCommand(OnClearFilter);
                }
                return _ClearFilterCommand;
            }
        }


        #endregion

        #region "getters and setters"
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();


                    ////部門
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel() {
                    //    pControl = SearchControl.UcList1,
                    //    pVisibility = true,
                    //    pSeq = 1,
                    //    pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptAll,
                    //    pUcList_ItemListName = Lang.global_txtDept,
                    //    pUcList_ShowType = UcListShowType.ComboBox,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});

                    ////戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //修改類型
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.AgentGamblersOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_btnEdit + Lang.txtType
                    });

                    InitControl();

                }
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                    _spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;

                    _spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;



                }
                return _spvm;
            }

        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //   LoadData();
            FilterPageList();
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            FilterPageList();
        }

        //private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wCheckBox1":
        //            // LoadData();
        //            break;
        //        default:
        //            break;
        //    }
        //}

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 100;
                    _UcPagerVM.PageNum = 1;
                    // _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private DataList<GetAgentTypeImportDtlResult> _GetAgentTypeImportDtlLst_ALL;
        public DataList<GetAgentTypeImportDtlResult> GetAgentTypeImportDtlLst_ALL {
            get {
                return _GetAgentTypeImportDtlLst_ALL;
            }
            set {
                Set(() => GetAgentTypeImportDtlLst_ALL, ref _GetAgentTypeImportDtlLst_ALL, value);
            }
        }



        private DataList<GetAgentTypeImportDtlResult> _GetAgentTypeImportDtlPageList;
        public DataList<GetAgentTypeImportDtlResult> GetAgentTypeImportDtlPageList {
            get {
                if (_GetAgentTypeImportDtlPageList != null) {
                    // _MDAgentFollowMovementDtPageList.ItemPropertyChanged -= _MDAgentFollowMovementDtPageList_ItemPropertyChanged;
                    // _MDAgentFollowMovementDtPageList.ItemPropertyChanged += _MDAgentFollowMovementDtPageList_ItemPropertyChanged;
                }
                return _GetAgentTypeImportDtlPageList;
            }
            set {
                Set(() => GetAgentTypeImportDtlPageList, ref _GetAgentTypeImportDtlPageList, value);
                //UcPagerVM.RecordCount = (_MDAgentFollowMovementDtPageList == null) ? 0 : _MDAgentFollowMovementDtPageList.Count();
                //UcPagerVM.PageNum = 1;
                //LoadPagerFilter();
            }
        }


        private DataList<GetAgentTypeImportDtlResult> _GetAgentTypeImportDtlPagePvList;

        public DataList<GetAgentTypeImportDtlResult> GetAgentTypeImportDtlPagePvList {
            get {
                if (_GetAgentTypeImportDtlPagePvList != null) {

                }
                return _GetAgentTypeImportDtlPagePvList;
            }
            set {
                Set(() => GetAgentTypeImportDtlPagePvList, ref _GetAgentTypeImportDtlPagePvList, value);
            }
        }

        private string _curBatchNo;
        public string curBatchNo {
            get { return _curBatchNo; }
            set { Set(() => curBatchNo, ref _curBatchNo, value); }
        }

        private Visibility _VisFunctionKey;
        public Visibility VisFunctionKey {
            get { return _VisFunctionKey; }
            set { Set(() => VisFunctionKey, ref _VisFunctionKey, value); }
        }

        private string _HideColumns = "";
        public string HideColumns { get { return _HideColumns; } set { Set(() => HideColumns, ref _HideColumns, value); } }
        #endregion "getters and setters"


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTSYSIDENTIFYDTL;
            // SetDtlTitleName(Lang.txtAgentDtl);
            //ModuleTitle = Lang.txtAgentDtl;

            base.Set_ViewModel();
        }


        public override void Preload() {

            if (ParamIn != null) {

                if (ParamIn.bActionType == ActionType.EDIT) {
                    GetAgentTypeImportListResult _rts = new GetAgentTypeImportListResult();
                    _rts = (GetAgentTypeImportListResult)ParamIn.bData;

                    curBatchNo = _rts.wBatchNo;

                    this.Set_CommandEnable(CommandLst.SaveCommand, false);
                    VisFunctionKey = Visibility.Collapsed;

                    HideColumns = "8,9,10,11";


                    LoadGetAgentTypeImportDtl();
                }// else {
                 //  this.Set_CommandEnable(CommandLst.SaveCommand, true);

                //}

            }

            base.Preload();

        }

        private void InitControl() {



            //if (_spvm.UcList4VM.ItemList != null) {
            //    _spvm.UcList4VM.ItemList.Clear();
            //}

            _spvm.Reset();


        }


        private void OnImportCommand() {
            IsBusy = true;

            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.
            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                try {
                    IsBusy = true;
                    string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
                    OleDbConnection conn = new OleDbConnection(strConn);
                    conn.Open();
                    string sheet1 = conn.GetSchema("Tables").Rows[0]["TABLE_NAME"].ToString();
                    OleDbCommand oconn = new OleDbCommand("select * from [" + sheet1 + "]", conn);

                    OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

                    List<AgentIdentifyUpdateModel> ImportLst = new List<AgentIdentifyUpdateModel>();
                    int _ExcelRow = 1;
                    while (myReader.Read()) {

                        AgentIdentifyUpdateModel data = new AgentIdentifyUpdateModel();
                        data.wAgentCodeIn = (string)myReader["wAgentCodeIn"].ToString();
                        data.wAgentCode_Old = (string)myReader["戶口編號"].ToString();
                        data.wCName = (string)myReader["戶口名稱"].ToString();
                        data.wAgentType_Org = Share.Global.OptionLst.AgentGamblersOptLst.Options.Where(x => x.Title == (string)myReader["戶口原身份"].ToString()).Select(x => x.Key).FirstOrDefault();
                        data.wAgentType_New = Share.Global.OptionLst.AgentGamblersOptLst.Options.Where(x => x.Title == (string)myReader["戶口新身份"].ToString()).Select(x => x.Key).FirstOrDefault();
                        data.wUpdBy = LoginInfo.wUserRid ?? 0;
                        data.wUpdDt = DateTime.Now;

                        ImportLst.Add(data);
                        _ExcelRow++;
                    }

                    conn.Close();

                    Import(ImportLst);

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private async void Import(List<AgentIdentifyUpdateModel> pList) {
            List<ProcessAgentTypeImportResult> _ProcessAgentTypeImportLst = new List<ProcessAgentTypeImportResult>();
            List<GetAgentTypeImportDtlResult> _dtlRst = new List<GetAgentTypeImportDtlResult>();
            try {
                ProcessAgentTypeImportRt _rt = new ProcessAgentTypeImportRt() { pData = pList.ToArray(), pTryRun = "Y", bMainCompNo = LoginInfo.wCompNo };
                ProcessAgentTypeImportRp _rp = await _repository.ProcessAgentTypeImportAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _ProcessAgentTypeImportLst = _rp.wLst.ToList();

                        foreach (var item in _rp.wLst) {
                            _dtlRst.Add(new GetAgentTypeImportDtlResult() {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wAgentCode_Old = item.wAgentCode_Old,
                                wAgentType_New = item.wAgentType_New,
                                wAgentType_Org = item.wAgentType_Org,
                                wBatchNo = item.wBatchNo,
                                wCName = item.wCName,
                                wUpdBy = item.wUpdBy ?? 0,
                                wUpdDt = item.wUpdDt ?? DateTime.Now,
                                wIsMatchAgentCode_Old = item.wIsMatchAgentCode_Old == "Y" ? "N" : "Y",
                                wIsMatchDBRecord = item.wIsMatchDBRecord == "Y" ? "N" : "Y",
                                wIsUnique = item.wIsUnique == "Y" ? "N" : "Y",
                                wIsValid = item.wIsValid,
                                wUsrCName = LoginInfo.wCName



                            });
                        }

                        this.GetAgentTypeImportDtlLst_ALL = new DataList<GetAgentTypeImportDtlResult>(_dtlRst);

                        this.GetAgentTypeImportDtlPageList = new DataList<GetAgentTypeImportDtlResult>(_dtlRst);

                        ResetIndexOfPageList(true);
                        LoadPagerFilterAndSetPageNum(true);

                    } else {
                        //if (_MDAgentFollowMovementDtlAllList_Import != null) {
                        //    _MDAgentFollowMovementDtlAllList_Import.Clear();
                        //}
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }


        }

        public override void Run_SaveCommand() {


            SaveAgentTypeImport();
            base.Run_SaveCommand();
        }

        private async void SaveAgentTypeImport() {

            if (GetAgentTypeImportDtlLst_ALL == null || GetAgentTypeImportDtlLst_ALL.Count <= 0) {
                return;
            }

            if (GetAgentTypeImportDtlLst_ALL.Where(x => x.wIsValid == "N").Any()) {

                ShowMessage(DialogType.Error, Lang.txtMsgPleaseUploadAgain);
                return;
            }

            try {

                List<AgentIdentifyUpdateModel> _List = new List<AgentIdentifyUpdateModel>();
                GetAgentTypeImportDtlLst_ALL.ToList().ForEach(q => _List.Add(q.CastWithPropertyNames<AgentIdentifyUpdateModel>()));

                ProcessAgentTypeImportRt _rt = new ProcessAgentTypeImportRt() { pData = _List.ToArray(), pTryRun = "N", bMainCompNo = LoginInfo.wCompNo };
                ProcessAgentTypeImportRp _rp = await _repository.ProcessAgentTypeImportAsync(_rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Confirm, Lang.Msg_SaveSuccess);
                    this.Set_CommandEnable(CommandLst.SaveCommand, false);
                    VisFunctionKey = Visibility.Collapsed;
                    HideColumns = "8,9,10,11";
                    if (_rp.wLst.Count() > 0)
                        curBatchNo = _rp.wLst.FirstOrDefault().wBatchNo;
                    LoadGetAgentTypeImportDtl();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }
        }



        private void LoadPagerFilter() {
            _GetAgentTypeImportDtlPagePvList = null;
            int _startIndex = (UcPagerVM.PageNum - 1) * UcPagerVM.PageSize;
            int _endIndex = (UcPagerVM.PageNum) * UcPagerVM.PageSize - 1;
            GetAgentTypeImportDtlPagePvList = new DataList<GetAgentTypeImportDtlResult>(GetAgentTypeImportDtlPageList.Where(s => s.wIndex_z >= _startIndex && s.wIndex_z <= _endIndex));
        }

        private void LoadPagerFilterAndSetPageNum(bool pIsNeedResetPageNum = false) {
            UcPagerVM.RecordCount = (GetAgentTypeImportDtlPageList == null) ? 0 : GetAgentTypeImportDtlPageList.Count();
            if (pIsNeedResetPageNum == true) {
                UcPagerVM.PageNum = 1;
            }

            LoadPagerFilter();
        }

        private void ResetIndexOfPageList(bool pIsNeedResetPageNum = false) {

            int _index = 0;
            if (GetAgentTypeImportDtlPageList != null && GetAgentTypeImportDtlPageList.Count > 0) {
                foreach (GetAgentTypeImportDtlResult item in GetAgentTypeImportDtlPageList) {
                    item.wIndex_z = _index;
                    _index = _index + 1;
                }
            }

            LoadPagerFilterAndSetPageNum(pIsNeedResetPageNum);

        }

        private async void LoadGetAgentTypeImportDtl() {
            try {
                IsBusy = true;
                GetAgentTypeImportDtlRt _rt = new GetAgentTypeImportDtlRt() { pBatchNo = curBatchNo, bPageSize = 999999, bPageNum = 1 };
                GetAgentTypeImportDtlRp _rp = await _repository.GetAgentTypeImportDtlAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetAgentTypeImportDtlLst_ALL = new DataList<GetAgentTypeImportDtlResult>(_rp.wLst);
                        GetAgentTypeImportDtlPageList = new DataList<GetAgentTypeImportDtlResult>(_rp.wLst);
                        //SetControllEabledAndVisibility();

                        ResetIndexOfPageList(true);
                    } else {
                        if (GetAgentTypeImportDtlLst_ALL != null) {
                            GetAgentTypeImportDtlLst_ALL.Clear();
                        }
                        if (GetAgentTypeImportDtlPageList != null) {
                            GetAgentTypeImportDtlPageList.Clear();
                        }
                    }
                    LoadPagerFilterAndSetPageNum(true);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }

        }


        private void FilterPageList() {

            try {
                string _wAgentCodeIn = "";
                string _AgentType = "";

                if (_spvm.UcList1VM.SelectedItem != null && _spvm.UcList1VM.SelectedItem.Key != "")
                    _AgentType = _spvm.UcList1VM.SelectedItem.Key;

                _wAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? "" : _spvm.UcAgentCodeVM.wAgentCodeIn;

                if (this.GetAgentTypeImportDtlLst_ALL != null || GetAgentTypeImportDtlLst_ALL.Count > 0) {
                    var _filterLst = this.GetAgentTypeImportDtlLst_ALL.Where(x => (x.wAgentCodeIn == _wAgentCodeIn || _wAgentCodeIn == "")
                                                                                            && (x.wAgentType_New == _AgentType || _AgentType == "")
                                                                                            );
                    GetAgentTypeImportDtlPageList = new DataList<GetAgentTypeImportDtlResult>(_filterLst);

                    ResetIndexOfPageList(true);
                    LoadPagerFilterAndSetPageNum(true);
                }
            } catch (Exception ex) {

            }
        }

        private void OnClearFilter() {
            _spvm.UcAgentCodeVM.wAgentCodeIn = null;
            _spvm.UcList1VM.SelectedItem = Share.Global.OptionLst.AgentGamblersOptLst.OptionsAll.FirstOrDefault();

            FilterPageList();
        }

        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}"
                                                , "ExAGENTTYPEIMPORTDTL_Template"
                                                );

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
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
            } finally {
                IsBusy = false;
            }
        }



        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadPagerFilter();
                    }
                    break;
            }
        }

    }

}

