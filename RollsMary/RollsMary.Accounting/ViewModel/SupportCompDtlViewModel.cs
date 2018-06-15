using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Accounting.ViewModel {
    public class SupportCompDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SupportCompDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository = new AccountingRepository();
        private string __curYearMth = "";
        private string __curLocationGrp = "";
        private string __curGrp = "CENTRE_SUPPORT";
        #endregion

        #region Constructor
        public SupportCompDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ACCOUNTINGSUPPORTCOMPDTL;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);

            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingIncomeLstResult _rc = new GetAccountingIncomeLstResult();
                _rc = (GetAccountingIncomeLstResult)ParamIn.bData;
                __curLocationGrp = _rc.wLocationGrp;
                __curYearMth = _rc.wYearMth;
                //if (__curLocationGrp == "mac01") {
                //    IsVisCard = Visibility.Visible;
                //    IsVisWinLossDividends = Visibility.Visible;
                //}
                //else if (__curLocationGrp == "philip02") {
                //    IsVisCard = Visibility.Collapsed;
                //    IsVisWinLossDividends = Visibility.Collapsed;
                //}
                SetDtlTitleName(Lang.typeACCOUNTINGSUPPORTCOMPDTL_Core + ": " + _rc.wLocationName + " - " + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);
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


        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_TipsWaterFreq;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_TipsWaterFreq {
            get { return _AccountingIncomeTitle_TipsWaterFreq; }
            set {
                Set(() => AccountingIncomeTitle_TipsWaterFreq, ref _AccountingIncomeTitle_TipsWaterFreq, value);
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_TipsWaterFreq;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_TipsWaterFreq {
            get { return _AccountingIncomeList_TipsWaterFreq; }
            set {
                Set(() => AccountingIncomeList_TipsWaterFreq, ref _AccountingIncomeList_TipsWaterFreq, value);
                RaisePropertyChanged("AccountingIncomeList_TipsWaterFreq");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeTitle_TipsWater;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeTitle_TipsWater {
            get { return _AccountingIncomeTitle_TipsWater; }
            set {
                Set(() => AccountingIncomeTitle_TipsWater, ref _AccountingIncomeTitle_TipsWater, value);
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_TipsWater;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_TipsWater {
            get { return _AccountingIncomeList_TipsWater; }
            set {
                Set(() => AccountingIncomeList_TipsWater, ref _AccountingIncomeList_TipsWater, value);
                RaisePropertyChanged("AccountingIncomeList_TipsWater");
            }
        }

        private ObservableCollection<IncomeRowItemModel> _AccountingIncomeList_SingleColumn;
        public ObservableCollection<IncomeRowItemModel> AccountingIncomeList_SingleColumn {
            get { return _AccountingIncomeList_SingleColumn; }
            set {
                Set(() => AccountingIncomeList_SingleColumn, ref _AccountingIncomeList_SingleColumn, value);
                RaisePropertyChanged("AccountingIncomeList_SingleColumn");
            }
        }
        #endregion

        #region private function        
        private void LoadData() {
            LoadIncomeData();
            LoadIncomeItemData();
            LoadIncomeTitle_TipsWater();
            LoadIncomeData_TipsWater();
            LoadIncomeTitle_TipsWaterFreq();
            LoadIncomeData_TipsWaterFreq();
            LoadIncomeData_SingleColumn();

        }

        private void LoadIncomeData() {
            IsBusy = true;
            try {
                IncomeLst = new List<GetAccountingIncomeResult>();
                GetAccountingIncomeRp _u = __repository.GetAccountingIncome(new GetAccountingIncomeRt { pLocationGrp = __curLocationGrp, pGroup = __curGrp, pYearMth = __curYearMth, pStatus = 'A' });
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

        private void LoadIncomeTitle_TipsWater() {
            AccountingIncomeTitle_TipsWater = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "TIPS_WATER").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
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
            AccountingIncomeTitle_TipsWater.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }

        private void LoadIncomeData_TipsWater() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "TIPS_WATER";
            AccountingIncomeList_TipsWater = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                foreach (var comp in AccountingIncomeTitle_TipsWater[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_TipsWater.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private void LoadIncomeData_SingleColumn() {
            string _currCode = "";
            decimal _value = 0;
            long _rid = 0;
            string _type = "SINGLE_COLUMN";
            AccountingIncomeList_SingleColumn = new ObservableCollection<IncomeRowItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type && (q.wItemCd == "CAGE_CENTRE_OVERSEA_CARD" || q.wItemCd == "VIP_OVERSEA_TOUR")).OrderBy(s => s.wSeqNo)) {
                ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                _currCode = "";
                _value = 0;
                _rid = 0;
                if (IncomeLst.Where(q => q.wAccountingIncomeItemRid == item.RowID).Any()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemRid == item.RowID).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wAccountingIncomeItemRid == item.RowID).Select(s => s.RowID).FirstOrDefault();
                    _currCode = IncomeLst.Where(q => q.wAccountingIncomeItemRid == item.RowID).Select(s => s.wCurrCode).FirstOrDefault();
                    //  _strFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = 0, wAccountingIncomeItemRid = item.RowID, wCompName = "", wCurrCode = _currCode, wAmt = _value });
                }
                AccountingIncomeList_SingleColumn.Add(new IncomeRowItemModel() { wItemCName = item.wItemCName, CompList = _titleColumns });
            }

        }


        private void LoadIncomeTitle_TipsWaterFreq() {
            AccountingIncomeTitle_TipsWaterFreq = new ObservableCollection<IncomeRowItemModel>();
            var _grpLst = IncomeLst.Where(q => q.wAccountingIncomeItemType == "TIPS_WATER_FREQ").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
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
            AccountingIncomeTitle_TipsWaterFreq.Add(new IncomeRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }

        private void LoadIncomeData_TipsWaterFreq() {
            decimal _value = 0;
            long _rid = 0;
            string _type = "TIPS_WATER_FREQ";
            AccountingIncomeList_TipsWaterFreq = new ObservableCollection<IncomeRowItemModel>();
            ObservableCollection<IncomeColumnItemModel> _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
            foreach (var item in IncomeItemLst.Where(q => q.wType == _type).OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<IncomeColumnItemModel>();
                foreach (var comp in AccountingIncomeTitle_TipsWaterFreq[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = IncomeLst.Where(q => q.wAccountingIncomeItemType == _type && q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.wAmt).FirstOrDefault();
                    _rid = IncomeLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingIncomeItemRid == item.RowID && q.wCurrCode == comp.wCurrCode).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new IncomeColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingIncomeItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wAmt = _value });
                }
                AccountingIncomeList_TipsWaterFreq.Add(new IncomeRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }


        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingIncomeResult> _lst = new List<GetAccountingIncomeResult>();
                GetAccountingIncomeResult _rc = new GetAccountingIncomeResult();

                foreach (IncomeRowItemModel _rec in AccountingIncomeList_TipsWaterFreq.ToList()) {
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

                foreach (IncomeRowItemModel _rec in AccountingIncomeList_TipsWater.ToList()) {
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

                foreach (IncomeRowItemModel _rec in AccountingIncomeList_SingleColumn.ToList()) {
                    foreach (IncomeColumnItemModel _itemLst in _rec.CompList.ToList()) {
                        _rc = new GetAccountingIncomeResult();
                        _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _itemLst.wRid;
                        _rc.wAccountingIncomeItemRid = _itemLst.wAccountingIncomeItemRid;
                        _rc.wCompNo = _itemLst.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wCurrCode = _itemLst.wCurrCode;
                        _rc.wAmt = _itemLst.wAmt;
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