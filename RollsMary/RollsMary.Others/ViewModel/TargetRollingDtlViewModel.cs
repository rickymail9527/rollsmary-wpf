using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class TargetRollingDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TargetRollingDtlViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository __repository;
        #endregion private properties

        #region Constructor
        public TargetRollingDtlViewModel(IOthersRepository repository) {
            __repository = repository;
        }
        #endregion Constructor

        #region getters and setters

        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _delGrid;
            }
        }

        private ICommand _addGrid;
        public ICommand addGrid {
            get {
                if (_addGrid == null) {
                    _addGrid = new RelayCommand<object>((param) => AddData(param));
                }
                return _addGrid;
            }
        }

        private decimal _wTargetAmt;
        public decimal wTargetAmt {
            get {
                return this._wTargetAmt;
            }
            set {
                Set(() => wTargetAmt, ref _wTargetAmt, value);
            }
        }

        private bool _IsActivated;
        public bool IsActivated {
            get {
                return _IsActivated;
            }
            set {
                Set(() => IsActivated, ref _IsActivated, value);
            }
        }

        private UcDateViewModel _UcDateViewVM;
        public UcDateViewModel UcDateViewVM {
            get {
                if (_UcDateViewVM == null) {
                    _UcDateViewVM = new UcDateViewModel();
                    _UcDateViewVM.HasAllYearMthLst = _UcDateViewVM.IsShowDate = _UcDateViewVM.IsShowDateText = _UcDateViewVM.IsShowTime = _UcDateViewVM.IsShowYear = false;
                    _UcDateViewVM.IsShowYearMth = true;
                    _UcDateViewVM.wYearMthText = Lang.wYearMth;
                    //_UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                    _UcDateViewVM.PropertyChanged += _wYearMth_PropertyChanged;

                }
                return _UcDateViewVM;
            }
            set {
                Set(() => UcDateViewVM, ref _UcDateViewVM, value);
            }
        }


        //private ObservableCollection<GetTargetRollingResult> _GetTargetRollingResult;
        //public ObservableCollection<GetTargetRollingResult> GetTargetRollingResult {
        //    get {
        //        if (_GetTargetRollingResult == null) {
        //            _GetTargetRollingResult = new ObservableCollection<GetTargetRollingResult>();
        //        }
        //        return _GetTargetRollingResult;
        //    }
        //    set {
        //        Set(() => GetTargetRollingResult, ref _GetTargetRollingResult, value);
        //    }
        //}
        private DataList<GetTargetRollingResult> _GetTargetRollingResult = new DataList<OthersService.GetTargetRollingResult>();
        public DataList<GetTargetRollingResult> GetTargetRollingResult {
            get { return _GetTargetRollingResult; }
            set {
                Set(() => GetTargetRollingResult, ref _GetTargetRollingResult, value);

            }
        }
        private DataList<SetTargetRollingResult> _SetTargetRollingResult;
        public DataList<SetTargetRollingResult> SetTargetRollingResult {
            get {
                if (_SetTargetRollingResult == null)
                    _SetTargetRollingResult = new DataList<OthersService.SetTargetRollingResult>();
                return _SetTargetRollingResult;
            }
            set {
                Set(() => SetTargetRollingResult, ref _SetTargetRollingResult, value);
            }
        }

        private DataList<SetTargetRollingResult> _SetDeleteTargetRollingResult;

        public DataList<SetTargetRollingResult> SetDeleteTargetRollingResult {
            get {
                if (_SetDeleteTargetRollingResult == null)
                    _SetDeleteTargetRollingResult = new DataList<OthersService.SetTargetRollingResult>();
                return _SetDeleteTargetRollingResult;
            }
            set {
                Set(() => SetDeleteTargetRollingResult, ref _SetDeleteTargetRollingResult, value);
            }
        }


        #endregion getters and setters

        #region Command
        #endregion Command

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TARGETROLLINGDTL;
            SetDtlTitleName(Lang.typeTARGETROLLINGDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            UcDateViewVM.wIsEnabled = false;
            Set_CommandEnable(CommandLst.SaveCommand, true, false);
            Set_CommandEnable(CommandLst.DelCommand, true, false);
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                Set_CommandEnable(CommandLst.DelCommand, false);
                UcDateViewVM.wIsEnabled = true;
            }
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcDateViewVM.wYearMth)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wYearMth));
                return false;
                //} else if (SetTargetRollingResult.Any(x => x.wCompNo == 0)) {
            } else if (GetTargetRollingResult.Any(x => x.wCageCodeIn == "")) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCompNo));
                return false;
            } else if (GetTargetRollingResult.Any(x => x.wTargetAmt == 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wTargetAmt));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        //Delete All Records with Same wYearMth
        public override void Run_DelCommand() {
            //foreach (SetTargetRollingResult DelItem in SetDeleteTargetRollingResult) {
            //    SetTargetRollingResult.Add(DelItem);
            //}

            foreach (GetTargetRollingResult item in GetTargetRollingResult) {
                if (item.RowID == 0) item.RowID = -1;
                item.RecordState = "D";
                item.wStatus = 'T';
                // item.wIsActivated = false;
            }
            SaveData();
            base.Run_DelCommand();
        }



        #endregion public function

        #region private Function
        private void LoadData() {
            if (ParamIn.bActionType == ActionType.INSERT) {
                LoadTargetRolling(UcDateViewVM.wYearMth);
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                UcDateViewVM.wYearMth = (ParamIn.bData as GetTargetRollingResult).wYearMth;
                LoadTargetRolling((ParamIn.bData as GetTargetRollingResult).wYearMth);
            }

        }

        private void LoadTargetRolling(string wYearMth) {
            GetTargetRollingRp _rp = __repository.GetTargetRolling(new GetTargetRollingRt { pYearMth = UcDateViewVM.wYearMth });

            GetTargetRollingResult = new DataList<GetTargetRollingResult>(_rp.wLst);

            //SetTargetRollingResult = new DataList<OthersService.SetTargetRollingResult>();
            //foreach (GetTargetRollingResult item in _rp.wLst) {
            //    SetTargetRollingResult.Add(new OthersService.SetTargetRollingResult {
            //        wCompNo = item.wCompNo,
            //        wCageCodeIn = item.wCageCodeIn,
            //        wStatus = item.wStatus,
            //        wTargetAmt = item.wTargetAmt,
            //        wUpdBy = item.wUpdBy,
            //        wUpdDt = item.wUpdDt,
            //        wYearMth = item.wYearMth,
            //        RowID = item.RowID,
            //        RecordState = "U"//,
            //        //wIsActivated = item.wStatus == 'A'
            //    });
            //}
        }

        private void SaveData() {
            foreach (GetTargetRollingResult item in GetTargetRollingResult) {
                item.wUpdDt = DateTime.Now;
                item.wUpdBy = Convert.ToInt64(LoginInfo.wUserRid);
                var tempCompNo = Share.Global.OptionLst.CageLst.Options.Where(q => q.Key == item.wCageCodeIn).FirstOrDefault();
                item.wCompNo = tempCompNo != null ? tempCompNo.wCompNo : 0;
            }

            SetTargetRollingRp _u = __repository.SetTargetRolling(new SetTargetRollingRt() {
                pGetTargetRolling_Lst = GetTargetRollingResult.GetChange().ToArray()

            });
            if (_u.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);

            }

            //foreach (SetTargetRollingResult DelItem in SetDeleteTargetRollingResult) {
            //    SetTargetRollingResult.Add(DelItem);
            //}

            //SetTargetRollingRt _rt = new SetTargetRollingRt() {

            //    pLst = SetTargetRollingResult.GetChange().Where(x => x.RowID != -1).ToArray()
            //};

            //SetTargetRollingRp _rtn = __repository.SetTargetRolling(_rt);
            //if (_rtn.msg == "OK") {
            //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //    base.Run_CloseCommand();
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);

            //}
        }

        private void DelData(object param) {
            GetTargetRollingResult item = param as GetTargetRollingResult;

            if (item.RowID == 0) item.RowID = -1;
            item.RecordState = "D";
            item.wStatus = 'T';

            //SetDeleteTargetRollingResult.Add(item);

            GetTargetRollingResult.Remove(item);
        }

        private void AddData(object param) {
            GetTargetRollingResult.Add(new OthersService.GetTargetRollingResult {
                wYearMth = UcDateViewVM.wYearMth,
                wUpdBy = Convert.ToInt64(LoginInfo.wUserRid),
                wUpdDt = DateTime.Now,
                wStatus = 'A',
                //wIsActivated = true,
                wTargetAmt = 0,
                RecordState = "I",
                wCompNo = 0,
                wCageCodeIn = "",
                RowID = 0
            });
        }

        void _wYearMth_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    LoadTargetRolling(UcDateViewVM.wYearMth);
                    break;

            }
        }
        #endregion private Function
    }
}
