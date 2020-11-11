using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Windows;
using System.Linq;
using System;
using RollsMary.Share.Global;

namespace RollsMary.Place.ViewModel {

    public class TableTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (__ucPagerVM1 != null) {
                __ucPagerVM1.PropertyChanged -= __ucPagerVM1_PropertyChanged;
                __ucPagerVM1 = null;
            }
            if (__ucPagerVM2 != null) {
                __ucPagerVM2.PropertyChanged -= __ucPagerVM2_PropertyChanged;
                __ucPagerVM2 = null;
            }
            if (UcPhotoVM1 != null) {
                UcPhotoVM1.ClearPhoto();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TableTranLstViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        private string __popType;

        #endregion private properties

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TABLETRANLST;
            ModuleTitle = Lang.typeTABLETRANLST_Core;
            TitleName = Lang.typeTABLETRANLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            LoadSummary();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
            LoadSummary();
        }



        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetTableResult":
        //            base.Base_ListViewExport<GetTableResult>(pListView);
        //            break;
        //        case "GetTableDtl_ByTableCodeInResult":
        //            base.Base_ListViewExport<GetTableDtl_ByTableCodeInResult>(pListView);
        //            break;
        //    }
        //}

        public override void Run_AddCommand() {
            GetTableSummaryResult _data = SelectedTableSummary;
            if (_data != null) {
                GetTableResult item = new GetTableResult() {
                    RowID = 0,
                    wCompNo = _data.wCompNo,
                    wCageCodeIn = _data.wCageCodeIn                    
                };

                CreatePopup(typeof(TableTranView), "", new ModelBase() { bRowID = -1, bData = item }, true, ActionType.INSERT, true);
            }
            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            ReloadTableSummary(SelectedTableSummary);
        }


        #endregion public functions

        //Constructor
        public TableTranLstViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;

            if (ViewModelBase.IsInDesignModeStatic) {
                TableSummaryList = new ObservableCollection<GetTableSummaryResult>();
                TableSummaryList.Add(new GetTableSummaryResult() {
                    wCompNo = 10,
                    wCageCName = "星際",
                    wBooked = 4,
                    wOccupied = 15,
                    wAvailable = 2
                });
                TableSummaryList.Add(new GetTableSummaryResult() {
                    wCompNo = 11,
                    wCageCName = "新葡京",
                    wBooked = 14,
                    wOccupied = 11,
                    wAvailable = 5
                });
            }
        }

        #region Data Binding

        private UcPagerViewModel __ucPagerVM1;

        public UcPagerViewModel UcPagerVM1 {
            get {
                if (__ucPagerVM1 == null) {
                    __ucPagerVM1 = new UcPagerViewModel();
                    __ucPagerVM1.PropertyChanged += __ucPagerVM1_PropertyChanged;
                }
                return __ucPagerVM1;
            }
        }

        private UcPagerViewModel __ucPagerVM2;

        public UcPagerViewModel UcPagerVM2 {
            get {
                if (__ucPagerVM2 == null) {
                    __ucPagerVM2 = new UcPagerViewModel();
                    __ucPagerVM2.PropertyChanged += __ucPagerVM2_PropertyChanged;
                }
                return __ucPagerVM2;
            }
        }

        private UcPhotoViewModel _ucPhotoVM1;

        public UcPhotoViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.FINANCEAPPSCAGEINFO.ToString(), "FinanceAppsCageInfo", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.IsUseWaterMark = true;
                    _ucPhotoVM1.isVisReadOnly = Visibility.Visible;

                    _ucPhotoVM1.IsAutoSave = true;
                }
                return _ucPhotoVM1;
            }
        }

        private bool __isNew = false;

        public bool IsNew { get { return __isNew; } set { Set(() => IsNew, ref __isNew, value); } }

        //private bool _IsEnabledUcPhotoVM1 = true;

        //public bool IsEnabledUcPhotoVM1 {
        //    get { return _IsEnabledUcPhotoVM1; }
        //    set { Set(() => IsEnabledUcPhotoVM1, ref _IsEnabledUcPhotoVM1, value); }
        //}


        private ObservableCollection<GetTableSummaryResult> __TableSummaryList;

        public ObservableCollection<GetTableSummaryResult> TableSummaryList {
            get { return __TableSummaryList; }
            set { Set(() => TableSummaryList, ref __TableSummaryList, value); }
        }

        private ObservableCollection<GetFinanceAppsCageInfoResult> __FinanceAppsCageList;

        public ObservableCollection<GetFinanceAppsCageInfoResult> FinanceAppsCageList {

            get { return __FinanceAppsCageList; }
            set { Set(() => FinanceAppsCageList, ref __FinanceAppsCageList, value); }
        }

        private ObservableCollection<GetTableResult> __TableList;

        public ObservableCollection<GetTableResult> TableList {
            get { return __TableList; }
            set { Set(() => TableList, ref __TableList, value); }
        }

        private ObservableCollection<GetTableDtl_ByTableCodeInResult> __TableDtlList;

        public ObservableCollection<GetTableDtl_ByTableCodeInResult> TableDtlList {
            get { return __TableDtlList; }
            set { Set(() => TableDtlList, ref __TableDtlList, value); }
        }

        private GetTableSummaryResult __SelectedTableSummary;

        public GetTableSummaryResult SelectedTableSummary {
            get { return __SelectedTableSummary; }
            set {
                Set(() => SelectedTableSummary, ref __SelectedTableSummary, value);
                if (__SelectedTableSummary != null) {
                    //LoadTable(__SelectedTableSummary.wCompNo, UcPagerVM1.PageSize, 1);
                    __ucPagerVM1.PageNum = 1;

                    LoadFinanceAppsCage(__SelectedTableSummary.wCompNo, __SelectedTableSummary.wCageCodeIn);
                    UcPhotoVM1.ClearPhoto();
                    if (!IsNew) {
                        UcPhotoVM1.wRefRID = Convert.ToInt64(__SelectedTableSummary.wCageCodeIn);
                    }

                }
            }
        }

        private GetFinanceAppsCageInfoResult __SelectedFinanceAppsCage;

        public GetFinanceAppsCageInfoResult SelectedFinanceAppsCage {
            get { return __SelectedFinanceAppsCage; }
            set {
                Set(() => SelectedFinanceAppsCage, ref __SelectedFinanceAppsCage, value);
                if (__SelectedFinanceAppsCage != null) {
                    //LoadTableDtl(__SelectedTable.wTableCodeIn, UcPagerVM2.PageSize, 1);
                    //__ucPagerVM2.PageNum = 1;
                }
            }
        }

        private GetTableResult __SelectedTable;

        public GetTableResult SelectedTable {
            get { return __SelectedTable; }
            set {
                Set(() => SelectedTable, ref __SelectedTable, value);
                if (__SelectedTable != null) {
                    //LoadTableDtl(__SelectedTable.wTableCodeIn, UcPagerVM2.PageSize, 1);rep
                    __ucPagerVM2.PageNum = 1;
                }
            }
        }

        private bool __IsTableGridBusy;

        public bool IsTableGridBusy { get { return __IsTableGridBusy; } set { Set(() => IsTableGridBusy, ref __IsTableGridBusy, value); } }


        private bool __IsCageInfoGridBusy;

        public bool IsCageInfoGridBusy { get { return __IsCageInfoGridBusy; } set { Set(() => IsCageInfoGridBusy, ref __IsCageInfoGridBusy, value); } }


        private bool __IsTableDtlGridBusy;

        public bool IsTableDtlGridBusy { get { return __IsTableDtlGridBusy; } set { Set(() => IsTableDtlGridBusy, ref __IsTableDtlGridBusy, value); } }

        #endregion Data Binding

        #region ICommands

        private RelayCommand<GetFinanceAppsCageInfoResult> __EditFinanceAppsCageCommand;

        public RelayCommand<GetFinanceAppsCageInfoResult> EditFinanceAppsCageCommand {
            get {
                if (__EditFinanceAppsCageCommand == null)
                    __EditFinanceAppsCageCommand = new RelayCommand<GetFinanceAppsCageInfoResult>((pRecord) => EditFinanceAppsCage(pRecord));
                return __EditFinanceAppsCageCommand;
            }
        }

        private RelayCommand __NewFinanceAppsCageCommand;

        public RelayCommand NewFinanceAppsCageCommand {
            get {
                if (__NewFinanceAppsCageCommand == null) {
                    __NewFinanceAppsCageCommand = new RelayCommand(() => NewFinanceAppsCage());
                }
                return __NewFinanceAppsCageCommand;
            }
        }


        private RelayCommand<GetTableResult> __NewTableTranCommand;

        public RelayCommand<GetTableResult> NewTableTranCommand {
            get {
                if (__NewTableTranCommand == null) {
                    __NewTableTranCommand = new RelayCommand<GetTableResult>((pRecord) => NewTableTran(pRecord));
                }
                return __NewTableTranCommand;
            }
        }

        private RelayCommand<GetTableDtl_ByTableCodeInResult> __EditTableDtlCommand;

        public RelayCommand<GetTableDtl_ByTableCodeInResult> EditTableDtlCommand {
            get {
                if (__EditTableDtlCommand == null) {
                    __EditTableDtlCommand = new RelayCommand<GetTableDtl_ByTableCodeInResult>((pRecord) => EditTableDtl(pRecord));
                }
                return __EditTableDtlCommand;
            }
        }

        private RelayCommand<GetTableResult> __EditTableCommand;
        public RelayCommand<GetTableResult> EditTableCommand {
            get {
                if (__EditTableCommand == null)
                    __EditTableCommand = new RelayCommand<GetTableResult>((pRecord) => EditTable(pRecord));
                return __EditTableCommand;
            }
        }

        #endregion ICommands

        #region private functions

        private void NewFinanceAppsCage() {

            GetFinanceAppsCageInfoResult item = new GetFinanceAppsCageInfoResult() {
                RowID = 0,
                CageAddress = "",
                CageDesc = "",
                CageCodeIn = SelectedTableSummary.wCageCodeIn,
                CageName = "",
                CompNo = SelectedTableSummary.wCompNo,
                Lang = "",
                SysStatus = "A"
            };

            CreatePopup(typeof(FinanceAppsCageView), "", new ModelBase() { bData = item, bActionType = ActionType.INSERT }, true, ActionType.INSERT);
        }

        private void EditFinanceAppsCage(GetFinanceAppsCageInfoResult pRecord) {
            if (pRecord == null)
                return;
            CreatePopup(typeof(FinanceAppsCageView),
                "",
                new ModelBase() { bRowID = pRecord.RowID, bData = pRecord.CompNo },
                true,
                ActionType.EDIT);
        }


        private void NewTableTran(GetTableResult pRecord) {
            if (pRecord == null) return;
            CreatePopup(typeof(TableTranDtlView), "", new ModelBase() { bData = pRecord, bActionType = ActionType.INSERT }, true, ActionType.INSERT);
        }

        private void EditTableDtl(GetTableDtl_ByTableCodeInResult pRecord) {
            if (pRecord == null) return;
            CreatePopup(typeof(TableTranDtlView), "", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT }, true, ActionType.EDIT);
        }

        private void __ucPagerVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SelectedTableSummary != null) {
                        LoadTable(SelectedTableSummary.wCompNo, SelectedTableSummary.wCageCodeIn, UcPagerVM1.PageSize, UcPagerVM1.PageNum);
                    }
                    break;
            }
        }

        private void __ucPagerVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SelectedTable != null) {
                        LoadTableDtl(SelectedTable.wTableCodeIn, UcPagerVM2.PageSize, UcPagerVM2.PageNum);
                    }
                    break;
            }
        }

        private async void LoadSummary() {
            IsBusy = true;
            try {
                if (TableList != null) {
                    TableList.Clear();
                }
                if (TableDtlList != null) {
                    TableDtlList.Clear();
                }
                GetTableSummaryRp _rp = await __repository.GetTableSummary();
                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    TableSummaryList = new ObservableCollection<GetTableSummaryResult>(_rp.wLst);
                    SelectedTableSummary = TableSummaryList.FirstOrDefault();
                    LoadFinanceAppsCage(SelectedTableSummary.wCompNo, SelectedTableSummary.wCageCodeIn);
                } else {
                    if (TableSummaryList != null) {
                        TableSummaryList.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadFinanceAppsCage(int pCompNo, string pCageCodeIn) {
            IsCageInfoGridBusy = true;
            try {
                GetFinanceAppsCageInfoRt _rt = new GetFinanceAppsCageInfoRt() {
                    pCompNo = pCompNo,
                    bCageCodeIn = pCageCodeIn,
                };
                GetFinanceAppsCageInfoRp _rp = __repository.GetFinanceAppsCageInfo(_rt);
                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    FinanceAppsCageList = new ObservableCollection<GetFinanceAppsCageInfoResult>(_rp.wLst);
                    SelectedFinanceAppsCage = FinanceAppsCageList.FirstOrDefault();
                } else {
                    if (FinanceAppsCageList != null) {
                        FinanceAppsCageList.Clear();
                    }
                }
            } finally {
                IsCageInfoGridBusy = false;
            }
        }

        private async void LoadTable(int pCompNo, string pCageCodeIn, int pageSize, int pageNum) {
            IsTableGridBusy = true;
            try {
                GetTableRp _rp = await __repository.GetTable(pCompNo, pCageCodeIn, null, null, "", pageSize, pageNum);
                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    TableList = new ObservableCollection<GetTableResult>(_rp.wLst);
                    SelectedTable = TableList.FirstOrDefault();
                    UcPagerVM1.RecordCount = TableList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (TableList != null) {
                        TableList.Clear();
                    }
                    UcPagerVM1.RecordCount = 0;
                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsTableGridBusy = false;
            }
        }

        private async void LoadTableDtl(string pTableCodeIn, int pageSize, int pageNum) {
            IsTableDtlGridBusy = true;
            try {
                GetTableDtl_ByTableCodeInRp _rp = await __repository.GetTableDtl_ByTableCodeIn(pTableCodeIn, pageSize, pageNum);
                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    TableDtlList = new ObservableCollection<GetTableDtl_ByTableCodeInResult>(_rp.wLst);
                    UcPagerVM2.RecordCount = TableDtlList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (TableDtlList != null) {
                        TableDtlList.Clear();
                    }
                    UcPagerVM2.RecordCount = 0;
                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsTableDtlGridBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }

        private void EditTable(GetTableResult pRecord) {
            if (pRecord == null)
                return;
            CreatePopup(typeof(TableTranView),
                "",
                new ModelBase() { bRowID = pRecord.RowID ?? 0, bData = pRecord.wCompNo },
                true,
                ActionType.EDIT);
        }


        private async void ReloadTableSummary(GetTableSummaryResult obj) {
            GetByRowIdRt _rt = new GetByRowIdRt() { bMainCompNo = obj.wCompNo, bMainCageCodeIn = obj.wCageCodeIn };
            GetTableSummary_ByCompNoRp _rp = await __repository.GetTableSummary_ByCompNo(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                GetTableSummary_ByCompNoResult _dbResult = _rp.wLst.FirstOrDefault();
                if (_dbResult != null && SelectedTableSummary != null) {
                    SelectedTableSummary.wAvailable = _dbResult.wAvailable;
                    SelectedTableSummary.wBooked = _dbResult.wBooked;
                    SelectedTableSummary.wOccupied = _dbResult.wOccupied;
                    RaisePropertyChanged("TableSummaryList");
                    //RaisePropertyChanged("SelectedTableSummary");
                    //重新加载该公司的貴賓枱

                    UcPagerVM1.PageNum = 1;
                    LoadFinanceAppsCage(SelectedTableSummary.wCompNo, SelectedTableSummary.wCageCodeIn);

                }

            }
        }

        #endregion private functions
    }
}