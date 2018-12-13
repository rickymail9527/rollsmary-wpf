using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class MDAgentFollowMovementDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.UcList3VM.PropertyChanged -= UcList3VM_PropertyChanged;
                _spvm.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAgentFollowMovementDtlViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public MDAgentFollowMovementDtlViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;

        }

        #region "getters and setters"

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    ////戶口
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel() {
                    //    pControl = SearchControl.AgentCode,
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});
                    ////記錄
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.UcList1,
                    //    pSeq = 2,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pUcList_ItemList = Share.Global.OptionLst.MDAgentFollowRecordTypeOptLst.Options,
                    //    pUcList_ItemListName = Lang.txtMDRecord
                    //});

                    //修改類型
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.MDAgentFollowEditTypeOptLst.Options,
                        pUcList_ItemListName = Lang.global_btnEdit + Lang.txtType
                    });
                    ////未有跟進
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel() {
                    //    pControl = SearchControl.CheckBox1,
                    //    pSeq = 4,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pCheckBox_Text = Lang.txtMDNoFollow
                    //});

                    //部門
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList5,
                        pVisibility = true,
                        pSeq = 1,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptAll,
                        pUcList_ItemListName = Lang.global_txtDept,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //組別
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList3,
                        pVisibility = true,
                        pSeq = 2,
                        pUcList_ItemList = new List<Option>(),
                        //pUcList_ItemList = LoadTeamOptionList(2),
                        pUcList_ItemListName = Lang.txtTeam,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //員工
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList4,
                        pVisibility = true,
                        pSeq = 3,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.global_txtTeamMember,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    InitControl();

                }
                if (_spvm != null) {
                    //_spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                    //_spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;

                    //_spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                    //_spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

                    _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;


                    _spvm.UcList3VM.PropertyChanged -= UcList3VM_PropertyChanged;
                    _spvm.UcList3VM.PropertyChanged += UcList3VM_PropertyChanged;

                    _spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
                    _spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;

                    _spvm.UcList5VM.PropertyChanged -= UcList5VM_PropertyChanged;
                    _spvm.UcList5VM.PropertyChanged += UcList5VM_PropertyChanged;

                    //_spvm.PropertyChanged -= _spvm_PropertyChanged;
                    //_spvm.PropertyChanged += _spvm_PropertyChanged;
                }
                return _spvm;
            }

        }

        private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCheckBox1":
                    LoadData();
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
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private Visibility _VisApproveStatus;
        public Visibility VisApproveStatus {
            get { return _VisApproveStatus; }
            set { Set(() => VisApproveStatus, ref _VisApproveStatus, value); }
        }

        private Visibility _ViscbStatus;
        public Visibility ViscbStatus {
            get { return _ViscbStatus; }
            set { Set(() => ViscbStatus, ref _ViscbStatus, value); }
        }

        private Visibility _VistxtComplete;
        public Visibility VistxtComplete {
            get { return _VistxtComplete; }
            set { Set(() => VistxtComplete, ref _VistxtComplete, value); }
        }

        private bool _IsApproveStatusEnabled;
        public bool IsApproveStatusEnabled {
            get { return _IsApproveStatusEnabled; }
            set { Set(() => IsApproveStatusEnabled, ref _IsApproveStatusEnabled, value); }
        }

        private bool _IsStatusEnabled;
        public bool IsStatusEnabled {
            get { return _IsStatusEnabled; }
            set { Set(() => IsStatusEnabled, ref _IsStatusEnabled, value); }
        }

        private bool _IsPageLstEnabled;
        public bool IsPageLstEnabled {
            get { return _IsPageLstEnabled; }
            set { Set(() => IsPageLstEnabled, ref _IsPageLstEnabled, value); }
        }

        private bool _IsSaveEnabled;
        public bool IsSaveEnabled {
            get { return _IsSaveEnabled; }
            set { Set(() => IsSaveEnabled, ref _IsSaveEnabled, value); }
        }

        private Visibility _VisFunctionKey;
        public Visibility VisFunctionKey {
            get { return _VisFunctionKey; }
            set { Set(() => VisFunctionKey, ref _VisFunctionKey, value); }
        }

        //private List<GetMDAgentFollowMovementDtl_ImportResult> _MDAgentFollowMovementDtlAllList_Import = new List<GetMDAgentFollowMovementDtl_ImportResult>();
        private List<GetMDAgentFollowMovementDtl_ImportV2Result> _MDAgentFollowMovementDtlAllList_Import = new List<GetMDAgentFollowMovementDtl_ImportV2Result>();


        private ObservableCollection<GetMDAgentFollowMovementDtlResult> _MDAgentFollowMovementDtlAllList;
        public ObservableCollection<GetMDAgentFollowMovementDtlResult> MDAgentFollowMovementDtlAllList {
            get {
                return _MDAgentFollowMovementDtlAllList;
            }
            set {
                Set(() => MDAgentFollowMovementDtlAllList, ref _MDAgentFollowMovementDtlAllList, value);
            }
        }


        private List<GetTeamMemberList_MarketingResult> __AllTeamMemberList = new List<GetTeamMemberList_MarketingResult>();

        private DataList<GetMDAgentFollowMovementDtlResult> _MDAgentFollowMovementDtPageList;
        public DataList<GetMDAgentFollowMovementDtlResult> MDAgentFollowMovementDtPageList {
            get {
                if (_MDAgentFollowMovementDtPageList != null) {
                    // _MDAgentFollowMovementDtPageList.ItemPropertyChanged -= _MDAgentFollowMovementDtPageList_ItemPropertyChanged;
                    // _MDAgentFollowMovementDtPageList.ItemPropertyChanged += _MDAgentFollowMovementDtPageList_ItemPropertyChanged;
                }
                return _MDAgentFollowMovementDtPageList;
            }
            set {
                Set(() => MDAgentFollowMovementDtPageList, ref _MDAgentFollowMovementDtPageList, value);
                //UcPagerVM.RecordCount = (_MDAgentFollowMovementDtPageList == null) ? 0 : _MDAgentFollowMovementDtPageList.Count();
                //UcPagerVM.PageNum = 1;
                //LoadPagerFilter();
            }
        }




        private DataList<GetMDAgentFollowMovementDtlResult> _MDAgentFollowMovementDtPagePvList;

        public DataList<GetMDAgentFollowMovementDtlResult> MDAgentFollowMovementDtPagePvList {
            get {
                if (_MDAgentFollowMovementDtPagePvList != null) {
                    _MDAgentFollowMovementDtPagePvList.ItemPropertyChanged -= _MDAgentFollowMovementDtPageList_ItemPropertyChanged;
                    _MDAgentFollowMovementDtPagePvList.ItemPropertyChanged += _MDAgentFollowMovementDtPageList_ItemPropertyChanged;
                }
                return _MDAgentFollowMovementDtPagePvList;
            }
            set {
                Set(() => MDAgentFollowMovementDtPagePvList, ref _MDAgentFollowMovementDtPagePvList, value);
            }
        }


        private ObservableCollection<GetTeamList_MarketingResult> _TeamLst;
        public ObservableCollection<GetTeamList_MarketingResult> TeamLst {
            get {
                return _TeamLst;
            }
            set {
                Set(() => TeamLst, ref _TeamLst, value);
            }
        }

        private List<GetTeamMemberList_MarketingResult> _TeamMemberLst;
        public List<GetTeamMemberList_MarketingResult> TeamMemberLst {
            get { return _TeamMemberLst; }
            set { Set(() => TeamMemberLst, ref _TeamMemberLst, value); }
        }


        private GetMDAgentFollowMovement_ByRowIDResult _MDAgentFollowMovementData;
        public GetMDAgentFollowMovement_ByRowIDResult MDAgentFollowMovementData {
            get {
                return _MDAgentFollowMovementData;
            }
            set {
                Set(() => MDAgentFollowMovementData, ref _MDAgentFollowMovementData, value);
            }
        }

        private long _AgentFollowMovementRid;
        public long AgentFollowMovementRid {
            get { return _AgentFollowMovementRid; }
            set { Set(() => AgentFollowMovementRid, ref _AgentFollowMovementRid, value); }
        }

        #endregion "getters and setters"

        #region "Command"
        private ICommand _AddGrid;
        public ICommand AddGrid {
            get {
                if (_AddGrid == null) {
                    _AddGrid = new RelayCommand<object>((param) => AddData(param));
                }
                return _AddGrid;
            }
        }

        private ICommand _DeleteGrid;
        public ICommand DeleteGrid {
            get {
                if (_DeleteGrid == null) {
                    _DeleteGrid = new RelayCommand<object>((param) => DeleteData(param));
                }
                return _DeleteGrid;
            }
        }

        private ICommand _StatusChangedCommand;
        public ICommand StatusChangedCommand {
            get {
                if (_StatusChangedCommand == null) {
                    _StatusChangedCommand = new RelayCommand<object>((param) => OnStatusChangedCommand(param));
                }
                return _StatusChangedCommand;
            }
        }

        private ICommand _PageDataSelectionChangedCommand;
        public ICommand PageDataSelectionChangedCommand {
            get {
                if (_PageDataSelectionChangedCommand == null) {
                    _PageDataSelectionChangedCommand = new RelayCommand<object>((param) => OnPageDataSelectionChangedCommand(param));
                }
                return _PageDataSelectionChangedCommand;
            }
        }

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



        #endregion "Command"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDAGENTFOLLOWMOVEMENTDTL;
            TitleName = Lang.typeMDAGENTFOLLOWMOVEMENTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                AgentFollowMovementRid = ParamIn.bRowID;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    MDAgentFollowMovementData = new GetMDAgentFollowMovement_ByRowIDResult() {
                        RowID = 0,
                        wStatus = 'P',
                        wApproveStatus = 'S',
                        wCreateBy = LoginInfo.wUserRid ?? 0,
                        wCreateDate = DateTime.Now

                    };
                    VisApproveStatus = Visibility.Collapsed;
                    VistxtComplete = Visibility.Collapsed;

                    IsStatusEnabled = true;


                } else {
                    this.Set_CommandEnable(CommandLst.SaveCommand, false);
                    VisFunctionKey = Visibility.Collapsed;
                    LoadMDAgentFollowMovementData();

                }

                LoadTeamList();
                LoadTeamMemberListAndMovementDtlAsync();

            }

            base.Preload();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            InitControl();
            //Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            if (!(_MDAgentFollowMovementDtlAllList_Import != null && _MDAgentFollowMovementDtlAllList_Import.Count() > 0)) {
                ShowMessage(DialogType.Error, "請先匯入數據");
                return false;
            }

            if (_MDAgentFollowMovementDtlAllList_Import.Where(q => q.wCheckingStatus == "N").Count() > 0) {
                ShowMessage(DialogType.Error, "數據有問題,請修正後重新匯入");
                return false;
            }


            if (MDAgentFollowMovementData.wStatus == '\0') {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                return false;
            }

            //if (MDAgentFollowMovementDtlAllList.Where(r => r.wIsCommOrg == r.wIsCommNew).Count() > 0) {
            //    ShowMessage(DialogType.Information, Lang.global_msgInfoSameIsComm);
            //    return false;
            //}

            if (MDAgentFollowMovementDtlAllList != null && MDAgentFollowMovementDtlAllList.Where(r => r.wTeamRid > 0 && (r.wUsrRid == null || r.wUsrRid <= 0 || r.wIsMainInCharge == null || r.wIsMainInCharge == '\0')).Count() > 0) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing);
                return false;
            }

            if (MDAgentFollowMovementDtlAllList != null && MDAgentFollowMovementDtlAllList.Count() > 0 && !CheckSameData()) {
                return false;
            }

            if (!IsSaveEnabled) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoCannotSaveWithStatusOfStopOrComplete);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            //  SaveMDAgentFollowMovement();
            SaveMDAgentFollowMovementDtl();
            base.Run_SaveCommand();
        }
        #endregion "public function"

        #region "private function"
        private void InitControl() {



            if (_spvm.UcList4VM.ItemList != null) {
                _spvm.UcList4VM.ItemList.Clear();
            }

            _spvm.Reset();


        }

        private void UcList5VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && _spvm.UcList5VM != null && _spvm.UcList5VM.SelectedItem != null) {
                        long _rowID = 0;
                        long.TryParse(_spvm.UcList5VM.SelectedItem.Key, out _rowID);
                        _spvm.UcList3VM.ItemList = LoadTeamOptionList(_rowID);
                    }
                    break;
                default:
                    break;
            }


        }

        private void UcList3VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && _spvm.UcList3VM != null && _spvm.UcList3VM.SelectedItem != null) {
                        long _rowID = 0;
                        long.TryParse(_spvm.UcList3VM.SelectedItem.Key, out _rowID);
                        _spvm.UcList4VM.ItemList = LoadTeamMemberOptionList(_rowID);

                        FilterPageList();
                    }
                    break;
                default:
                    break;
            }


        }

        private void UcList4VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //   LoadData();
            FilterPageList();
        }

        private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //LoadData();
            FilterPageList();
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            LoadData();
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            LoadData();
        }

        private void LoadData() {
            // SaveBeforeLoadData();
            LoadMDAgentFollowMovementDtlPageListData();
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

        private void LoadPagerFilter() {
            MDAgentFollowMovementDtPagePvList = null;
            int _startIndex = (UcPagerVM.PageNum - 1) * UcPagerVM.PageSize;
            int _endIndex = (UcPagerVM.PageNum) * UcPagerVM.PageSize - 1;
            MDAgentFollowMovementDtPagePvList = new DataList<GetMDAgentFollowMovementDtlResult>(MDAgentFollowMovementDtPageList.Where(s => s.wIndex_z >= _startIndex && s.wIndex_z <= _endIndex));
        }

        private void AddData(object param) {

            if (param != null && param is GetMDAgentFollowMovementDtlResult) {
                GetMDAgentFollowMovementDtlResult _pModle = (GetMDAgentFollowMovementDtlResult)param;
                int _curIndex = _pModle.wIndex;
                int _curIndex_z = _pModle.wIndex_z;

                GetMDAgentFollowMovementDtlResult _m = new GetMDAgentFollowMovementDtlResult() {
                    wIndex = 0,
                    wIndex_z = _curIndex_z + 1,
                    RowID = _pModle.RowID,
                    wAction = 'I',
                    wAgentCName = _pModle.wAgentCName,
                    wAgentCodeIn = _pModle.wAgentCodeIn,
                    wAgentCode_Display = _pModle.wAgentCode_Display,
                    wAgentFollowMovementRid = _pModle.wAgentFollowMovementRid,
                    wUpdBy = LoginInfo.wUserRid
                };


                MDAgentFollowMovementDtPageList.Insert(_curIndex_z + 1, _m);
                MDAgentFollowMovementDtlAllList.Insert(_curIndex_z + 1, _m);
                ResetIndexOfPageList(false);


            }
        }

        private void DeleteData(object param) {
            if (param != null && param is GetMDAgentFollowMovementDtlResult) {
                GetMDAgentFollowMovementDtlResult _pModle = (GetMDAgentFollowMovementDtlResult)param;
                if (_pModle.wIndex == 0) {
                    MDAgentFollowMovementDtPageList.Remove(_pModle);
                    MDAgentFollowMovementDtlAllList.Remove(_pModle);
                    ResetIndexOfPageList(false);
                } else {
                    if (MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault() != null) {
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wTeamRid = 0;
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wTeamName = string.Empty;
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wUsrRid = 0;
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wUsrCName = string.Empty;
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wIsMainInCharge = null;
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wAction = 'D';
                        MDAgentFollowMovementDtPageList.Where(r => r == _pModle).FirstOrDefault().wUpdBy = LoginInfo.wUserRid;

                    }
                }

            }
        }

        private void FilterPageList() {

            long _UsrId = 0;
            long _TeamId = 0;
            char _type = ' ';
            if (_spvm.UcList3VM.SelectedItem != null && _spvm.UcList3VM.SelectedItem.Key != "")
                _TeamId = Convert.ToInt64(_spvm.UcList3VM.SelectedItem.Key);
            if (_spvm.UcList4VM.SelectedItem != null && _spvm.UcList4VM.SelectedItem.Key != "")
                _UsrId = Convert.ToInt64(_spvm.UcList4VM.SelectedItem.Key);
            if (_spvm.UcList2VM.SelectedItem.Key != "")
                _type = Convert.ToChar(_spvm.UcList2VM.SelectedItem.Key);

            if (MDAgentFollowMovementDtlAllList != null || MDAgentFollowMovementDtlAllList.Count > 0) {
                var _filterLst = this.MDAgentFollowMovementDtlAllList.Where(x => (x.wUsrRid_org == _UsrId || _UsrId == 0)
                                                                                        && (x.wTeamRid_org == _TeamId || _TeamId == 0)
                                                                                        && (x.wAction == _type || _type == ' ')
                                                                                        );
                MDAgentFollowMovementDtPageList = new DataList<GetMDAgentFollowMovementDtlResult>(_filterLst);

                //ResetIndexOfPageList(true);
                LoadPagerFilterAndSetPageNum(true);
            }

        }

        private async void LoadMDAgentFollowMovementDtlListData() {
            try {
                IsBusy = true;
                GetMDAgentFollowMovementDtlRt _rt = new GetMDAgentFollowMovementDtlRt() { pAgentFollowTranRid = AgentFollowMovementRid, pUsrRid = LoginInfo.wUserRid ?? 0, pLineGrp = LoginInfo.wLineGrp, pIsOnlyAgentFollowMovementDtl = "N" };
                GetMDAgentFollowMovementDtlRp _rp = await _repository.GetMDAgentFollowMovementDtlAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _rp.wLst.ToList().ForEach(r => r.wNewTeamRid_org = r.wTeamRid);
                        _rp.wLst.ToList().ForEach(r => r.wNewUsrRid_org = r.wUsrRid);
                        _rp.wLst.ToList().ForEach(r => r.wNewIsMainInCharge_org = r.wIsMainInCharge);

                        MDAgentFollowMovementDtlAllList = new DataList<GetMDAgentFollowMovementDtlResult>(_rp.wLst);
                        MDAgentFollowMovementDtPageList = new DataList<GetMDAgentFollowMovementDtlResult>(_rp.wLst);
                        SetDtlTeamMemberLst();
                        ResetIndexOfPageList(true);
                        SetControllEabledAndVisibility();
                    } else {
                        if (MDAgentFollowMovementDtlAllList != null) {
                            MDAgentFollowMovementDtlAllList.Clear();
                        }
                        if (MDAgentFollowMovementDtPageList != null) {
                            MDAgentFollowMovementDtPageList.Clear();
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

        private void LoadMDAgentFollowMovementDtlPageListData() {
            try {
                IsBusy = true;
                if (MDAgentFollowMovementDtlAllList != null) {
                    //string _agentCodeInFiter = _spvm.UcAgentCodeVM.wAgentCodeIn;
                    //string _isRecordEdit = _spvm.UcList1VM.SelectedItem.Key; //記錄
                    char _editType = ' ';
                    if (_spvm.UcList2VM.SelectedItem != null) {
                        char.TryParse(_spvm.UcList2VM.SelectedItem.Key, out _editType);//修改類型
                    }

                    //string _isFollowed = _spvm.wCheckBox1; //未有跟進
                    //long _groupRid = 0;
                    //if (_spvm.UcList3VM.SelectedItem != null) {
                    //    long.TryParse(_spvm.UcList3VM.SelectedItem.Key, out _groupRid);//組別
                    //}

                    long _staffRid = 0;
                    if (_spvm.UcList4VM.SelectedItem != null) {
                        long.TryParse(_spvm.UcList4VM.SelectedItem.Key, out _staffRid); //員工
                    }


                    List<GetMDAgentFollowMovementDtlResult> _filterList = new List<GetMDAgentFollowMovementDtlResult>(MDAgentFollowMovementDtlAllList);

                    //if (!string.IsNullOrEmpty(_agentCodeInFiter)) {
                    //  _filterList = _filterList.Where(r => r.wAgentCodeIn == _agentCodeInFiter).ToList();
                    //}
                    if (_editType.ToString() != "\0") {
                        _filterList = _filterList.Where(r => r.wAction == _editType).ToList();
                    }
                    //if (_isFollowed == "Y") { //未有跟進
                    //    _filterList = _filterList.Where(r => string.IsNullOrEmpty(r.wTeamRid.ToString()) && string.IsNullOrEmpty(r.wTeamRid_org.ToString())).ToList();
                    //}
                    //if (_groupRid > 0) {
                    //    _filterList = _filterList.Where(r => r.wTeamRid == _groupRid || r.wTeamRid_org == _groupRid).ToList();
                    //}
                    if (_staffRid > 0) {
                        _filterList = _filterList.Where(r => r.wUsrRid == _staffRid || r.wUsrRid_org == _staffRid).ToList();
                    }

                    ////記錄-ALL
                    //if (!string.IsNullOrEmpty(_isRecordEdit)) {
                    //    if (_isRecordEdit == "Y") {
                    //        _filterList = _filterList.Where(r => !string.IsNullOrEmpty(r.wAction.ToString())).ToList();
                    //    } else if (_isRecordEdit == "N") {
                    //        _filterList = _filterList.Where(r => string.IsNullOrEmpty(r.wAction.ToString())).ToList();
                    //    }
                    //}

                    MDAgentFollowMovementDtPageList = new DataList<GetMDAgentFollowMovementDtlResult>(_filterList);
                    ResetIndexOfPageList(true);
                } else {
                    if (MDAgentFollowMovementDtPageList != null) {
                        MDAgentFollowMovementDtPageList.Clear();
                    }

                }
                LoadPagerFilterAndSetPageNum(true);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPagerFilterAndSetPageNum(bool pIsNeedResetPageNum = false) {
            UcPagerVM.RecordCount = (MDAgentFollowMovementDtPageList == null) ? 0 : MDAgentFollowMovementDtPageList.Count();
            if (pIsNeedResetPageNum == true) {
                UcPagerVM.PageNum = 1;
            }

            LoadPagerFilter();
        }

        private void LoadTeamList() {
            try {
                GetTeamList_MarketingRt _rt = new GetTeamList_MarketingRt() { pLineGrp = LoginInfo.wLineGrp, pStatus = "A" };
                GetTeamList_MarketingRp _rp = _repository.GetTeamList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamLst = new DataList<GetTeamList_MarketingResult>(_rp.wLst.ToList());
                    } else {
                        if (TeamLst != null) {
                            TeamLst.Clear();
                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }

        }

        private async void LoadMDAgentFollowMovementData() {
            try {
                GetMDAgentFollowMovement_ByRowIDRt _rt = new GetMDAgentFollowMovement_ByRowIDRt() { pAgentFollowMovementRid = AgentFollowMovementRid, pUsrRid = LoginInfo.wUserRid ?? 0, pLineGrp = LoginInfo.wLineGrp };
                GetMDAgentFollowMovement_ByRowIDRp _rp = await _repository.GetMDAgentFollowMovement_ByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        MDAgentFollowMovementData = _rp.wLst.FirstOrDefault();
                        SetControllEabledAndVisibility();
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }

        }

        private async void SaveMDAgentFollowMovement() {
            try {
                MDAgentFollowMovementData.RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U";
                MDAgentFollowMovementData.wUpdBy = LoginInfo.wUserRid ?? 0;
                List<GetMDAgentFollowMovement_ByRowIDResult> _lst = new List<GetMDAgentFollowMovement_ByRowIDResult>();
                _lst.Add(MDAgentFollowMovementData);

                SetProcessMDAgentFollowMovementRt _rt = new SetProcessMDAgentFollowMovementRt() { pLst = _lst.ToArray(), bMainCompNo = LoginInfo.wCompNo };
                // IsBusy = true;
                IsBusy2 = true;
                SetBaseRp _rp = await _repository.SetProcessMDAgentFollowMovement(_rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        AgentFollowMovementRid = _rp.ReturnRowID;
                        //  Run_CloseCommand(true);
                        ReloadPage();
                        //CreatePage(typeof(MDAgentFollowMovementDtlView).Module.Name, typeof(MDAgentFollowMovementDtlView).FullName, ViewModelCode.MDAGENTFOLLOWMOVEMENTDTL, new ModelBase() { bRowID = AgentFollowMovementRid, bActionType = ActionType.UPDATE }, ActionType.EDIT);
                    } else {
                        if (IsPageLstEnabled) {
                            //SaveBeforeLoadData();
                            SaveMDAgentFollowMovementDtl();
                        } else {
                            Run_CloseCommand(true);
                        }

                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                //  IsBusy = false;
                IsBusy2 = false;
            }

        }

        private async void SaveMDAgentFollowMovementDtl() {
            if (MDAgentFollowMovementDtlAllList == null || MDAgentFollowMovementDtlAllList.Count <= 0) {
                return;
            }

            try {
                if (MDAgentFollowMovementData != null) {
                    MDAgentFollowMovementData.RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U";
                    MDAgentFollowMovementData.wUpdBy = LoginInfo.wUserRid ?? 0;
                }
                List<GetMDAgentFollowMovement_ByRowIDResult> _mainlst = new List<GetMDAgentFollowMovement_ByRowIDResult>();
                _mainlst.Add(MDAgentFollowMovementData);

                List<GetMDAgentFollowMovementDtlResult> _lst = new List<GetMDAgentFollowMovementDtlResult>();
                if (MDAgentFollowMovementDtlAllList != null) {
                    _lst = MDAgentFollowMovementDtlAllList.Where(r => r.wTeamRid != r.wNewTeamRid_org || r.wUsrRid != r.wNewUsrRid_org || r.wIsMainInCharge != r.wNewIsMainInCharge_org || r.wIsCommOrg != r.wIsCommNew).ToList();
                }

                SetProcessMDAgentFollowMovementDtlRt _rt = new SetProcessMDAgentFollowMovementDtlRt() { pLst = _lst.ToArray(), pMainLst = _mainlst.ToArray(), bMainCompNo = LoginInfo.wCompNo, pAgentFollowMovementRid = AgentFollowMovementRid };
                IsBusy = true;
                SetBaseRp _rp = await _repository.SetProcessMDAgentFollowMovementDtlV2(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    //CreatePage(typeof(MDAgentFollowPreviewView).Module.Name, typeof(MDAgentFollowPreviewView).FullName, ViewModelCode.MDAGENTFOLLOWMOVEMENTDTL, new ModelBase() { bRowID = AgentFollowMovementRid }, ActionType.PREVIEW);
                    // Run_CloseCommand(true);
                    // CreatePage(typeof(MDAgentFollowMovementDtlView).Module.Name, typeof(MDAgentFollowMovementDtlView).FullName, ViewModelCode.MDAGENTFOLLOWMOVEMENTDTL, new ModelBase() { bRowID = AgentFollowMovementRid, bActionType = ActionType.UPDATE }, ActionType.EDIT);
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        AgentFollowMovementRid = _rp.ReturnRowID;
                    }

                    //CreatePopup(typeof(MDAgentFollowPreviewView).Module.Name, typeof(MDAgentFollowPreviewView).FullName, ViewModelCode.MDAGENTFOLLOWMOVEMENTDTL, new ModelBase() { bRowID = AgentFollowMovementRid }, true, ActionType.PREVIEW);
                    ReloadPage();

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void SaveBeforeLoadData() {

            if (MDAgentFollowMovementDtPageList != null && MDAgentFollowMovementDtPageList.Count() > 0) {
                foreach (GetMDAgentFollowMovementDtlResult item in MDAgentFollowMovementDtPageList) {
                    if (MDAgentFollowMovementDtlAllList.Where(r => r.wIndex == item.wIndex).FirstOrDefault() != null) {
                        MDAgentFollowMovementDtlAllList.Where(r => r.wIndex == item.wIndex).FirstOrDefault().wTeamRid = item.wTeamRid;
                        MDAgentFollowMovementDtlAllList.Where(r => r.wIndex == item.wIndex).FirstOrDefault().wTeamName = item.wTeamName;
                        MDAgentFollowMovementDtlAllList.Where(r => r.wIndex == item.wIndex).FirstOrDefault().wUsrRid = item.wUsrRid;
                        MDAgentFollowMovementDtlAllList.Where(r => r.wIndex == item.wIndex).FirstOrDefault().wUsrCName = item.wUsrCName;
                        MDAgentFollowMovementDtlAllList.Where(r => r.wIndex == item.wIndex).FirstOrDefault().wAction = item.wAction;
                    }
                }
            }

        }

        private List<Option> LoadTeamOptionList(long pDeptId) {
            List<Option> _opLst = new List<Option>();
            try {
                GetTeamList_MarketingRt _rt = new GetTeamList_MarketingRt() { pLineGrp = LoginInfo.wLineGrp, pStatus = "A", pDeptRID = pDeptId };
                GetTeamList_MarketingRp _rp = _repository.GetTeamList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.RowID.ToString(),
                                      Title = o.wName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }

                return _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                return _opLst;
            }
        }

        private List<Option> LoadTeamMemberOptionList(long teamRid) {
            List<Option> _opLst = new List<Option>();
            try {
                GetTeamMemberList_MarketingRt _rt = new GetTeamMemberList_MarketingRt() { pTeamRid = teamRid };
                GetTeamMemberList_MarketingRp _rp = _repository.GetTeamMemberList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.wUsrRID.ToString(),
                                      Title = o.wCName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
                return _opLst;

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                return _opLst;

            }

        }

        private List<GetTeamMemberList_MarketingResult> LoadTeamMemberList(long teamRid) {
            if (__AllTeamMemberList == null || __AllTeamMemberList.Count() == 0) {
                return new List<GetTeamMemberList_MarketingResult>();
            }
            return __AllTeamMemberList.Where(s => s.wTeamRID == teamRid).ToList();
            //List<GetTeamMemberList_MarketingResult> _lst = new List<GetTeamMemberList_MarketingResult>();
            //try {
            //    GetTeamMemberList_MarketingRt _rt = new GetTeamMemberList_MarketingRt() { pTeamRid = teamRid };
            //    GetTeamMemberList_MarketingRp _rp = _repository.GetTeamMemberList_Marketing(_rt);
            //    if (_rp.msg == "OK") {
            //        _lst = _rp.wLst.ToList();

            //    } else {
            //        ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
            //    }
            //    return _lst;
            //} catch (Exception _ex) {
            //    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            //    return _lst;

            //}

        }


        private async void LoadTeamMemberListAndMovementDtlAsync() {

            try {
                GetTeamMemberList_MarketingRt _rt = new GetTeamMemberList_MarketingRt() { pTeamRid = 0 };
                GetTeamMemberList_MarketingRp _rp = await _repository.GetTeamMemberList_MarketingAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        __AllTeamMemberList = _rp.wLst.ToList();
                    } else {
                        if (__AllTeamMemberList != null) {
                            __AllTeamMemberList.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }

            if (ParamIn.bActionType != ActionType.INSERT) {
                LoadMDAgentFollowMovementDtlListData();
            }

            // SetDtlTeamMemberLst();


        }

        //private void OnTeamSelectionChangedCommand(object o) {
        //    if (o != null && o is GetTeamList_MarketingResult) {
        //        GetTeamList_MarketingResult _param = (GetTeamList_MarketingResult)o;
        //        LoadTeamMemberList(_param.RowID);
        //    }
        //}

        private void SetDtlTeamMemberLst() {
            if (__AllTeamMemberList == null || __AllTeamMemberList.Count() == 0) {
                return;
            }
            foreach (var item in MDAgentFollowMovementDtlAllList.Where(r => r.wTeamRid != null && r.wTeamRid > 0).ToList()) {
                item.TeamMemberLst = __AllTeamMemberList.Where(s => s.wTeamRID == item.wTeamRid).ToList();
            }
        }

        private void OnPageDataSelectionChangedCommand(object o) {


        }

        private void _MDAgentFollowMovementDtPageList_ItemPropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wTeamRid":
                case "wUsrRid":
                case "wIsMainInCharge":
                    if (sender != null && sender is GetMDAgentFollowMovementDtlResult) {
                        GetMDAgentFollowMovementDtlResult _model = (GetMDAgentFollowMovementDtlResult)sender;
                        if (_model.wIndex > 0) {
                            GetMDAgentFollowMovementDtlResult _currData = MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).FirstOrDefault();
                            if (_currData != null) {
                                if (_currData.wTeamRid != _currData.wNewTeamRid_org || _currData.wUsrRid != _currData.wNewUsrRid_org || _currData.wIsMainInCharge != _currData.wNewIsMainInCharge_org) {

                                    if (MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex && (r.wTeamRid_org == null || r.wTeamRid_org <= 0) && (r.wUsrRid_org == null || r.wUsrRid_org <= 0) && (r.wIsMainInCharge_org == null || r.wIsMainInCharge_org == '\0')).Count() > 0) {
                                        MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).FirstOrDefault().wAction = 'I';
                                    } else if (MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex && (r.wTeamRid_org > 0 || r.wUsrRid_org > 0 || r.wIsMainInCharge_org != '\0')).Count() > 0) {
                                        MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).FirstOrDefault().wAction = 'U';
                                    }

                                    MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).FirstOrDefault().wUpdBy = LoginInfo.wUserRid;
                                }
                            }

                        }
                        if (e.PropertyName == "wTeamRid") {
                            if (_model.wIndex > 0) {
                                if (MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).Count() > 0) {
                                    MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).FirstOrDefault().TeamMemberLst = LoadTeamMemberList(_model.wTeamRid ?? 0);
                                }

                            } else {
                                if (MDAgentFollowMovementDtPageList.Where(r => r.wIndex_z == _model.wIndex_z).Count() > 0) {
                                    MDAgentFollowMovementDtPageList.Where(r => r.wIndex_z == _model.wIndex_z).FirstOrDefault().TeamMemberLst = LoadTeamMemberList(_model.wTeamRid ?? 0);
                                }
                            }

                        }
                        if (e.PropertyName == "wUsrRid") {

                            MDAgentFollowMovementDtlAllList.Where(x => x.wIndex == _model.wIndex).FirstOrDefault().wUsrRid = MDAgentFollowMovementDtPageList.Where(r => r.wIndex == _model.wIndex).FirstOrDefault().wUsrRid ?? 0;

                            if (MDAgentFollowMovementDtPageList.Where(r => (r.wAgentCodeIn == _model.wAgentCodeIn && !string.IsNullOrEmpty(_model.wAgentCodeIn)) && (r.wTeamRid == _model.wTeamRid && _model.wTeamRid > 0) && (r.wUsrRid == _model.wUsrRid && _model.wUsrRid > 0)).Count() > 1) {
                                ShowMessage(DialogType.Information, Lang.global_msgInfoSameStaffWithAgentAndTeam);
                            }
                        }

                        if (e.PropertyName == "wIsMainInCharge") {
                            if (_model.wIsMainInCharge == 'Y' && MDAgentFollowMovementDtPageList.Where(r => (r.wAgentCodeIn == _model.wAgentCodeIn && !string.IsNullOrEmpty(_model.wAgentCodeIn)) && (r.wTeamRid == _model.wTeamRid && _model.wTeamRid > 0) && (r.wIsMainInCharge == _model.wIsMainInCharge && _model.wIsMainInCharge != '\0')).Count() > 1) {
                                ShowMessage(DialogType.Information, Lang.global_msgInfoSameMainInChargeWithAgentAndTeam);
                            }

                        }
                    }
                    break;
                default:
                    break;
            }



        }

        private void OnStatusChangedCommand(object o) {
            //if (o != null && o is Option) {
            //    Option _item = (Option)o;
            //    if (_item.Key == "P" || _item.Key == "C") {
            //        IsApproveStatusEnabled = true;
            //    } else {
            //        IsApproveStatusEnabled = false;
            //        MDAgentFollowMovementData.wApproveStatus = null;
            //    }
            //}
        }

        private void ResetIndexOfPageList(bool pIsNeedResetPageNum = false) {

            int _index = 0;
            if (MDAgentFollowMovementDtPageList != null && MDAgentFollowMovementDtPageList.Count > 0) {
                foreach (GetMDAgentFollowMovementDtlResult item in MDAgentFollowMovementDtPageList) {
                    item.wIndex_z = _index;
                    _index = _index + 1;
                }
            }

            LoadPagerFilterAndSetPageNum(pIsNeedResetPageNum);

        }

        private void SetControllEabledAndVisibility() {
            if (MDAgentFollowMovementData.wStatus == 'T' || MDAgentFollowMovementData.wStatus == 'C') {
                IsStatusEnabled = false;
                IsApproveStatusEnabled = false;
                IsSaveEnabled = false;
            } else {
                IsStatusEnabled = true;
                IsApproveStatusEnabled = true;
                IsSaveEnabled = true;
            }

            if (MDAgentFollowMovementData.wStatus == 'C' || MDAgentFollowMovementData.wStatus == 'T') {
                IsPageLstEnabled = false;
            } else {
                IsPageLstEnabled = true;
            }

            if (MDAgentFollowMovementData.wStatus == 'P') {
                VisApproveStatus = Visibility.Visible;

            } else {
                VisApproveStatus = Visibility.Collapsed;

            }
            if (MDAgentFollowMovementData.wStatus == 'C') {
                ViscbStatus = Visibility.Collapsed;
                VistxtComplete = Visibility.Visible;
            } else {
                ViscbStatus = Visibility.Visible;
                VistxtComplete = Visibility.Collapsed;
            }
        }
        private void OnImportCommand() {
            ImportData();
        }

        //private void ImportData() {



        //    OpenFileDialog openFileDialog1 = new OpenFileDialog();
        //    openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
        //    DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.
        //    if (result == DialogResult.OK) {
        //        string file = openFileDialog1.FileName;
        //        try {
        //            string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
        //            OleDbConnection conn = new OleDbConnection(strConn);
        //            conn.Open();
        //            string sheet1 = conn.GetSchema("Tables").Rows[0]["TABLE_NAME"].ToString();
        //            OleDbCommand oconn = new OleDbCommand("select * from [" + sheet1 + "]", conn);

        //            OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

        //            List<AgentFollowImportModel> ImportLst = new List<AgentFollowImportModel>();
        //            int _ExcelRow = 1;
        //            while (myReader.Read()) {


        //                //if (myReader["業績歸屬戶口號碼"].ToString() == string.Empty ||
        //                //    myReader["業績歸屬中文名稱"].ToString() == string.Empty ||
        //                //    myReader["原跟進組別"].ToString() == string.Empty ||
        //                //    myReader["原跟進同事員工號碼"].ToString() == string.Empty ||
        //                //    myReader["原跟進同事"].ToString() == string.Empty ||
        //                //    myReader["跟進組別"].ToString() == string.Empty ||
        //                //    myReader["跟進同事員工號碼"].ToString() == string.Empty ||
        //                //    myReader["跟進同事"].ToString() == string.Empty

        //                //    ) {
        //                //    ShowMessage(DialogType.Information,
        //                //        Lang.global_msgErrCorrectRow + (_ExcelRow + 1) + ", " + Lang.global_msgErrUploadAgain, 6, true);
        //                //    conn.Close();
        //                //    return;
        //                //}

        //                AgentFollowImportModel data = new AgentFollowImportModel();
        //                data.wAgentCodeIn = (string)myReader["業績歸屬戶口編號"].ToString();
        //                data.wAgentCode = (string)myReader["業績歸屬戶口號碼"].ToString();
        //                data.wAgentName = (string)myReader["業績歸屬中文名稱"].ToString();
        //                data.wTeamName_Org = (string)myReader["原跟進組別"].ToString();
        //                data.wUsrId_Org = (string)myReader["原跟進同事員工號碼"].ToString();
        //                data.wUsrCName_Org = (string)myReader["原跟進同事"].ToString();
        //                data.wTeamName_New = (string)myReader["跟進組別"].ToString();
        //                data.wUsrId_New = (string)myReader["跟進同事員工號碼"].ToString();
        //                data.wUsrCName_New = (string)myReader["跟進同事"].ToString();
        //                data.wIsMainInCharge_New = 'Y';
        //                data.wIsCommOrg = Convert.ToChar((string)myReader["業績歸屬"]);
        //                data.wIsCommNew = Convert.ToChar((string)myReader["新業績歸屬"]);

        //                ImportLst.Add(data);
        //                _ExcelRow++;
        //            }

        //            conn.Close();

        //            GetMDAgentFollowMovementDtl_ImportAsync(ImportLst);

        //        } catch (Exception ex) {
        //            ShowMessage(DialogType.Error, ex.Message);
        //        }
        //    }
        //}

        private async void ImportData() {
            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.

            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                IsBusy = true;
                try {
                    List<AgentFollowImportV2Model> _import = await Task.Run(() => Utils.ImportFromExcelWithModelDesc<AgentFollowImportV2Model>(file));

                    GetMDAgentFollowMovementDtl_ImportAsync(_import);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private async void GetMDAgentFollowMovementDtl_ImportAsync(List<AgentFollowImportV2Model> pList) {

            try {
                GetMDAgentFollowMovementDtl_ImportV2Rt _rt = new GetMDAgentFollowMovementDtl_ImportV2Rt() { pLst = pList.ToArray(), pUsrRid = LoginInfo.wUserRid ?? 0, pLineGrp = "" };
                GetMDAgentFollowMovementDtl_ImportV2Rp _rp = await _repository.GetMDAgentFollowMovementDtl_ImportV2Async(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _MDAgentFollowMovementDtlAllList_Import = _rp.wLst.ToList();
                    } else {
                        if (_MDAgentFollowMovementDtlAllList_Import != null) {
                            _MDAgentFollowMovementDtlAllList_Import.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }

            MDAgentFollowMovementDtlAllList = new ObservableCollection<GetMDAgentFollowMovementDtlResult>();
            MDAgentFollowMovementDtPageList = new DataList<GetMDAgentFollowMovementDtlResult>();

            foreach (var item in _MDAgentFollowMovementDtlAllList_Import) {
                MDAgentFollowMovementDtlAllList.Add(new GetMDAgentFollowMovementDtlResult() {
                    wIndex = item.wIndex
                    , wFromTable = item.wFromTable
                    , RowID = item.RowID
                    , wAgentCode_Display = item.wAgentCode_Display
                    , wAgentCName = item.wAgentCName
                    , wTeamName_org = item.wTeamName_org
                    , wUsrCName_org = item.wUsrCName_org
                    , wIsMainInCharge_org = item.wIsMainInCharge_org
                    , wAction = item.wAction
                    , wTeamName = item.wTeamName
                    , wUsrCName = item.wUsrCName
                    , wIsMainInCharge = item.wIsMainInCharge
                    , wAgentFollowMovementRid = item.wAgentFollowMovementRid
                    , wAgentFollowDtlRid = item.wAgentFollowDtlRid
                    , wAgentCodeIn = item.wAgentCodeIn
                    , wTeamRid_org = item.wTeamRid_org
                    , wUsrRid_org = item.wUsrRid_org
                    , wTeamRid = item.wTeamRid
                    , wUsrRid = item.wUsrRid
                    , wCheckingStatus = item.wCheckingStatus
                    , wCheckingRemark = item.wCheckingRemark
                    , wUpdDt = item.wUpdDt
                    , wUpdBy = item.wUpdBy
                    , TeamMemberLst = __AllTeamMemberList.Where(s => s.wTeamRID == item.wTeamRid).ToList()
                    , wIsCommOrg = item.wIsCommOrg
                    , wIsCommNew = item.wIsCommNew
                    , wType = item.wType

                });
                MDAgentFollowMovementDtPageList.Add(new GetMDAgentFollowMovementDtlResult() {
                    wIndex = item.wIndex
                     , wFromTable = item.wFromTable
                     , RowID = item.RowID
                     , wAgentCode_Display = item.wAgentCode_Display
                     , wAgentCName = item.wAgentCName
                     , wTeamName_org = item.wTeamName_org
                     , wUsrCName_org = item.wUsrCName_org
                     , wIsMainInCharge_org = item.wIsMainInCharge_org
                     , wAction = item.wAction
                     , wTeamName = item.wTeamName
                     , wUsrCName = item.wUsrCName
                     , wIsMainInCharge = item.wIsMainInCharge
                     , wAgentFollowMovementRid = item.wAgentFollowMovementRid
                     , wAgentFollowDtlRid = item.wAgentFollowDtlRid
                     , wAgentCodeIn = item.wAgentCodeIn
                     , wTeamRid_org = item.wTeamRid_org
                     , wUsrRid_org = item.wUsrRid_org
                     , wTeamRid = item.wTeamRid
                     , wUsrRid = item.wUsrRid
                     , wCheckingStatus = item.wCheckingStatus
                     , wCheckingRemark = item.wCheckingRemark
                     , wUpdDt = item.wUpdDt
                     , wUpdBy = item.wUpdBy
                     , TeamMemberLst = __AllTeamMemberList.Where(s => s.wTeamRID == item.wTeamRid).ToList()
                     , wIsCommOrg = item.wIsCommOrg
                     , wIsCommNew = item.wIsCommNew
                     , wType = item.wType
                });


                ResetIndexOfPageList(true);
                SetControllEabledAndVisibility();
                LoadPagerFilterAndSetPageNum(true);
            }
        }

        #endregion "private function"


        private bool CheckSameData() {
            bool b = true;

            //1.同一戶口,同一跟進級別, 不能有相同的跟員工
            List<GetMDAgentFollowMovementDtlResult> _Lst = (from o in MDAgentFollowMovementDtlAllList
                                                            where ((o.wTeamRid != null || o.wTeamRid > 0) && (o.wUsrRid == null || o.wUsrRid > 0) && !string.IsNullOrEmpty(o.wAgentCodeIn))
                                                            group o by new { o.wAgentCodeIn, o.wTeamRid, o.wUsrRid, o.wType } into g
                                                            select new GetMDAgentFollowMovementDtlResult {
                                                                wAgentCodeIn = g.Key.wAgentCodeIn,
                                                                wTeamRid = g.Key.wTeamRid,
                                                                wUsrRid = g.Key.wUsrRid,
                                                                wType = g.Key.wType
                                                            }).ToList();

            foreach (GetMDAgentFollowMovementDtlResult item in _Lst) {
                if (MDAgentFollowMovementDtlAllList.Where(r => r.wAgentCodeIn == item.wAgentCodeIn && r.wTeamRid == item.wTeamRid && r.wUsrRid == item.wUsrRid && r.wType == item.wType).Count() > 1) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoSameStaffWithAgentAndTeam);
                    return false;
                }
            }

            //2.同一戶口,同一跟進級別, 只有一個主跟進
            _Lst = (from o in MDAgentFollowMovementDtlAllList
                    where (o.wTeamRid != null || o.wTeamRid > 0) && o.wIsMainInCharge == 'Y' && !string.IsNullOrEmpty(o.wAgentCodeIn)
                    group o by new { o.wAgentCodeIn, o.wTeamRid, o.wIsMainInCharge } into g
                    select new GetMDAgentFollowMovementDtlResult {
                        wAgentCodeIn = g.Key.wAgentCodeIn,
                        wTeamRid = g.Key.wTeamRid,
                        wIsMainInCharge = g.Key.wIsMainInCharge
                    }).ToList();

            foreach (GetMDAgentFollowMovementDtlResult item in _Lst) {
                if (MDAgentFollowMovementDtlAllList.Where(r => r.wAgentCodeIn == item.wAgentCodeIn && r.wTeamRid == item.wTeamRid && r.wIsMainInCharge == item.wIsMainInCharge).Count() > 1) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoSameMainInChargeWithAgentAndTeam);
                    return false;
                }

                //if (MDAgentFollowMovementDtlAllList.Where(r => r.wIsCommOrg == r.wIsCommNew).Count() > 1) {
                //    ShowMessage(DialogType.Information, Lang.global_msgInfoSameIsComm);
                //    return false;
                //}
            }
            return b;

        }

        private void ReloadPage() {
            if (ParamIn.bActionType == ActionType.INSERT) {
                ParamIn.bActionType = ActionType.UPDATE;
            }
            InitControl();
            LoadMDAgentFollowMovementData();
            LoadTeamMemberListAndMovementDtlAsync();
            //LoadTeamList();

        }


        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}"
                                                , "ExMDAGENTFOLLOWMOVEMENTDTL_Template"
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


    }


}
