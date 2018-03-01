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
using GalaSoft.MvvmLight.Command;
using System.Windows.Controls;
using System.Windows;

namespace RollsMary.Accounting.ViewModel {
    public class ExpDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MiscDtlViewModel>(TypeKey);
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
                SetDtlTitleName(Lang.typeEXPDTL_Core + ": " + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

                if (__curLocationGrp == "mac01") {
                    IsVisCard = Visibility.Visible;
                    IsVisWinLossDividends = Visibility.Visible;
                    IsVisWynnPointComm = Visibility.Visible;
                } else if (__curLocationGrp == "philip02") {
                    IsVisCard = Visibility.Collapsed;
                    IsVisWinLossDividends = Visibility.Collapsed;
                    IsVisWynnPointComm = Visibility.Collapsed;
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


        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_WinLoss;

        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_WinLoss {
            get { return _AccountingMiscTitle_WinLoss; }
            set {
                Set(() => AccountingMiscTitle_WinLoss, ref _AccountingMiscTitle_WinLoss, value);
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Tips;

        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Tips {
            get { return _AccountingMiscTitle_Tips; }
            set {
                Set(() => AccountingMiscTitle_Tips, ref _AccountingMiscTitle_Tips, value);
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Tips_Distribute;

        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Tips_Distribute {
            get { return _AccountingMiscTitle_Tips_Distribute; }
            set {
                Set(() => AccountingMiscTitle_Tips_Distribute, ref _AccountingMiscTitle_Tips_Distribute, value);
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Card;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Card {
            get { return _AccountingMiscTitle_Card; }
            set {
                Set(() => AccountingMiscTitle_Card, ref _AccountingMiscTitle_Card, value);
                RaisePropertyChanged("AccountingMiscTitle_Card");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_ExpenseCard;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_ExpenseCard {
            get { return _AccountingMiscTitle_ExpenseCard; }
            set {
                Set(() => AccountingMiscTitle_ExpenseCard, ref _AccountingMiscTitle_ExpenseCard, value);
                RaisePropertyChanged("AccountingMiscTitle_ExpenseCard");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_WynnPointComm;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_WynnPointComm {
            get { return _AccountingMiscTitle_WynnPointComm; }
            set {
                Set(() => AccountingMiscTitle_WynnPointComm, ref _AccountingMiscTitle_WynnPointComm, value);
                RaisePropertyChanged("AccountingMiscTitle_WynnPointComm");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_WinLossDividends;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_WinLossDividends {
            get { return _AccountingMiscTitle_WinLossDividends; }
            set {
                Set(() => AccountingMiscTitle_WinLossDividends, ref _AccountingMiscTitle_WinLossDividends, value);
                RaisePropertyChanged("AccountingMiscTitle_WinLossDividends");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscTitle_Other;
        public ObservableCollection<ExpRowItemModel> AccountingMiscTitle_Other {
            get { return _AccountingMiscTitle_Other; }
            set {
                Set(() => AccountingMiscTitle_Other, ref _AccountingMiscTitle_Other, value);
                RaisePropertyChanged("AccountingMiscTitle_Other");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_WinLoss;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_WinLoss {
            get { return _AccountingMiscList_WinLoss; }
            set {
                Set(() => AccountingMiscList_WinLoss, ref _AccountingMiscList_WinLoss, value);
                RaisePropertyChanged("AccountingMiscList_WinLoss");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Tips;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Tips {
            get { return _AccountingMiscList_Tips; }
            set {
                Set(() => AccountingMiscList_Tips, ref _AccountingMiscList_Tips, value);
                RaisePropertyChanged("AccountingMiscList_Tips");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Tips_Distribute;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Tips_Distribute {
            get { return _AccountingMiscList_Tips_Distribute; }
            set {
                Set(() => AccountingMiscList_Tips_Distribute, ref _AccountingMiscList_Tips_Distribute, value);
                RaisePropertyChanged("AccountingMiscList_Tips_Distribute");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Card;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Card {
            get { return _AccountingMiscList_Card; }
            set {
                Set(() => AccountingMiscList_Card, ref _AccountingMiscList_Card, value);
                RaisePropertyChanged("AccountingMiscList_Card");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_ExpenseCard;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_ExpenseCard {
            get { return _AccountingMiscList_ExpenseCard; }
            set {
                Set(() => AccountingMiscList_ExpenseCard, ref _AccountingMiscList_ExpenseCard, value);
                RaisePropertyChanged("AccountingMiscList_ExpenseCard");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_WynnPointComm;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_WynnPointComm {
            get { return _AccountingMiscList_WynnPointComm; }
            set {
                Set(() => AccountingMiscList_WynnPointComm, ref _AccountingMiscList_WynnPointComm, value);
                RaisePropertyChanged("AccountingMiscList_WynnPointComm");
            }
        }

        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_WinLossDividends;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_WinLossDividends {
            get { return _AccountingMiscList_WinLossDividends; }
            set {
                Set(() => AccountingMiscList_WinLossDividends, ref _AccountingMiscList_WinLossDividends, value);
                RaisePropertyChanged("AccountingMiscList_WinLossDividends");
            }
        }


        private ObservableCollection<ExpRowItemModel> _AccountingMiscList_Other;
        public ObservableCollection<ExpRowItemModel> AccountingMiscList_Other {
            get { return _AccountingMiscList_Other; }
            set {
                Set(() => AccountingMiscList_Other, ref _AccountingMiscList_Other, value);
                RaisePropertyChanged("AccountingMiscList_Other");
            }
        }

        private Visibility _IsVisCard = Visibility.Collapsed;
        public Visibility IsVisCard {
            get { return _IsVisCard; }
            set {
                Set(() => IsVisCard, ref _IsVisCard, value);
            }
        }

        private Visibility _IsVisWynnPointComm = Visibility.Collapsed;
        public Visibility IsVisWynnPointComm {
            get { return _IsVisWynnPointComm; }
            set {
                Set(() => IsVisWynnPointComm, ref _IsVisWynnPointComm, value);
            }
        }

        private Visibility _IsVisWinLossDividends = Visibility.Collapsed;
        public Visibility IsVisWinLossDividends {
            get { return _IsVisWinLossDividends; }
            set {
                Set(() => IsVisWinLossDividends, ref _IsVisWinLossDividends, value);
            }
        }

        #endregion

        #region private function        
        private void LoadData() {
            LoadMiscData();
            LoadMiscItemData();
            LoadMiscTitle_WinLoss();
            LoadMiscData_WinLoss();
            LoadMiscTitle_Tips();
            LoadMiscData_Tips();
            LoadMiscTitle_Tips_Distribute();
            LoadMiscData_Tips_Distribute();

            LoadMiscTitle_ExpenseCard();
            LoadMiscData_ExpenseCard();

            if (__curLocationGrp != "philip02") {
                LoadMiscTitle_WynnPointComm();
                LoadMiscData_WynnPointComm();
                LoadMiscTitle_Card();
                LoadMiscData_Card();
                LoadMiscTitle_WinLossDividends();
                LoadMiscData_WinLossDividends();
            }

            LoadMiscTitle_Other();
            LoadMiscData_Other();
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc Item Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
            }
        }

        private void LoadMiscTitle_WinLoss() {
            AccountingMiscTitle_WinLoss = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "WINLOSS").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_WinLoss.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        }

        /*private void OnExportMiscTitleWinLossCommand(object pListView) {
            if (pListView is ListView) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<ExpRowItemModel>(pListView as ListView);
            }
        }*/
        private void LoadMiscTitle_Tips() {
            AccountingMiscTitle_Tips = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "TIPS").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_Tips.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        }
        private void LoadMiscData_WinLoss() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "WINLOSS";
            AccountingMiscList_WinLoss = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();
                foreach (var comp in AccountingMiscTitle_WinLoss[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_WinLoss.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscData_Tips() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "TIPS";
            AccountingMiscList_Tips = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();
                foreach (var comp in AccountingMiscTitle_Tips[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_Tips.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscTitle_Tips_Distribute() {
            AccountingMiscTitle_Tips_Distribute = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "TIPS_DISTRIBUTE").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_Tips_Distribute.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadMiscData_Tips_Distribute() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "TIPS_DISTRIBUTE";
            AccountingMiscList_Tips_Distribute = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();
                foreach (var comp in AccountingMiscTitle_Tips_Distribute[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_Tips_Distribute.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscTitle_Card() {
            AccountingMiscTitle_Card = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "CARD").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_Card.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }

        private void LoadMiscTitle_WynnPointComm() {
            AccountingMiscTitle_WynnPointComm = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "WYNN_POINT_COMM").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_WynnPointComm.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadMiscData_Card() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "CARD";
            AccountingMiscList_Card = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();

                foreach (var comp in AccountingMiscTitle_Card[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_Card.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscTitle_ExpenseCard() {
            AccountingMiscTitle_ExpenseCard = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "EXPENSECARD").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_ExpenseCard.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadMiscData_ExpenseCard() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "EXPENSECARD";
            AccountingMiscList_ExpenseCard = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();

                foreach (var comp in AccountingMiscTitle_ExpenseCard[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_ExpenseCard.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscData_WynnPointComm() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "WYNN_POINT_COMM";
            AccountingMiscList_WynnPointComm = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();

                foreach (var comp in AccountingMiscTitle_WynnPointComm[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_WynnPointComm.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscTitle_WinLossDividends() {
            AccountingMiscTitle_WinLossDividends = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "WINLOSS_DIVIDENDS").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_WinLossDividends.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadMiscData_WinLossDividends() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "WINLOSS_DIVIDENDS";
            AccountingMiscList_WinLossDividends = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();

                foreach (var comp in AccountingMiscTitle_WinLossDividends[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_WinLossDividends.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadMiscTitle_Other() {
            AccountingMiscTitle_Other = new ObservableCollection<ExpRowItemModel>();
            var _grpLst = MiscLst.Where(q => q.wAccountingMiscItemType == "SALARY").ToList().GroupBy(x => new { x.wCompNo, x.wAccountingMiscItemRid, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wAccountingMiscItemRid = cl.First().wAccountingMiscItemRid,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new ExpColumnItemModel() { wCompNo = item.wCompNo, wCompName = "", wCurrCode = item.wCurrCode, wAccountingMiscItemRid = item.wAccountingMiscItemRid, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_Other.Add(new ExpRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadMiscData_Other() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "SALARY";
            AccountingMiscList_Other = new ObservableCollection<ExpRowItemModel>();
            ObservableCollection<ExpColumnItemModel> _titleColumns = new ObservableCollection<ExpColumnItemModel>();
            foreach (var item in MiscItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<ExpColumnItemModel>();

                foreach (var comp in AccountingMiscTitle_Other[0].CompList.Where(q => q.wAccountingMiscItemRid == item.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wAccountingMiscItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new ExpColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingMiscList_Other.Add(new ExpRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();

                foreach (ExpRowItemModel _rec in AccountingMiscList_WinLoss.ToList()) {
                    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                        _rc = new GetAccountingMiscResult();
                        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _dtlLst.wRid;
                        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                        _rc.wCompNo = _dtlLst.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wCurrCode = _dtlLst.wCurrCode;
                        _rc.wAmt = _dtlLst.wAmt;
                        _rc.wStatus = 'A';
                        _rc.wCrtBy = (long)base.UpdateUserRid;
                        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                }

                foreach (ExpRowItemModel _rec in AccountingMiscList_Tips.ToList()) {
                    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                        _rc = new GetAccountingMiscResult();
                        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _dtlLst.wRid;
                        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                        _rc.wCompNo = _dtlLst.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wCurrCode = _dtlLst.wCurrCode;
                        _rc.wAmt = _dtlLst.wAmt;
                        _rc.wStatus = 'A';
                        _rc.wCrtBy = (long)base.UpdateUserRid;
                        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                }

                foreach (ExpRowItemModel _rec in AccountingMiscList_Tips_Distribute.ToList()) {
                    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                        _rc = new GetAccountingMiscResult();
                        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _dtlLst.wRid;
                        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                        _rc.wCompNo = _dtlLst.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wCurrCode = _dtlLst.wCurrCode;
                        _rc.wAmt = _dtlLst.wAmt;
                        _rc.wStatus = 'A';
                        _rc.wCrtBy = (long)base.UpdateUserRid;
                        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                }
                if (__curLocationGrp == "mac01") {
                    foreach (ExpRowItemModel _rec in AccountingMiscList_Card.ToList()) {
                        foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _dtlLst.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _dtlLst.wCurrCode;
                            _rc.wAmt = _dtlLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }

                    foreach (ExpRowItemModel _rec in AccountingMiscList_WinLossDividends.ToList()) {
                        foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _dtlLst.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _dtlLst.wCurrCode;
                            _rc.wAmt = _dtlLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }

                    foreach (ExpRowItemModel _rec in AccountingMiscList_WynnPointComm.ToList()) {
                        foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _dtlLst.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _dtlLst.wCurrCode;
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

                foreach (ExpRowItemModel _rec in AccountingMiscList_ExpenseCard.ToList()) {
                    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                        _rc = new GetAccountingMiscResult();
                        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _dtlLst.wRid;
                        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                        _rc.wCompNo = _dtlLst.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wCurrCode = _dtlLst.wCurrCode;
                        _rc.wAmt = _dtlLst.wAmt;
                        _rc.wStatus = 'A';
                        _rc.wCrtBy = (long)base.UpdateUserRid;
                        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                }

                foreach (ExpRowItemModel _rec in AccountingMiscList_Other.ToList()) {
                    foreach (ExpColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                        _rc = new GetAccountingMiscResult();
                        _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _dtlLst.wRid;
                        _rc.wAccountingMiscItemRid = _dtlLst.wAccountingMiscItemRid;
                        _rc.wCompNo = _dtlLst.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wCurrCode = _dtlLst.wCurrCode;
                        _rc.wAmt = _dtlLst.wAmt;
                        _rc.wStatus = 'A';
                        _rc.wCrtBy = (long)base.UpdateUserRid;
                        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                }

                SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingMiscRp _rp = __repository.SetAccountingMisc(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details(Save)", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }


        #endregion
    }
}
