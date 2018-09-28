using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class ExpDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository = new AccountingRepository();
        private string __curYearMth = "";
        private string __curLocationGrp = "";
        private string __curGrp = "EXPENSE";
        #endregion

        #region Constructor
        public ExpDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPDTL;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);


            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingMiscLstResult _rc = new GetAccountingMiscLstResult();
                _rc = (GetAccountingMiscLstResult)ParamIn.bData;
                __curLocationGrp = _rc.wLocationGrp;
                __curYearMth = _rc.wYearMth;
                SetDtlTitleName(Lang.typeEXPDTL_Core + ": " + _rc.wLocationName + " - " + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

                if (__curLocationGrp != "philip02") {
                    IsVisExpense = Visibility.Visible;
                    //IsVisRolling = Visibility.Visible;
                    IsVisCommission = Visibility.Visible;
                    IsVisSingleCol = Visibility.Visible;
                    IsVisCurrency = Visibility.Collapsed;
                } else {
                    IsVisExpense = Visibility.Collapsed;                    
                    IsVisCommission = Visibility.Collapsed;
                    IsVisSingleCol = Visibility.Collapsed;
                    IsVisCurrency = Visibility.Visible;
                    IsVisRolling = Visibility.Visible;
                }

                LoadData();
            }
            IsInitState = false;
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveData(PageActionType);
                if (isNoError) {
                    if (PageActionType == ActionType.INSERT) {
                        PageActionType = ActionType.EDIT;
                    }
                    LoadData();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion



        #region getter and setter       
        private Visibility _IsVisExpense = Visibility.Collapsed;
        public Visibility IsVisExpense {
            get { return _IsVisExpense; }
            set {
                Set(() => IsVisExpense, ref _IsVisExpense, value);
            }
        }

        private Visibility _IsVisRolling = Visibility.Collapsed;
        public Visibility IsVisRolling {
            get { return _IsVisRolling; }
            set {
                Set(() => IsVisRolling, ref _IsVisRolling, value);
            }
        }

        private Visibility _IsVisCommission = Visibility.Collapsed;
        public Visibility IsVisCommission {
            get { return _IsVisCommission; }
            set {
                Set(() => IsVisCommission, ref _IsVisCommission, value);
            }
        }

        private Visibility _IsVisCurrency = Visibility.Collapsed;
        public Visibility IsVisCurrency {
            get { return _IsVisCurrency; }
            set {
                Set(() => IsVisCurrency, ref _IsVisCurrency, value);
            }
        }

        private Visibility _IsVisSingleCol = Visibility.Collapsed;
        public Visibility IsVisSingleCol {
            get { return _IsVisSingleCol; }
            set {
                Set(() => IsVisSingleCol, ref _IsVisSingleCol, value);
            }
        }

        private List<GetAccountingMiscResult> _MiscLst;
        public List<GetAccountingMiscResult> MiscLst {
            get {
                return _MiscLst;
            }
            set {
                Set(() => MiscLst, ref _MiscLst, value);
            }
        }

        private List<GetAccountingMiscItemResult> _MiscItemLst;
        public List<GetAccountingMiscItemResult> MiscItemLst {
            get {
                return _MiscItemLst;
            }
            set {
                Set(() => MiscItemLst, ref _MiscItemLst, value);
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Expense;

        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Expense {
            get { return _AccountingMiscTitle_Expense; }
            set {
                Set(() => AccountingMiscTitle_Expense, ref _AccountingMiscTitle_Expense, value);
                RaisePropertyChanged("AccountingMiscTitle_Expense");
            }
        }


        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Expense;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Expense {
            get { return _AccountingMiscList_Expense; }
            set {
                Set(() => AccountingMiscList_Expense, ref _AccountingMiscList_Expense, value);
                RaisePropertyChanged("AccountingMiscList_Expense");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Rolling;

        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Rolling {
            get { return _AccountingMiscTitle_Rolling; }
            set {
                Set(() => AccountingMiscTitle_Rolling, ref _AccountingMiscTitle_Rolling, value);
                RaisePropertyChanged("AccountingMiscTitle_Rolling");
            }
        }


        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Rolling;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Rolling {
            get { return _AccountingMiscList_Rolling; }
            set {
                Set(() => AccountingMiscList_Rolling, ref _AccountingMiscList_Rolling, value);
                RaisePropertyChanged("AccountingMiscList_Rolling");
            }
        }
        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Commission;

        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Commission {
            get { return _AccountingMiscTitle_Commission; }
            set {
                Set(() => AccountingMiscTitle_Commission, ref _AccountingMiscTitle_Commission, value);
                RaisePropertyChanged("AccountingMiscTitle_Rolling");
            }
        }


        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Commission;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Commission {
            get { return _AccountingMiscList_Commission; }
            set {
                Set(() => AccountingMiscList_Commission, ref _AccountingMiscList_Commission, value);
                RaisePropertyChanged("AccountingMiscList_Commission");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Currency;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Currency {
            get { return _AccountingMiscTitle_Currency; }
            set {
                Set(() => AccountingMiscTitle_Currency, ref _AccountingMiscTitle_Currency, value);
                RaisePropertyChanged("AccountingMiscTitle_Currency");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Currency;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Currency {
            get { return _AccountingMiscList_Currency; }
            set {
                Set(() => AccountingMiscList_Currency, ref _AccountingMiscList_Currency, value);
                RaisePropertyChanged("AccountingMiscList_Currency");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_SingleColumn;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_SingleColumn {
            get { return _AccountingMiscTitle_SingleColumn; }
            set {
                Set(() => AccountingMiscTitle_SingleColumn, ref _AccountingMiscTitle_SingleColumn, value);
                RaisePropertyChanged("AccountingMiscTitle_SingleColumn");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_SingleColumn;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_SingleColumn {
            get { return _AccountingMiscList_SingleColumn; }
            set {
                Set(() => AccountingMiscList_SingleColumn, ref _AccountingMiscList_SingleColumn, value);
                RaisePropertyChanged("AccountingMiscList_SingleColumn");
            }
        }

        #endregion

        #region private function        
        private void LoadData() {
            LoadMiscData();
            LoadMiscItemData();

            if (__curLocationGrp != "philip02") {
                //LoadMiscTitle_Expense();
                //LoadMiscData_Expense();
                //LoadMiscTitle_Rolling();
                //LoadMiscData_Rolling();
                //LoadMiscTitle_Commission();
                //LoadMiscData_Commission();
                LoadMiscTitle_SingleColumn();
                LoadMiscData_SingleColumn();
            } else {
                //LoadMiscTitle_Rolling();
                //LoadMiscData_Rolling();
                LoadMiscTitle_Currency();
                LoadMiscData_Currency();
            }
        }

        private void LoadMiscData() {
            IsBusy = true;
            try {
                MiscLst = new List<GetAccountingMiscResult>();
                GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pLocationGrp = __curLocationGrp, pGroup = __curGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    MiscLst = _u.wLst.ToList();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Expense Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
            }
        }

        private void LoadMiscItemData() {
            IsBusy = true;
            try {
                MiscItemLst = new List<GetAccountingMiscItemResult>();
                GetAccountingMiscItemRp _u = __repository.GetAccountingMiscItem(new GetAccountingMiscItemRt { pLocationGrp = __curLocationGrp, pGroup = __curGrp, pYearMth = __curYearMth, pStatus = 'A' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    MiscItemLst = _u.wLst.ToList();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Expense Item Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
            }
        }

        //private void LoadMiscTitle_Expense() {
        //    AccountingMiscTitle_Expense = new ObservableCollection<ExpRowItemModel>();
        //    var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "EXPENSE").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
        //                  .Select(cl => new {
        //                      wCompNo = cl.First().wCompNo,
        //                      wCompName = cl.First().wCompName,
        //                      wCurrCode = cl.First().wCurrCode,
        //                      wRollType = cl.First().wRollType,
        //                      wSortSeq = cl.First().wSortSeq
        //                  }).ToList();
        //    ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //    foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
        //        _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wRollType = item.wRollType, wSortSeq = item.wSortSeq });
        //    }
        //    AccountingMiscTitle_Expense.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        //}

        private void LoadMiscData_Expense() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "EXPENSE";
            AccountingMiscList_Expense = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();
                foreach (var comp in AccountingMiscTitle_Expense[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wRollType = comp.wRollType, wAmt = _value });
                }
                AccountingMiscList_Expense.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        //private void LoadMiscTitle_Rolling() {
        //    AccountingMiscTitle_Rolling = new ObservableCollection<ExpRowItemModel>();
        //    var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "ROLLING").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
        //                  .Select(cl => new {
        //                      wCompNo = cl.First().wCompNo,
        //                      wCompName = cl.First().wCompName,
        //                      wCurrCode = cl.First().wCurrCode,
        //                      wRollType = cl.First().wRollType,
        //                      wSortSeq = cl.First().wSortSeq
        //                  }).ToList();
        //    ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //    foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
        //        _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wRollType = item.wRollType, wSortSeq = item.wSortSeq });
        //    }
        //    AccountingMiscTitle_Rolling.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        //}

        //private void LoadMiscData_Rolling() {
        //    decimal _value = 0;
        //    long _rid = 0;
        //    string _type = "ROLLING";
        //    AccountingMiscList_Rolling = new ObservableCollection<ExpRowItemModel>();
        //    ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //    foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
        //        _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //        foreach (var comp in AccountingMiscTitle_Rolling[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
        //            _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.wAmt).FirstOrDefault();
        //            _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.RowID).FirstOrDefault();
        //            _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wRollType = comp.wRollType, wAmt = _value });
        //        }
        //        AccountingMiscList_Rolling.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
        //    }
        //}

        //private void LoadMiscTitle_Commission() {
        //    AccountingMiscTitle_Commission = new ObservableCollection<ExpRowItemModel>();
        //    var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "COMMISSION").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
        //                  .Select(cl => new {
        //                      wCompNo = cl.First().wCompNo,
        //                      wCompName = cl.First().wCompName,
        //                      wCurrCode = cl.First().wCurrCode,
        //                      wRollType = cl.First().wRollType,
        //                      wSortSeq = cl.First().wSortSeq
        //                  }).ToList();
        //    ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //    foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
        //        _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wRollType = item.wRollType, wSortSeq = item.wSortSeq });
        //    }
        //    AccountingMiscTitle_Commission.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        //}
        //private void LoadMiscData_Commission() {
        //    decimal _value = 0;
        //    long _rid = 0;
        //    string _type = "COMMISSION";
        //    AccountingMiscList_Commission = new ObservableCollection<ExpRowItemModel>();
        //    ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //    foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
        //        _titleColumns = new ObservableCollection<ExpColumnItemModel>();
        //        foreach (var comp in AccountingMiscTitle_Commission[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
        //            _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.wAmt).FirstOrDefault();
        //            _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.RowID).FirstOrDefault();
        //            _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wRollType = comp.wRollType, wAmt = _value });
        //        }
        //        AccountingMiscList_Commission.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
        //    }
        //}

        private void LoadMiscTitle_Currency() {
            AccountingMiscTitle_Currency = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "CURRENCY").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wRollType = cl.First().wRollType,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wRollType = item.wRollType, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_Currency.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        }
        private void LoadMiscTitle_SingleColumn() {
            AccountingMiscTitle_SingleColumn = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "SINGLE_COLUMN").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wRollType = cl.First().wRollType,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wRollType = item.wRollType, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_SingleColumn.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        }

        private void LoadMiscData_SingleColumn() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "SINGLE_COLUMN";
            AccountingMiscList_SingleColumn = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();
                foreach (var comp in AccountingMiscTitle_SingleColumn[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wRollType = comp.wRollType, wAmt = _value });
                }
                AccountingMiscList_SingleColumn.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }


        private void LoadMiscData_Currency() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "CURRENCY";
            AccountingMiscList_Currency = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();
                foreach (var comp in AccountingMiscTitle_Currency[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wRollType = comp.wRollType, wAmt = _value });
                }
                AccountingMiscList_Currency.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }


        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();
                if (__curLocationGrp != "philip02") {                    
                    //foreach (ExpRowItemModel _rec in AccountingMiscList_Expense.ToList()) {
                    //    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                    //        _rc = new GetAccountingMiscResult();
                    //        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                    //        _rc.RowID = _dtlLst.wRid;
                    //        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                    //        _rc.wCompNo = _dtlLst.wCompNo;
                    //        _rc.wYearMth = __curYearMth;
                    //        _rc.wCurrCode = _dtlLst.wCurrCode;
                    //        _rc.wRollType = _dtlLst.wRollType;
                    //        _rc.wAmt = _dtlLst.wAmt;
                    //        _rc.wStatus = 'A';
                    //        _rc.wCrtBy = (long)base.UpdateUserRid;
                    //        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    //        _rc.wUpdby = (long)base.UpdateUserRid;
                    //        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    //        _lst.Add(_rc);
                    //    }
                    //}
                    /*
                    foreach (ExpRowItemModel _rec in AccountingMiscList_Rolling.ToList()) {
                        foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _dtlLst.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _dtlLst.wCurrCode;
                            _rc.wRollType = _dtlLst.wRollType;
                            _rc.wAmt = _dtlLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }
                    */
                    //foreach (ExpRowItemModel _rec in AccountingMiscList_Commission.ToList()) {
                    //    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                    //        _rc = new GetAccountingMiscResult();
                    //        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                    //        _rc.RowID = _dtlLst.wRid;
                    //        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                    //        _rc.wCompNo = _dtlLst.wCompNo;
                    //        _rc.wYearMth = __curYearMth;
                    //        _rc.wCurrCode = _dtlLst.wCurrCode;
                    //        _rc.wRollType = _dtlLst.wRollType;
                    //        _rc.wAmt = _dtlLst.wAmt;
                    //        _rc.wStatus = 'A';
                    //        _rc.wCrtBy = (long)base.UpdateUserRid;
                    //        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    //        _rc.wUpdby = (long)base.UpdateUserRid;
                    //        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    //        _lst.Add(_rc);
                    //    }
                    //}
                    foreach (ExpRowItemModel _rec in AccountingMiscList_SingleColumn.ToList()) {
                        foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _dtlLst.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _dtlLst.wCurrCode;
                            _rc.wRollType = _dtlLst.wRollType;
                            _rc.wAmt = _dtlLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }
                } else {
                    // Rolling
                    //foreach (ExpRowItemModel _rec in AccountingMiscList_Rolling.ToList()) {
                    //    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                    //        _rc = new GetAccountingMiscResult();
                    //        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                    //        _rc.RowID = _dtlLst.wRid;
                    //        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                    //        _rc.wCompNo = _dtlLst.wCompNo;
                    //        _rc.wYearMth = __curYearMth;
                    //        _rc.wCurrCode = _dtlLst.wCurrCode;
                    //        _rc.wRollType = _dtlLst.wRollType;
                    //        _rc.wAmt = _dtlLst.wAmt;
                    //        _rc.wStatus = 'A';
                    //        _rc.wCrtBy = (long)base.UpdateUserRid;
                    //        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    //        _rc.wUpdby = (long)base.UpdateUserRid;
                    //        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    //        _lst.Add(_rc);
                    //    }
                    //}
                    // Currency
                    foreach (ExpRowItemModel _rec in AccountingMiscList_Currency.ToList()) {
                        foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _dtlLst.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _dtlLst.wCurrCode;
                            _rc.wRollType = _dtlLst.wRollType;
                            _rc.wAmt = _dtlLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }
                }
                SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingMiscRp _rp = __repository.SetAccountingMisc(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Exp. Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Exp. Details(Save)", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        #endregion
    }
}
