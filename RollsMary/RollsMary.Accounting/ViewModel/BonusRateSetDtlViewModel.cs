using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System;
using RollsMary.Share.Models;
using RollsMary.Base.ViewModel.UserControls;
using System.Windows;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;

namespace RollsMary.Accounting.ViewModel {
    public class BonusRateSetDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusRateSetDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository = new AccountingRepository();
        private string __curQueryType = "BONUS_ORIGINAL_PERCENT";
        private string __curQueryTypeByAgent = "BONUS_ORIGINAL_PERCENT_AGENT";
        private string __curYearMth = "";
        private string __curExpiryYearMth = "";
        #endregion

        #region Constructor
        public BonusRateSetDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BONUSRATESETDTL;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingConditionLstResult _rc = new GetAccountingConditionLstResult();
                _rc = (GetAccountingConditionLstResult)ParamIn.bData;
                __curYearMth = _rc.wEffectYearMth;
                __curExpiryYearMth = _rc.wExpiryYearMth;
                SetDtlTitleName(Lang.typeBONUSRATESETDTL_Core + ":" + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

                LoadCase();
                if (ParamIn.bActionType == ActionType.EDIT) {
                    LoadData();
                } else {
                    AccountingConditionList = new ObservableCollection<GetAccountingConditionResult>();
                    AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();
                    AccountingConditionByAgent = new ObservableCollection<GetAccountingConditionResult>();
                }
            }
            IsInitState = false;
            base.Preload();
        }

        #region ICommand
        private ICommand __cmdAddNew;
        public ICommand CmdAddNew {
            get {
                if (__cmdAddNew == null) {
                    __cmdAddNew = new RelayCommand(() => AddNewDtl());
                }
                return __cmdAddNew;
            }
        }
        #endregion 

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
                    //else {
                    //    Run_CloseCommand();
                    //}                    
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Bonus Rate Setting Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion



        #region getter and setter       

        private ObservableCollection<Option> __QueryCaseLst;
        public ObservableCollection<Option> QueryCaseLst {
            get { return this.__QueryCaseLst; }
            set {
                Set(() => QueryCaseLst, ref __QueryCaseLst, value);
                RaisePropertyChanged("QueryCaseLst");
            }
        }

        private string __SelectedQueryCase;
        public string SelectedQueryCase {
            get {
                return __SelectedQueryCase;
            }
            set {
                Set(() => SelectedQueryCase, ref __SelectedQueryCase, value);
            }
        }


        private decimal __wQueryValue;
        public decimal wQueryValue {
            get {
                return __wQueryValue;
            }
            set {
                Set(() => wQueryValue, ref __wQueryValue, value);
            }
        }

        private decimal __wResultValue;
        public decimal wResultValue {
            get {
                return __wResultValue;
            }
            set {
                Set(() => wResultValue, ref __wResultValue, value);
            }
        }

        private ObservableCollection<GetAccountingConditionResult> _AccountingConditionList;
        public ObservableCollection<GetAccountingConditionResult> AccountingConditionList {
            get {
                return _AccountingConditionList;
            }
            set {
                Set(() => AccountingConditionList, ref _AccountingConditionList, value);
            }
        }

        private ObservableCollection<GetAccountingConditionResult> _AccountingCondition;
        public ObservableCollection<GetAccountingConditionResult> AccountingCondition {
            get {
                return _AccountingCondition;
            }
            set {
                Set(() => AccountingCondition, ref _AccountingCondition, value);
            }
        }

        private ObservableCollection<GetAccountingConditionResult> _AccountingCondition_Temp;
        public ObservableCollection<GetAccountingConditionResult> AccountingCondition_Temp {
            get {
                return _AccountingCondition_Temp;
            }
            set {
                Set(() => AccountingCondition_Temp, ref _AccountingCondition_Temp, value);
            }
        }

        private ObservableCollection<GetAccountingConditionResult> _AccountingConditionByAgent;
        public ObservableCollection<GetAccountingConditionResult> AccountingConditionByAgent {
            get {
                return _AccountingConditionByAgent;
            }
            set {
                Set(() => AccountingConditionByAgent, ref _AccountingConditionByAgent, value);
            }
        }



        #endregion

        #region private function
        private void LoadCase() {
            QueryCaseLst = new ObservableCollection<Option>();
            QueryCaseLst.Add(new Option() { Title = Lang.txtEqualOrBelow, Key = "<=" });
            QueryCaseLst.Add(new Option() { Title = Lang.txtEqualOrAbove, Key = "=>" });
        }

        private void LoadData() {
            IsBusy = true;
            try {
                GetAccountingConditionRp _u = __repository.GetAccountingCondition(new GetAccountingConditionRt { pQueryType = __curQueryType, pEffectYearMth = __curYearMth, pExpiryYearMth = __curExpiryYearMth, pStatus = 'A' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    AccountingConditionList = new ObservableCollection<GetAccountingConditionResult>();
                    AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();
                    AccountingConditionByAgent = new ObservableCollection<GetAccountingConditionResult>();

                    foreach (GetAccountingConditionResult _rec in _u.wLst.Where(q => q.wQueryType == __curQueryType).OrderBy(s => s.wSeqNo)) {
                        GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                        _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                        _rc.wQueryValue_Real = Convert.ToDecimal(_rc.wQueryValue);
                        AccountingCondition.Add(_rc);
                    }

                    foreach (GetAccountingConditionResult _rec in _u.wLst.Where(q => q.wQueryType == __curQueryTypeByAgent).OrderBy(s => s.wSeqNo)) {
                        GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                        _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                        AccountingConditionByAgent.Add(_rc);
                    }

                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Condition Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;

            }
        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();

                //foreach (MiscRowItemModel _rec in AccountingMiscListByGroup.ToList()) {
                //    foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                //        _rc = new GetAccountingMiscResult();
                //        _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                //        _rc.RowID = _itemLst.wRid;
                //        _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                //        _rc.wCompNo = _rec.wCompNo;
                //        _rc.wYearMth = __curYearMth;
                //        _rc.wCurrCode = _itemLst.wCurrCode;
                //        _rc.wAmt = _itemLst.wAmt;
                //        _rc.wStatus = 'A';
                //        _rc.wCrtBy = (long)base.UpdateUserRid;
                //        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                //        _rc.wUpdby = (long)base.UpdateUserRid;
                //        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                //        _lst.Add(_rc);
                //    }
                //}

                SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingMiscRp _rp = __repository.SetAccountingMisc(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Bonus Rate Setting Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Bonus Rate Setting Details (Save)", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        private void AddNewDtl() {
            if (string.IsNullOrEmpty(SelectedQueryCase)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.txtBonusRateRolling)));
                return;
            } else if (wQueryValue <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.txtBonusRollingMulti)));
                return;
            } else if (wResultValue <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.txtPercentageSign)));
                return;
            }

            if (AccountingCondition == null) {
                AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();
            } else {
                foreach (GetAccountingConditionResult _rc in AccountingCondition.Where(q => q.RecordState != "D").ToList()) {
                    if (_rc.wQueryCase == "<=" && _rc.wQueryValue_Real >= wQueryValue) {
                        ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgRecordIsOverlayed)));
                        return;
                    } else if (_rc.wQueryCase == ">=" && _rc.wQueryValue_Real <= wQueryValue) {
                        ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgRecordIsOverlayed)));
                        return;
                    }
                }
            }

            //Add new Dtl List
            string _ShowDesc = "";
            _ShowDesc = SelectedQueryCase == "<=" ? Lang.txtValueEqualOrBelow : Lang.txtValueEqualOrAbove;
            _ShowDesc = string.Format(string.Concat(_ShowDesc), wQueryValue.ToString("#,##0.##") + "%");

            GetAccountingConditionResult _newItem = new GetAccountingConditionResult() {
                RecordState = "I",
                RowID = 0,
                wSeqNo = 0,
                wQueryType = __curQueryType,
                wQueryCase = SelectedQueryCase,
                wQueryValue = (wQueryValue / 100).ToString(),
                wQueryValue_Real = (wQueryValue / 100),
                wQueryDataType = "",
                wResultDataType = "",
                wResultParamName = "",
                wResultValue = wResultValue.ToString(),
                wEffectYearMth = __curYearMth,
                wExpiryYearMth = "",
                wDesc = _ShowDesc,
                wStatus = 'A',
                wCrtDt = DateTime.Now,
                wUpdDt = DateTime.Now,
                wCrtBy = (long)LoginInfo.wUserRid,
                wUpdBy = (long)LoginInfo.wUserRid
            };
            AccountingCondition.Add(_newItem);

            AccountingCondition_Temp = new ObservableCollection<GetAccountingConditionResult>();

            int _seqNo=0;
            foreach (GetAccountingConditionResult _rec in AccountingCondition.OrderByDescending(s => s.wQueryValue_Real)) {
                _seqNo++;
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                _rc.wSeqNo = _seqNo;
                AccountingCondition_Temp.Add(_rc);
            }

            // Clone Back
            AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();

            foreach (GetAccountingConditionResult _rec in AccountingCondition_Temp.OrderByDescending(s => s.wSeqNo)) {                
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);                
                AccountingCondition.Add(_rc);
            }
        }

        #endregion
    }
}
