
using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.OleDb;
using System.Linq;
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
                    //   _ExportSampleCommand = new RelayCommand(OnExcelReport);
                }
                return _ExportSampleCommand;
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


                    //部門
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 1,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptAll,
                        pUcList_ItemListName = Lang.global_txtDept,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    ////戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //修改類型
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.AgentGamblersOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_btnEdit + Lang.txtType
                    });

                    InitControl();

                }
                if (_spvm != null) {
                    //_spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                    //_spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;

                    //_spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                    //_spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

                    //_spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                    //_spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;


                    //_spvm.UcList3VM.PropertyChanged -= UcList3VM_PropertyChanged;
                    //_spvm.UcList3VM.PropertyChanged += UcList3VM_PropertyChanged;

                    //_spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
                    //_spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;

                    //_spvm.UcList5VM.PropertyChanged -= UcList5VM_PropertyChanged;
                    //_spvm.UcList5VM.PropertyChanged += UcList5VM_PropertyChanged;

                    //_spvm.PropertyChanged -= _spvm_PropertyChanged;
                    //_spvm.PropertyChanged += _spvm_PropertyChanged;
                }
                return _spvm;
            }

        }

        private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCheckBox1":
                    // LoadData();
                    break;
                default:
                    break;
            }
        }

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


        #endregion "getters and setters"


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTSYSIDENTIFYLST;
            SetDtlTitleName(Lang.txtAgentDtl);
            ModuleTitle = Lang.txtAgentDtl;

            base.Set_ViewModel();
        }


        public override void Preload() {
            base.Preload();

        }

        private void InitControl() {



            //if (_spvm.UcList4VM.ItemList != null) {
            //    _spvm.UcList4VM.ItemList.Clear();
            //}

            _spvm.Reset();


        }


        private void OnImportCommand() {
            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.
            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                try {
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
                        data.wAgentType_Org = (string)myReader["戶口原身份"].ToString();
                        data.wAgentType_New = (string)myReader["戶口新身份"].ToString();


                        ImportLst.Add(data);
                        _ExcelRow++;
                    }

                    conn.Close();

                    // GetMDAgentFollowMovementDtl_ImportAsync(ImportLst);

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
            }
        }

        private async void Import(List<AgentIdentifyUpdateModel> pList) {
            List<ProcessAgentTypeImportResult> _ProcessAgentTypeImportLst = new List<ProcessAgentTypeImportResult>();

            try {
                ProcessAgentTypeImportRt _rt = new ProcessAgentTypeImportRt() { pData = pList.ToArray(), pTryRun = "N", bMainCompNo = LoginInfo.wCompNo };
                ProcessAgentTypeImportRp _rp = await _repository.ProcessAgentTypeImportAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _ProcessAgentTypeImportLst = _rp.wLst.ToList();

                        if (_ProcessAgentTypeImportLst.Where(x => x.wIsUnique == "N" || x.wIsMatchAgentCode_Old == "N" || x.wIsMatchDBRecord == "N").Any()) {


                        }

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

            //MDAgentFollowMovementDtlAllList = new ObservableCollection<GetMDAgentFollowMovementDtlResult>();
            //MDAgentFollowMovementDtPageList = new DataList<GetMDAgentFollowMovementDtlResult>();

            //foreach (var item in _MDAgentFollowMovementDtlAllList_Import) {
            //    MDAgentFollowMovementDtlAllList.Add(new GetMDAgentFollowMovementDtlResult() {
            //        wIndex = item.wIndex
            //        , wFromTable = item.wFromTable
            //        , RowID = item.RowID
            //        , wAgentCode_Display = item.wAgentCode_Display
            //        , wAgentCName = item.wAgentCName
            //        , wTeamName_org = item.wTeamName_org
            //        , wUsrCName_org = item.wUsrCName_org
            //        , wIsMainInCharge_org = item.wIsMainInCharge_org
            //        , wAction = item.wAction
            //        , wTeamName = item.wTeamName
            //        , wUsrCName = item.wUsrCName
            //        , wIsMainInCharge = item.wIsMainInCharge
            //        , wAgentFollowMovementRid = item.wAgentFollowMovementRid
            //        , wAgentFollowDtlRid = item.wAgentFollowDtlRid
            //        , wAgentCodeIn = item.wAgentCodeIn
            //        , wTeamRid_org = item.wTeamRid_org
            //        , wUsrRid_org = item.wUsrRid_org
            //        , wTeamRid = item.wTeamRid
            //        , wUsrRid = item.wUsrRid
            //        , wCheckingStatus = item.wCheckingStatus
            //        , wCheckingRemark = item.wCheckingRemark
            //        , wUpdDt = item.wUpdDt
            //        , wUpdBy = item.wUpdBy
            //        , TeamMemberLst = __AllTeamMemberList.Where(s => s.wTeamRID == item.wTeamRid).ToList()
            //    });
            //    MDAgentFollowMovementDtPageList.Add(new GetMDAgentFollowMovementDtlResult() {
            //        wIndex = item.wIndex
            //         , wFromTable = item.wFromTable
            //         , RowID = item.RowID
            //         , wAgentCode_Display = item.wAgentCode_Display
            //         , wAgentCName = item.wAgentCName
            //         , wTeamName_org = item.wTeamName_org
            //         , wUsrCName_org = item.wUsrCName_org
            //         , wIsMainInCharge_org = item.wIsMainInCharge_org
            //         , wAction = item.wAction
            //         , wTeamName = item.wTeamName
            //         , wUsrCName = item.wUsrCName
            //         , wIsMainInCharge = item.wIsMainInCharge
            //         , wAgentFollowMovementRid = item.wAgentFollowMovementRid
            //         , wAgentFollowDtlRid = item.wAgentFollowDtlRid
            //         , wAgentCodeIn = item.wAgentCodeIn
            //         , wTeamRid_org = item.wTeamRid_org
            //         , wUsrRid_org = item.wUsrRid_org
            //         , wTeamRid = item.wTeamRid
            //         , wUsrRid = item.wUsrRid
            //         , wCheckingStatus = item.wCheckingStatus
            //         , wCheckingRemark = item.wCheckingRemark
            //         , wUpdDt = item.wUpdDt
            //         , wUpdBy = item.wUpdBy
            //         , TeamMemberLst = __AllTeamMemberList.Where(s => s.wTeamRID == item.wTeamRid).ToList()
            //    });


            //    ResetIndexOfPageList(true);
            //    SetControllEabledAndVisibility();
            //    LoadPagerFilterAndSetPageNum(true);
            //}
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        //LoadPagerFilter();
                    }
                    break;
            }
        }

    }

}

