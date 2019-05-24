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
    public class IncomeDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IncomeDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository = new AccountingRepository();
        private string __curYearMth = "";
        private string __curLocationGrp = "";
        private string __curLocationGrpName = "";
        private string __curGrp = "INCOME";
        private string __showType = "";
        #endregion

        #region Constructor
        public IncomeDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.INCOMEDTL;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);

            if (ParamIn != null && ParamIn.bData != null) {
                __showType = ParamIn.bType;
                if (__showType == "LOCATION") {
                    GetAccountingIncomeLstResult _rc = new GetAccountingIncomeLstResult();
                    _rc = (GetAccountingIncomeLstResult)ParamIn.bData;
                    __curLocationGrp = _rc.wLocationGrp;
                    __curLocationGrpName = _rc.wLocationName + " - ";
                    __curYearMth = _rc.wYearMth;
                    IsVisGroup = Visibility.Collapsed;

                    IsVisWinLoss = Visibility.Visible;
                    IsVisTips = Visibility.Visible;
                    IsVisTipsDistribute = Visibility.Visible;
                    IsVisExpCard = Visibility.Visible;
                   

                    if (__curLocationGrp == "philip02") {
                        IsVisCard = Visibility.Collapsed;
                        IsVisOther = Visibility.Visible;
                        IsVisWinLossDividends = Visibility.Collapsed;
                        IsVisWynnPointComm = Visibility.Collapsed;
                    } else {
                        IsVisOther = Visibility.Collapsed;
                        IsVisCard = Visibility.Visible;
                        IsVisWynnPointComm = Visibility.Visible;
                        IsVisWinLossDividends = Visibility.Visible;
                    }

                } else {
                    GetAccountingIncomeLstByGrpResult _rc = new GetAccountingIncomeLstByGrpResult();
                    _rc = (GetAccountingIncomeLstByGrpResult)ParamIn.bData;
                    __curLocationGrp = "";
                    __curLocationGrpName = "";
                    __curYearMth = _rc.wYearMth;
                    IsVisGroup = Visibility.Visible;

                    IsVisWinLoss = Visibility.Collapsed;
                    IsVisTips = Visibility.Collapsed;
                    IsVisTipsDistribute = Visibility.Collapsed;
                    IsVisCard = Visibility.Collapsed;
                    IsVisExpCard = Visibility.Collapsed;
                    IsVisWinLossDividends = Visibility.Collapsed;
                    IsVisWynnPointComm = Visibility.Collapsed;
                    IsVisWinLossDividends = Visibility.Collapsed;
                    IsVisWynnPointComm = Visibility.Collapsed;
                    IsVisOther = Visibility.Collapsed;
                }
                SetDtlTitleName(Lang.typeINCOMEDTL_Core + ": " + __curLocationGrpName + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);
                LoadData();

                IsInitState = false;
                base.Preload();
            }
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Income Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion



        #region getter and setter       

        private List<GetAccountingIncomeResult> _IncomeLst;
        public List<GetAccountingIncomeResult> IncomeLst {
            get {
                return _IncomeLst;
            }
            set {
                Set(() => IncomeLst, ref _IncomeLst, value);
            }
        }

        private List<GetAccountingIncomeItemResult> _IncomeItemLst;
        public List<GetAccountingIncomeItemResult> IncomeItemLst {
            get {
                return _IncomeItemLst;
            }
            set {
                Set(() => IncomeItemLst, ref _IncomeItemLst, value);
            }
        }


        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_WinLoss;

        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_WinLoss {
            get { return _AccountingIncomeTitle_WinLoss; }
            set {
                Set(() => AccountingIncomeTitle_WinLoss, ref _AccountingIncomeTitle_WinLoss, value);
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_Tips;

        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_Tips {
            get { return _AccountingIncomeTitle_Tips; }
            set {
                Set(() => AccountingIncomeTitle_Tips, ref _AccountingIncomeTitle_Tips, value);
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_Tips_Distribute;

        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_Tips_Distribute {
            get { return _AccountingIncomeTitle_Tips_Distribute; }
            set {
                Set(() => AccountingIncomeTitle_Tips_Distribute, ref _AccountingIncomeTitle_Tips_Distribute, value);
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_Card;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_Card {
            get { return _AccountingIncomeTitle_Card; }
            set {
                Set(() => AccountingIncomeTitle_Card, ref _AccountingIncomeTitle_Card, value);
                RaisePropertyChanged("AccountingIncomeTitle_Card");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_ExpenseCard;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_ExpenseCard {
            get { return _AccountingIncomeTitle_ExpenseCard; }
            set {
                Set(() => AccountingIncomeTitle_ExpenseCard, ref _AccountingIncomeTitle_ExpenseCard, value);
                RaisePropertyChanged("AccountingIncomeTitle_ExpenseCard");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_WynnPointComm;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_WynnPointComm {
            get { return _AccountingIncomeTitle_WynnPointComm; }
            set {
                Set(() => AccountingIncomeTitle_WynnPointComm, ref _AccountingIncomeTitle_WynnPointComm, value);
                RaisePropertyChanged("AccountingIncomeTitle_WynnPointComm");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_WinLossDividends;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_WinLossDividends {
            get { return _AccountingIncomeTitle_WinLossDividends; }
            set {
                Set(() => AccountingIncomeTitle_WinLossDividends, ref _AccountingIncomeTitle_WinLossDividends, value);
                RaisePropertyChanged("AccountingIncomeTitle_WinLossDividends");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_Other;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_Other {
            get { return _AccountingIncomeTitle_Other; }
            set {
                Set(() => AccountingIncomeTitle_Other, ref _AccountingIncomeTitle_Other, value);
                RaisePropertyChanged("AccountingIncomeTitle_Other");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitleByGrp;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitleByGrp {
            get { return _AccountingIncomeTitleByGrp; }
            set {
                Set(() => AccountingIncomeTitleByGrp, ref _AccountingIncomeTitleByGrp, value);
                RaisePropertyChanged("AccountingIncomeTitleByGrp");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_WinLoss;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_WinLoss {
            get { return _AccountingIncomeList_WinLoss; }
            set {
                Set(() => AccountingIncomeList_WinLoss, ref _AccountingIncomeList_WinLoss, value);
                RaisePropertyChanged("AccountingIncomeList_WinLoss");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_Tips;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_Tips {
            get { return _AccountingIncomeList_Tips; }
            set {
                Set(() => AccountingIncomeList_Tips, ref _AccountingIncomeList_Tips, value);
                RaisePropertyChanged("AccountingIncomeList_Tips");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_Tips_Distribute;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_Tips_Distribute {
            get { return _AccountingIncomeList_Tips_Distribute; }
            set {
                Set(() => AccountingIncomeList_Tips_Distribute, ref _AccountingIncomeList_Tips_Distribute, value);
                RaisePropertyChanged("AccountingIncomeList_Tips_Distribute");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_Card;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_Card {
            get { return _AccountingIncomeList_Card; }
            set {
                Set(() => AccountingIncomeList_Card, ref _AccountingIncomeList_Card, value);
                RaisePropertyChanged("AccountingIncomeList_Card");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_ExpenseCard;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_ExpenseCard {
            get { return _AccountingIncomeList_ExpenseCard; }
            set {
                Set(() => AccountingIncomeList_ExpenseCard, ref _AccountingIncomeList_ExpenseCard, value);
                RaisePropertyChanged("AccountingIncomeList_ExpenseCard");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_WynnPointComm;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_WynnPointComm {
            get { return _AccountingIncomeList_WynnPointComm; }
            set {
                Set(() => AccountingIncomeList_WynnPointComm, ref _AccountingIncomeList_WynnPointComm, value);
                RaisePropertyChanged("AccountingIncomeList_WynnPointComm");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_WinLossDividends;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_WinLossDividends {
            get { return _AccountingIncomeList_WinLossDividends; }
            set {
                Set(() => AccountingIncomeList_WinLossDividends, ref _AccountingIncomeList_WinLossDividends, value);
                RaisePropertyChanged("AccountingIncomeList_WinLossDividends");
            }
        }


        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_Other;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_Other {
            get { return _AccountingIncomeList_Other; }
            set {
                Set(() => AccountingIncomeList_Other, ref _AccountingIncomeList_Other, value);
                RaisePropertyChanged("AccountingIncomeList_Other");
            }
        }
        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeListByGrp;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeListByGrp {
            get { return _AccountingIncomeListByGrp; }
            set {
                Set(() => AccountingIncomeListByGrp, ref _AccountingIncomeListByGrp, value);
                RaisePropertyChanged("AccountingIncomeListByGrp");
            }
        }

        private Visibility _IsVisWinLoss = Visibility.Collapsed;
        public Visibility IsVisWinLoss {
            get { return _IsVisWinLoss; }
            set {
                Set(() => IsVisWinLoss, ref _IsVisWinLoss, value);
            }
        }

        private Visibility _IsVisTips = Visibility.Collapsed;
        public Visibility IsVisTips {
            get { return _IsVisTips; }
            set {
                Set(() => IsVisTips, ref _IsVisTips, value);
            }
        }

        private Visibility _IsVisTipsDistribute = Visibility.Collapsed;
        public Visibility IsVisTipsDistribute {
            get { return _IsVisTipsDistribute; }
            set {
                Set(() => IsVisTipsDistribute, ref _IsVisTipsDistribute, value);
            }
        }

        private Visibility _IsVisCard = Visibility.Collapsed;
        public Visibility IsVisCard {
            get { return _IsVisCard; }
            set {
                Set(() => IsVisCard, ref _IsVisCard, value);
            }
        }

        private Visibility _IsVisExpCard = Visibility.Collapsed;
        public Visibility IsVisExpCard {
            get { return _IsVisExpCard; }
            set {
                Set(() => IsVisExpCard, ref _IsVisExpCard, value);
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
        private Visibility _IsVisOther = Visibility.Collapsed;
        public Visibility IsVisOther {
            get { return _IsVisOther; }
            set {
                Set(() => IsVisOther, ref _IsVisOther, value);
            }
        }

        private Visibility _IsVisGroup = Visibility.Collapsed;
        public Visibility IsVisGroup {
            get { return _IsVisGroup; }
            set {
                Set(() => IsVisGroup, ref _IsVisGroup, value);
            }
        }

        #endregion

        #region private function        
        private void LoadData() {
            LoadIncomeData();
            LoadIncomeItemData();
            if (__showType == "LOCATION") {
                LoadIncomeTitle_WinLoss();
                LoadIncomeData_WinLoss();
                LoadIncomeTitle_Tips();
                LoadIncomeData_Tips();
                LoadIncomeTitle_Tips_Distribute();
                LoadIncomeData_Tips_Distribute();
                LoadIncomeTitle_ExpenseCard();
                LoadIncomeData_ExpenseCard();

                if (__curLocationGrp != "philip02") {
                    LoadIncomeTitle_WynnPointComm();
                    LoadIncomeData_WynnPointComm();
                    LoadIncomeTitle_Card();
                    LoadIncomeData_Card();
                    LoadIncomeTitle_WinLossDividends();
                    LoadIncomeData_WinLossDividends();
                }

                LoadIncomeTitle_Other();
                LoadIncomeData_Other();
            } else {
                LoadIncomeTitleByGrp();
                LoadIncomeDataByGrp();
            }
        }

        private void LoadIncomeData() {
            IsBusy = true;
            try {
                IncomeLst = new List<GetAccountingIncomeResult>();
                GetAccountingIncomeRp _u = __repository.GetAccountingIncome(new GetAccountingIncomeRt { pLocationGrp = __curLocationGrp, pGroup = __curGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    IncomeLst = _u.wLst.ToList();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Income Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
            }
        }

        private void LoadIncomeItemData() {
            IsBusy = true;
            try {
                IncomeItemLst = new List<GetAccountingIncomeItemResult>();
                GetAccountingIncomeItemRp _u = __repository.GetAccountingIncomeItem(new GetAccountingIncomeItemRt { pLocationGrp = __curLocationGrp, pGroup = __curGrp, pYearMth = __curYearMth, pStatus = 'A' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    IncomeItemLst = _u.wLst.ToList();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Income Item Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
            }
        }

        private void LoadIncomeTitle_WinLoss() {
            AccountingIncomeTitle_WinLoss = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "WINLOSS").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_WinLoss.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        }

        /*private void OnExportIncomeTitleWinLossCommand(object pListView) {
            if (pListView is ListView) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<IncomeRowItemModel>(pListView as ListView);
            }
        }*/
        private void LoadIncomeTitle_Tips() {
            AccountingIncomeTitle_Tips = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "TIPS").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_Tips.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });

        }
        private void LoadIncomeData_WinLoss() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "WINLOSS";
            AccountingIncomeList_WinLoss = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                foreach (var comp in AccountingIncomeTitle_WinLoss[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_WinLoss.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeData_Tips() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "TIPS";
            AccountingIncomeList_Tips = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                foreach (var comp in AccountingIncomeTitle_Tips[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_Tips.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeTitle_Tips_Distribute() {
            AccountingIncomeTitle_Tips_Distribute = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "TIPS_DISTRIBUTE").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_Tips_Distribute.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadIncomeData_Tips_Distribute() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "TIPS_DISTRIBUTE";
            AccountingIncomeList_Tips_Distribute = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                foreach (var comp in AccountingIncomeTitle_Tips_Distribute[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_Tips_Distribute.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeTitle_Card() {
            AccountingIncomeTitle_Card = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "CARD").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_Card.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }

        private void LoadIncomeTitle_WynnPointComm() {
            AccountingIncomeTitle_WynnPointComm = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "WYNN_POINT_COMM").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_WynnPointComm.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadIncomeData_Card() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "CARD";
            AccountingIncomeList_Card = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();

                foreach (var comp in AccountingIncomeTitle_Card[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_Card.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeTitle_ExpenseCard() {
            AccountingIncomeTitle_ExpenseCard = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "EXPENSECARD").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_ExpenseCard.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadIncomeData_ExpenseCard() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "EXPENSECARD";
            AccountingIncomeList_ExpenseCard = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();

                foreach (var comp in AccountingIncomeTitle_ExpenseCard[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_ExpenseCard.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeData_WynnPointComm() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "WYNN_POINT_COMM";
            AccountingIncomeList_WynnPointComm = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();

                foreach (var comp in AccountingIncomeTitle_WynnPointComm[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_WynnPointComm.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeTitle_WinLossDividends() {
            AccountingIncomeTitle_WinLossDividends = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "WINLOSS_DIVIDENDS").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_WinLossDividends.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadIncomeData_WinLossDividends() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "WINLOSS_DIVIDENDS";
            AccountingIncomeList_WinLossDividends = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();

                foreach (var comp in AccountingIncomeTitle_WinLossDividends[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_WinLossDividends.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeTitle_Other() {
            AccountingIncomeTitle_Other = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "SALARY").ToList().GroupBy(x => new { x.wCompNo, x.wAccountingIncomeItemRid, x.wCurrCode, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wAccountingIncomeItemRid = cl.First().wAccountingIncomeItemRid,
                              wCurrCode = cl.First().wCurrCode,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = "", wCurrCode = item.wCurrCode, wAccountingIncomeItemRid = item.wAccountingIncomeItemRid, wSortSeq = item.wSortSeq });
            }
            AccountingIncomeTitle_Other.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadIncomeData_Other() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "SALARY";
            AccountingIncomeList_Other = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();

                foreach (var comp in AccountingIncomeTitle_Other[0].CompList.Where(q => q.wAccountingIncomeItemRid == item.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_Other.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeTitleByGrp() {
            AccountingIncomeTitleByGrp = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "SINGLE_COLUMN").ToList().GroupBy(x => new { x.wCompNo, x.wCurrCode })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCurrCode = cl.First().wCurrCode
                          }).ToList();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in _grpLst) {
                _titleColumns.Add(new IncomeColumnItemModel() { wCompNo = item.wCompNo, wCompName = "", wCurrCode = item.wCurrCode, wAccountingIncomeItemRid = 0, wSortSeq = 0 });
            }
            AccountingIncomeTitleByGrp.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }

        private void LoadIncomeDataByGrp() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "SINGLE_COLUMN";
            AccountingIncomeListByGrp = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wLocationGrp == "").OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                foreach (var comp in AccountingIncomeTitleByGrp[0].CompList.ToList().ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeListByGrp.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingIncomeResult> _lst = new List<GetAccountingIncomeResult>();
                GetAccountingIncomeResult _rc = new GetAccountingIncomeResult();
                if (__showType == "LOCATION") {
                    foreach (IncomeRowItemModel _rec in AccountingIncomeList_WinLoss.ToList()) {
                        foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingIncomeResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                    foreach (IncomeRowItemModel _rec in AccountingIncomeList_Tips.ToList()) {
                        foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingIncomeResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                    foreach (IncomeRowItemModel _rec in AccountingIncomeList_Tips_Distribute.ToList()) {
                        foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingIncomeResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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
                        foreach (IncomeRowItemModel _rec in AccountingIncomeList_Card.ToList()) {
                            foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                                _rc = new GetAccountingIncomeResult();
                                _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                                _rc.RowID = _dtlLst.wRid;
                                _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                        foreach (IncomeRowItemModel _rec in AccountingIncomeList_WinLossDividends.ToList()) {
                            foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                                _rc = new GetAccountingIncomeResult();
                                _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                                _rc.RowID = _dtlLst.wRid;
                                _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                        foreach (IncomeRowItemModel _rec in AccountingIncomeList_WynnPointComm.ToList()) {
                            foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                                _rc = new GetAccountingIncomeResult();
                                _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                                _rc.RowID = _dtlLst.wRid;
                                _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                    foreach (IncomeRowItemModel _rec in AccountingIncomeList_ExpenseCard.ToList()) {
                        foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingIncomeResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                    foreach (IncomeRowItemModel _rec in AccountingIncomeList_Other.ToList()) {
                        foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingIncomeResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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
                } else {
                    foreach (IncomeRowItemModel _rec in AccountingIncomeListByGrp.ToList()) {
                        foreach (IncomeColumnItemModel _dtlLst in _rec.CompList.ToList()) {
                            _rc = new GetAccountingIncomeResult();
                            _rc.RecordState = _dtlLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _dtlLst.wRid;
                            _rc.wAccountingIncomeItemRid = _dtlLst.wAccountingIncomeItemRid;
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

                SetAccountingIncomeRt _rt = new SetAccountingIncomeRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingIncomeRp _rp = __repository.SetAccountingIncome(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Income. Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Income. Details(Save)", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }


        #endregion
    }
}
