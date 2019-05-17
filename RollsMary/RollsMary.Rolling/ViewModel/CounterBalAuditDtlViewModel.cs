using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;


namespace RollsMary.Rolling.ViewModel {
    public class CounterBalAuditDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CounterBalAuditDtlViewModel>(TypeKey);
        }

        #region private properties
        private RollingRepository _repository = new RollingRepository();
        private ViewCounterBalAuditDtlMessage param = new ViewCounterBalAuditDtlMessage();
        #endregion private properties
        public CounterBalAuditDtlViewModel() {
            //set the status of ListView
            VisIOU = VisSpIOU = VisOpRolling = VisStChCard = VisStChOrder =
                VisRolling = VisStore = VisStCapCard = VisStCapOrder = VisCusStore = Visibility.Collapsed;
        }

        #region getters and setters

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

        private Visibility _VisIOU;
        public Visibility VisIOU { get { return _VisIOU; } set { Set(() => VisIOU, ref _VisIOU, value); } }

        private Visibility _VisSpIOU;
        public Visibility VisSpIOU { get { return _VisSpIOU; } set { Set(() => VisSpIOU, ref _VisSpIOU, value); } }

        private Visibility _VisOpRolling;
        public Visibility VisOpRolling { get { return _VisOpRolling; } set { Set(() => VisOpRolling, ref _VisOpRolling, value); } }

        private Visibility _VisStChCard;
        public Visibility VisStChCard { get { return _VisStChCard; } set { Set(() => VisStChCard, ref _VisStChCard, value); } }

        private Visibility _VisStChOrder;
        public Visibility VisStChOrder { get { return _VisStChOrder; } set { Set(() => VisStChOrder, ref _VisStChOrder, value); } }

        private Visibility _VisRolling;
        public Visibility VisRolling { get { return _VisRolling; } set { Set(() => VisRolling, ref _VisRolling, value); } }

        private Visibility _VisStore;
        public Visibility VisStore { get { return _VisStore; } set { Set(() => VisStore, ref _VisStore, value); } }

        private Visibility _VisStCapCard;
        public Visibility VisStCapCard { get { return _VisStCapCard; } set { Set(() => VisStCapCard, ref _VisStCapCard, value); } }

        private Visibility _VisStCapOrder;
        public Visibility VisStCapOrder { get { return _VisStCapOrder; } set { Set(() => VisStCapOrder, ref _VisStCapOrder, value); } }

        private Visibility _VisCusStore;
        public Visibility VisCusStore { get { return _VisCusStore; } set { Set(() => VisCusStore, ref _VisCusStore, value); } }

        private ObservableCollection<GetIOUTranForCounterResult> _IOUTranLst;
        public ObservableCollection<GetIOUTranForCounterResult> IOUTranLst { get { return _IOUTranLst; } set { Set(() => IOUTranLst, ref _IOUTranLst, value); } }

        private ObservableCollection<GetSpecialIOUTranForCounterResult> _SpIOUTranLst;
        public ObservableCollection<GetSpecialIOUTranForCounterResult> SpIOUTranLst { get { return _SpIOUTranLst; } set { Set(() => SpIOUTranLst, ref _SpIOUTranLst, value); } }

        private ObservableCollection<GetCapitalTranForCounterResult> _CapitalTranLst;
        public ObservableCollection<GetCapitalTranForCounterResult> CapitalTranLst { get { return _CapitalTranLst; } set { Set(() => CapitalTranLst, ref _CapitalTranLst, value); } }

        private ObservableCollection<GetOperateRollingForCounterResult> _OpRollingLst;

        public ObservableCollection<GetOperateRollingForCounterResult> OpRollingLst { get { return _OpRollingLst; } set { Set(() => OpRollingLst, ref _OpRollingLst, value); } }

        private ObservableCollection<GetRollTranDtlForCounterResult> _RollTranLst;

        public ObservableCollection<GetRollTranDtlForCounterResult> RollTranceLst { get { return _RollTranLst; } set { Set(() => RollTranceLst, ref _RollTranLst, value); } }

        private ObservableCollection<GetChipTranForCounterResult> _ChipTranLst;

        public ObservableCollection<GetChipTranForCounterResult> ChipTranLst { get { return _ChipTranLst; } set { Set(() => ChipTranLst, ref _ChipTranLst, value); } }

        private ObservableCollection<GetCustomerChipTranForCounterResult> _CusStoreLst;
        public ObservableCollection<GetCustomerChipTranForCounterResult> CusStoreLst { get { return _CusStoreLst; } set { Set(() => CusStoreLst, ref _CusStoreLst, value); } }

        #endregion getters and setters

        #region Commands
        //Run_ListViewExportCommand
        //private RelayCommand<object> _ExportCommand;

        //public RelayCommand<object> ExportCommand {
        //    get {
        //        if (_ExportCommand == null) {
        //            _ExportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
        //        }
        //        return _ExportCommand;
        //    }
        //}
        #endregion Commands

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COUNTERBALAUDITDTL;
            //@@ModuleTitle = Lang.txtDetailInfo;
            TitleName = Lang.txtDetailInfo;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetIOUTranForCounterResult":
        //            base.Base_ListViewExport<GetIOUTranForCounterResult>(pListView);
        //            break;
        //        case "GetSpecialIOUTranForCounterResult":
        //            base.Base_ListViewExport<GetSpecialIOUTranForCounterResult>(pListView);
        //            break;
        //        case "GetCapitalTranForCounterResult":
        //            base.Base_ListViewExport<GetCapitalTranForCounterResult>(pListView);
        //            break;
        //        case "GetOperateRollingForCounterResult":
        //            base.Base_ListViewExport<GetOperateRollingForCounterResult>(pListView);
        //            break;
        //        case "GetRollTranDtlForCounterResult":
        //            base.Base_ListViewExport<GetRollTranDtlForCounterResult>(pListView);
        //            break;
        //        case "GetChipTranForCounterResult":
        //            base.Base_ListViewExport<GetChipTranForCounterResult>(pListView);
        //            break;
        //        case "GetCustomerChipTranForCounterResult":
        //            base.Base_ListViewExport<GetCustomerChipTranForCounterResult>(pListView);
        //            break;
        //    }
        //}

        #endregion public functions

        #region private functions
        private void LoadData() {
            param = (ParamIn is ViewCounterBalAuditDtlMessage) ? (ViewCounterBalAuditDtlMessage)ParamIn : (ViewCounterBalAuditDtlMessage)ParamIn.bData;
            string _tranType = param.TranType;
            string _type = param.Type;
            int bPageNum = UcPagerVM.PageNum;
            int bPageSize = UcPagerVM.PageSize;
            string _currCode = param.CurrCode;
            switch (_type) {
                case "ChipB":
                    LoadChipBData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, "B", param.TranType, _currCode, bPageNum, bPageSize);
                    break;
                case "ChipI":
                    LoadChipIData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, "I", param.TranType, _currCode, bPageNum, bPageSize);
                    break;
                case "IOU":
                    LoadIOUTranData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, param.TranType, _currCode, bPageNum, bPageSize);
                    break;
                case "IOUO":
                    LoadSpIOUTranData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, "Y", param.TranType, _currCode, bPageNum, bPageSize);
                    break;
                case "Rolling":
                    LoadRollingData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, _currCode, bPageNum, bPageSize);
                    break;
                case "RollingO":
                    LoadOperateRollingData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, bPageNum, bPageSize);
                    break;
                case "CapitalS":
                case "CapitalF":
                case "CapitalY":
                case "CapitalM":
                case "CapitalG":
                case "ChipO":
                    LoadCapitalData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, param.Type, param.TranType, _currCode, bPageNum, bPageSize);
                    break;
                case "CustChipB":
                    LoadCusStoreData(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, param.PopDate, LoginInfo.wLineGrp, "TB", param.TranType, param.CurrCode, bPageNum, bPageSize);
                    break;
                default:
                    break;
            }
        }
        private async void LoadChipBData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pType, string pTranType, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetChipTranForCounterRt _rt = new GetChipTranForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, pType = pType, pTranType = pTranType, pCurrCode = pCurrCode, bPageNum = bPageNum, bPageSize = bPageSize };
                GetChipTranForCounterRp _u = await _repository.GetChipTranForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    ChipTranLst = new ObservableCollection<GetChipTranForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = ChipTranLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (ChipTranLst != null) {
                        ChipTranLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisStChCard = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadChipIData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pType, string pTranType, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetChipTranForCounterRt _rt = new GetChipTranForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, pType = pType, pTranType = pTranType, pCurrCode = pCurrCode, bPageNum = bPageNum, bPageSize = bPageSize };
                GetChipTranForCounterRp _u = await _repository.GetChipTranForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    ChipTranLst = new ObservableCollection<GetChipTranForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = ChipTranLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (ChipTranLst != null) {
                        ChipTranLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisStChOrder = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadIOUTranData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pTranType, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetIOUTranForCounterRt _rt = new GetIOUTranForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, pTranType = pTranType, pCurrCode = pCurrCode, bPageNum = bPageNum, bPageSize = bPageSize };
                GetIOUTranForCounterRp _u = await _repository.GetIOUTranForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    IOUTranLst = new ObservableCollection<GetIOUTranForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = IOUTranLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (IOUTranLst != null) {
                        IOUTranLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisIOU = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadSpIOUTranData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pType, string pTranType, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetSpecialIOUTranForCounterRt _rt = new GetSpecialIOUTranForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, pType = pType, pTranType = pTranType, pCurrCode = pCurrCode, bPageNum = bPageNum, bPageSize = bPageSize };
                GetSpecialIOUTranForCounterRp _u = await _repository.GetSpecialIOUTranForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    SpIOUTranLst = new ObservableCollection<GetSpecialIOUTranForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = SpIOUTranLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (SpIOUTranLst != null) {
                        SpIOUTranLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisSpIOU = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadRollingData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetRollTranDtlForCounterRt _rt = new GetRollTranDtlForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, pCurrCode = pCurrCode, bPageNum = bPageNum, bPageSize = bPageSize };
                GetRollTranDtlForCounterRp _u = await _repository.GetRollTranDtlForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    RollTranceLst = new ObservableCollection<GetRollTranDtlForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = RollTranceLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (RollTranceLst != null) {
                        RollTranceLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisRolling = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadOperateRollingData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetOperateRollingForCounterRt _rt = new GetOperateRollingForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, bPageNum = bPageNum, bPageSize = bPageSize };
                GetOperateRollingForCounterRp _u = await _repository.GetOperateRollingForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    OpRollingLst = new ObservableCollection<GetOperateRollingForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = OpRollingLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (OpRollingLst != null) {
                        OpRollingLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisOpRolling = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadCapitalData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pType, string pTranType, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                if (pType == "CapitalS") {
                    pType = "S";
                    VisStCapCard = Visibility.Visible;
                } else if (pType == "CapitalF") {
                    pType = "F";
                    VisStCapCard = Visibility.Visible;
                } else if (pType == "CapitalY") {
                    pType = "Y";
                    VisStCapCard = Visibility.Visible;
                } else if (pType == "CapitalM") {
                    pType = "M";
                    VisStCapOrder = Visibility.Visible;
                } else if (pType == "ChipO") {
                    pType = "O";
                    VisStore = Visibility.Visible;
                } else if (pType == "CapitalG") {
                    pType = "G";
                    VisStCapCard = Visibility.Visible;
                }
                GetCapitalTranForCounterRt _rt = new GetCapitalTranForCounterRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pDate = pDate, pLineGrp = pLineGrp, pType = pType, pTranType = pTranType, pCurrCode = pCurrCode, bPageNum = bPageNum, bPageSize = bPageSize };
                GetCapitalTranForCounterRp _u = await _repository.GetCapitalTranForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    CapitalTranLst = new ObservableCollection<GetCapitalTranForCounterResult>(_u.wList);
                    UcPagerVM.RecordCount = CapitalTranLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (CapitalTranLst != null) {
                        CapitalTranLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCusStoreData(int pCompNo, string pCageCodeIn, DateTime pDate, string pLineGrp, string pType, string pTranType, string pCurrCode, int bPageNum, int bPageSize) {
            IsBusy = true;
            try {
                GetCustomerChipTranForCounterRt _rt = new GetCustomerChipTranForCounterRt() {
                    pCompNo = pCompNo,
                    pCageCodeIn = pCageCodeIn,
                    pDate = pDate,
                    pLineGrp = pLineGrp,
                    pTranType = pTranType,
                    pType = pType,
                    pCurrCode = pCurrCode,
                    bPageNum = bPageNum,
                    bPageSize = bPageSize
                };
                GetCustomerChipTranForCounterRp _u = await _repository.GetCustomerChipTranForCounter(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    CusStoreLst = new ObservableCollection<GetCustomerChipTranForCounterResult>(_u.wLst);
                    UcPagerVM.RecordCount = CusStoreLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    if (CusStoreLst != null) {
                        CusStoreLst.Clear();
                    }

                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
                VisCusStore = Visibility.Visible;
            } finally {
                IsBusy = false;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        //Run_ListViewExportCommand
        //private async void OnExportCommand(object pListView) {
        //    IsBusy = true;
        //    if (pListView is ListView) {
        //        if (UcPagerVM.RecordCount > 0) {
        //            if (VisIOU == Visibility.Visible) {
        //                GetIOUTranForCounterRt _rt = new GetIOUTranForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, pLineGrp = LoginInfo.wLineGrp, pTranType = param.TranType,pCurrCode = param.CurrCode, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetIOUTranForCounterRp _u = await _repository.GetIOUTranForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetIOUTranForCounterResult>(pListView as ListView, _u.wList);
        //            }
        //            else if (VisStChOrder == Visibility.Visible || VisStChCard == Visibility.Visible || VisStore == Visibility.Visible) {
        //                GetChipTranForCounterRt _rt = new GetChipTranForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, pLineGrp = LoginInfo.wLineGrp, pType = param.Type, pTranType = param.TranType,pCurrCode = param.CurrCode, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetChipTranForCounterRp _u = await _repository.GetChipTranForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetChipTranForCounterResult>(pListView as ListView, _u.wList);
        //            }
        //            else if (VisStCapCard == Visibility.Visible || VisStCapOrder == Visibility.Visible) {
        //                GetCapitalTranForCounterRt _rt = new GetCapitalTranForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, pLineGrp = LoginInfo.wLineGrp, pType = param.Type, pTranType = param.TranType, pCurrCode = param.CurrCode, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetCapitalTranForCounterRp _u = await _repository.GetCapitalTranForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetCapitalTranForCounterResult>(pListView as ListView, _u.wList);
        //            }
        //            else if (VisRolling == Visibility.Visible) {
        //                GetRollTranDtlForCounterRt _rt = new GetRollTranDtlForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, pLineGrp = LoginInfo.wLineGrp, pCurrCode = param.CurrCode, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetRollTranDtlForCounterRp _u = await _repository.GetRollTranDtlForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetRollTranDtlForCounterResult>(pListView as ListView, _u.wList);
        //            }
        //            else if (VisSpIOU == Visibility.Visible) {
        //                GetSpecialIOUTranForCounterRt _rt = new GetSpecialIOUTranForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, pLineGrp = LoginInfo.wLineGrp, pType = param.Type, pTranType = param.TranType, pCurrCode = param.CurrCode, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetSpecialIOUTranForCounterRp _u = await _repository.GetSpecialIOUTranForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetSpecialIOUTranForCounterResult>(pListView as ListView, _u.wList);
        //            }
        //            else if (VisOpRolling == Visibility.Visible) {
        //                GetOperateRollingForCounterRt _rt = new GetOperateRollingForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetOperateRollingForCounterRp _u = await _repository.GetOperateRollingForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetOperateRollingForCounterResult>(pListView as ListView, _u.wList);
        //            }
        //            else if (VisCusStore == Visibility.Visible) {
        //                GetCustomerChipTranForCounterRt _rt = new GetCustomerChipTranForCounterRt() { pCompNo = LoginInfo.wCompNo, pDate = param.PopDate, pType = param.Type, pTranType = param.TranType, pCurrCode = param.CurrCode, bPageNum = 1, bPageSize = Int32.MaxValue };
        //                GetCustomerChipTranForCounterRp _u = await _repository.GetCustomerChipTranForCounter(_rt);
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetCustomerChipTranForCounterResult>(pListView as ListView, _u.wLst);
        //            }
        //        }
        //        else {
        //            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //        }

        //    }
        //    IsBusy = false;
        //}

        #endregion private functions

    }
}
