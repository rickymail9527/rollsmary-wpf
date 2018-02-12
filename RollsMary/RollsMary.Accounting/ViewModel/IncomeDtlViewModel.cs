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
        #endregion

        #region Constructor
        public IncomeDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.INCOMEDTL;
            SetDtlTitleName(Lang.typeINCOMEDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingIncomeLstResult _rc = new GetAccountingIncomeLstResult();
                _rc = (GetAccountingIncomeLstResult)ParamIn.bData;
                __curLocationGrp = _rc.wLocationGrp;
                __curYearMth = _rc.wYearMth;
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

        /* private RelayCommand<object> __exportIncomeTitleWinLossCommand;

         public RelayCommand<object> ExportIncomeTitleWinLossCommand {
             get {
                 if (__exportIncomeTitleWinLossCommand == null) {
                     __exportIncomeTitleWinLossCommand = new RelayCommand<object>((pListView) => OnExportIncomeTitleWinLossCommand(pListView));
                 }
                 return __exportIncomeTitleWinLossCommand;
             }
         }*/

        #endregion

        #region private function        
        private void LoadData() {
            LoadIncomeData();
            LoadIncomeItemData();
            LoadIncomeTitle_WinLoss();            
            LoadIncomeData_WinLoss();
            LoadIncomeTitle_Tips();
            LoadIncomeData_Tips();
            LoadIncomeTitle_Tips_Distribute();
            LoadIncomeData_Tips_Distribute();
        }

        private void LoadIncomeData() {
            IsBusy = true;
            try {
                IncomeLst = new List<GetAccountingIncomeResult>();
                GetAccountingIncomeRp _u = __repository.GetAccountingIncome(new GetAccountingIncomeRt { pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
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
                GetAccountingIncomeItemRp _u = __repository.GetAccountingIncomeItem(new GetAccountingIncomeItemRt { pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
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
        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingIncomeResult> _lst = new List<GetAccountingIncomeResult>();
                GetAccountingIncomeResult _rc = new GetAccountingIncomeResult();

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

                foreach (IncomeRowItemModel _rec in AccountingIncomeList_Tips_Distribute .ToList()) {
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
