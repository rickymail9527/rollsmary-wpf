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
    public class CompSalaryDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompSalaryDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository = new AccountingRepository();
        private string __curYearMth = "";
        private string __curLocationGrp = "";
        private string __curGrp = "STAFF_SALARY";
        #endregion

        #region Constructor
        public CompSalaryDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COMPSALARYDTL;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);

            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingMiscLstResult _rc = new GetAccountingMiscLstResult();
                _rc = (GetAccountingMiscLstResult)ParamIn.bData;
                __curLocationGrp = _rc.wLocationGrp;
                __curYearMth = _rc.wYearMth;
                SetDtlTitleName(Lang.typeCOMPSALARYDTL_Core + ": " + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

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

        private ObservableCollection<MiscRowItemModel> _AccountingMiscTitle_StaffSalary;
        public ObservableCollection<MiscRowItemModel> AccountingMiscTitle_StaffSalary {
            get { return _AccountingMiscTitle_StaffSalary; }
            set {
                Set(() => AccountingMiscTitle_StaffSalary, ref _AccountingMiscTitle_StaffSalary, value);
                RaisePropertyChanged("AccountingMiscTitle_StaffSalary");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscList_StaffSalary;
        public ObservableCollection<MiscRowItemModel> AccountingMiscList_StaffSalary {
            get { return _AccountingMiscList_StaffSalary; }
            set {
                Set(() => AccountingMiscList_StaffSalary, ref _AccountingMiscList_StaffSalary, value);
                RaisePropertyChanged("AccountingMiscList_StaffSalary");
            }
        }
        #endregion

        #region private function        
        private void LoadData() {
            LoadMiscData();
            LoadMiscItemData();

            LoadMiscTitle_StaffSalary();
            LoadMiscData_StaffSalary();
        }

        private void LoadMiscData() {
            IsBusy = true;
            try {
                MiscLst = new List<GetAccountingMiscResult>();
                GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pLocationGrp = __curLocationGrp, pGroup = __curGrp, pYearMth = __curYearMth, pStatus = 'A' });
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

        private void LoadMiscTitle_StaffSalary() {
            AccountingMiscTitle_StaffSalary = new ObservableCollection<MiscRowItemModel>();
            var _grpLst = MiscLst.ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                          .Select(cl => new {
                              wCompNo = cl.First().wCompNo,
                              wCompName = cl.First().wCompName,
                              wCurrCode = cl.First().wCurrCode,
                              wRollType = cl.First().wRollType,
                              wSortSeq = cl.First().wSortSeq
                          }).ToList();
            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
            foreach (var item in _grpLst.OrderBy(s => s.wSortSeq)) {
                _titleColumns.Add(new MiscColumnItemModel() { wCompNo = item.wCompNo, wCompName = item.wCompName, wCurrCode = item.wCurrCode, wRollType = item.wRollType, wSortSeq = item.wSortSeq });
            }
            AccountingMiscTitle_StaffSalary.Add(new MiscRowItemModel() { wItemRid = 0, CompList = _titleColumns });
        }
        private void LoadMiscData_StaffSalary() {
            decimal _value = 0;
            long _rid = 0;

            AccountingMiscList_StaffSalary = new ObservableCollection<MiscRowItemModel>();
            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
            foreach (var item in MiscItemLst.OrderBy(s => s.wSeqNo)) {
                _titleColumns = new ObservableCollection<MiscColumnItemModel>();

                foreach (var comp in AccountingMiscTitle_StaffSalary[0].CompList.OrderBy(s => s.wSortSeq).ToList()) {
                    _value = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.wAmt).FirstOrDefault();
                    _rid = MiscLst.Where(q => q.wCompNo == comp.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == comp.wCurrCode && q.wRollType == comp.wRollType).Select(s => s.RowID).FirstOrDefault();
                    _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = comp.wCompNo, wAccountingMiscItemRid = item.RowID, wCompName = comp.wCompName, wCurrCode = comp.wCurrCode, wRollType = comp.wRollType, wAmt = _value });
                }
                AccountingMiscList_StaffSalary.Add(new MiscRowItemModel() { wItemRid = item.RowID, wItemCName = item.wItemCName, CompList = _titleColumns });
            }
        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();

                foreach (MiscRowItemModel _rec in AccountingMiscList_StaffSalary.ToList()) {
                    foreach (MiscColumnItemModel _dtlLst in _rec.CompList.ToList()) {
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