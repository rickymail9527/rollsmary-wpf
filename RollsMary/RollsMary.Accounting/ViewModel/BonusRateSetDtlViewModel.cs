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
            Set_CommandEnable(CommandLst.DelCommand, false);

            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingConditionLstResult _rc = new GetAccountingConditionLstResult();
                _rc = (GetAccountingConditionLstResult)ParamIn.bData;
                __curYearMth = _rc.wEffectYearMth;
                __curExpiryYearMth = _rc.wExpiryYearMth;
                SetDtlTitleName(Lang.typeBONUSRATESETDTL_Core + ": " + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

                LoadCase();
                LoadAgentShare();
                AccountingCondition_Remove = new ObservableCollection<GetAccountingConditionResult>();
                AccountingConditionByAgent_Remove = new ObservableCollection<GetAccountingConditionResult>();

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

        #region DelCommand
        private ICommand __delGrid;
        public ICommand delGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return __delGrid;
            }
        }
        private void DelData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bType = "" });
        }

        private ICommand __delGridAgentShare;
        public ICommand delGridAgentShare {
            get {
                if (__delGridAgentShare == null) {
                    __delGridAgentShare = new RelayCommand<object>((param) => DelAgentShareData(param));
                }
                return __delGridAgentShare;
            }
        }
        private void DelAgentShareData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bType = "AGENT" });
        }
        #endregion

        #region AddCommand
        private ICommand __cmdAddNew;
        public ICommand CmdAddNew {
            get {
                if (__cmdAddNew == null) {
                    __cmdAddNew = new RelayCommand(() => AddNewDtl());
                }
                return __cmdAddNew;
            }
        }

        private ICommand __cmdAddNewAgentShare;
        public ICommand CmdAddNewAgentShare {
            get {
                if (__cmdAddNewAgentShare == null) {
                    __cmdAddNewAgentShare = new RelayCommand(() => AddNewAgentShareDtl());
                }
                return __cmdAddNewAgentShare;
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

        private ObservableCollection<Option> __AgentShareLst;
        public ObservableCollection<Option> AgentShareLst {
            get { return this.__AgentShareLst; }
            set {
                Set(() => AgentShareLst, ref __AgentShareLst, value);
                RaisePropertyChanged("AgentShareLst");
            }
        }

        private string __SelectedAgentShare;
        public string SelectedAgentShare {
            get {
                return __SelectedAgentShare;
            }
            set {
                Set(() => SelectedAgentShare, ref __SelectedAgentShare, value);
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

        private decimal __wResultValue_AgentShare;
        public decimal wResultValue_AgentShare {
            get {
                return __wResultValue_AgentShare;
            }
            set {
                Set(() => wResultValue_AgentShare, ref __wResultValue_AgentShare, value);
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

        private ObservableCollection<GetAccountingConditionResult> _AccountingCondition_Remove;
        public ObservableCollection<GetAccountingConditionResult> AccountingCondition_Remove {
            get {
                return _AccountingCondition_Remove;
            }
            set {
                Set(() => AccountingCondition_Remove, ref _AccountingCondition_Remove, value);
            }
        }

        private ObservableCollection<GetAccountingConditionResult> _AccountingConditionByAgent_Remove;
        public ObservableCollection<GetAccountingConditionResult> AccountingConditionByAgent_Remove {
            get {
                return _AccountingConditionByAgent_Remove;
            }
            set {
                Set(() => AccountingConditionByAgent_Remove, ref _AccountingConditionByAgent_Remove, value);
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
            QueryCaseLst.Add(new Option() { Title = Lang.txtEqualOrAbove, Key = ">=" });
        }

        private async void LoadAgentShare() {
            IsBusy = true;
            try {
                AgentShareLst = new ObservableCollection<Option>();
                GetAccountingAgentShareRp _u = await __repository.GetAccountingAgentShareAsync(new GetAccountingAgentShareRt { pAgentCodeIn = "" });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    foreach (GetAccountingAgentShareResult _rc in _u.wLst.OrderBy(s => s.wAgentCode_Display).ToList()) {
                        AgentShareLst.Add(new Option() { Title = _rc.wAgentCode_Display, Key = _rc.wAgentCodeIn });
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Condition Details(Load Agent Share)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
            }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                GetAccountingConditionRp _u = __repository.GetAccountingCondition(new GetAccountingConditionRt { pQueryType = __curQueryType, pEffectYearMth = __curYearMth, pExpiryYearMth = __curExpiryYearMth, pStatus = 'A' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    AccountingConditionList = new ObservableCollection<GetAccountingConditionResult>();
                    AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();
                    AccountingConditionByAgent = new ObservableCollection<GetAccountingConditionResult>();

                    foreach (GetAccountingConditionResult _rec in _u.wLst.Where(q => q.wQueryType == __curQueryType).OrderByDescending(s => s.wSeqNo)) {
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            ModelBase _param = new ModelBase();

            switch (_actionType) {

                case ActionType.DELETE:
                    DeleteRec(pParam);
                    break;

                default:
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }
        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingConditionResult> _lst = new List<GetAccountingConditionResult>();
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();

                foreach (GetAccountingConditionResult _rec in AccountingCondition.ToList()) {
                    _rc = new GetAccountingConditionResult();

                    _rc.RecordState = (_rec.RowID == 0 && _rec.RecordState != "D") ? "I" : ((_rec.RowID > 0 && _rec.RecordState == "D") ? "D" : "N");
                    _rc.RowID = _rec.RowID;
                    _rc.wSeqNo = _rec.wSeqNo;
                    _rc.wQueryType = _rec.wQueryType;
                    _rc.wQueryCase = _rec.wQueryCase;
                    _rc.wQueryValue = _rec.wQueryValue;
                    _rc.wQueryDataType = _rec.wQueryDataType;
                    _rc.wResultParamName = _rec.wResultParamName;
                    _rc.wResultValue = _rec.wResultValue;
                    _rc.wResultDataType = _rec.wResultDataType;
                    _rc.wEffectYearMth = _rec.wEffectYearMth;
                    _rc.wExpiryYearMth = _rec.wExpiryYearMth;
                    _rc.wDesc = _rec.wDesc;
                    _rc.wStatus = 'A';
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _lst.Add(_rc);
                }

                foreach (GetAccountingConditionResult _rec in AccountingConditionByAgent.ToList()) {
                    _rc = new GetAccountingConditionResult();

                    _rc.RecordState = (_rec.RowID == 0 && _rec.RecordState != "D") ? "I" : ((_rec.RowID > 0 && _rec.RecordState == "D") ? "D" : "N");
                    _rc.RowID = _rec.RowID;
                    _rc.wSeqNo = _rec.wSeqNo;
                    _rc.wQueryType = _rec.wQueryType;
                    _rc.wQueryCase = _rec.wQueryCase;
                    _rc.wQueryValue = _rec.wQueryValue;
                    _rc.wQueryDataType = _rec.wQueryDataType;
                    _rc.wResultParamName = _rec.wResultParamName;
                    _rc.wResultValue = _rec.wResultValue;
                    _rc.wResultDataType = _rec.wResultDataType;
                    _rc.wEffectYearMth = _rec.wEffectYearMth;
                    _rc.wExpiryYearMth = _rec.wExpiryYearMth;
                    _rc.wDesc = _rec.wDesc;
                    _rc.wStatus = 'A';
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _lst.Add(_rc);
                }

                foreach (GetAccountingConditionResult _rec in AccountingCondition_Remove.ToList()) {
                    _rc = new GetAccountingConditionResult();
                    _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                    _rc.wStatus = 'A';
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _lst.Add(_rc);
                }

                foreach (GetAccountingConditionResult _rec in AccountingConditionByAgent_Remove.ToList()) {
                    _rc = new GetAccountingConditionResult();
                    _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                    _rc.wStatus = 'A';
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _lst.Add(_rc);
                }

                SetAccountingConditionRt _rt = new SetAccountingConditionRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingConditionRp _rp = __repository.SetAccountingCondition(_rt);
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
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.global_msgInfoFieldInputMissing), string.Concat(Lang.txtBonusRateRolling)));
                return;
            } else if (wQueryValue <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.global_msgInfoFieldInputMissing), string.Concat(Lang.txtBonusRateRolling)));
                return;
            } 
            /*else if (wResultValue <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.global_msgInfoFieldInputMissing), string.Concat(Lang.txtBonusRate)));
                return;
            }*/

            if (AccountingCondition == null) {
                AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();
            } else {
                decimal _value = Math.Round(wQueryValue / 100, 4);

                if (AccountingCondition.Where(q => q.RecordState != "D" && q.wQueryValue_Real == _value).Any()) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgRecordIsOverlayed)));
                    return;
                } else if (AccountingCondition.Where(q => q.RecordState != "D" && q.wQueryCase == "<=" && SelectedQueryCase == ">=" && q.wQueryValue_Real > _value).Any()) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgRecordIsOverlayed)));
                    return;
                } else if (AccountingCondition.Where(q => q.RecordState != "D" && q.wQueryCase == ">=" && SelectedQueryCase == "<=" && q.wQueryValue_Real < _value).Any()) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgRecordIsOverlayed)));
                    return;
                }
            }

            //Add new Dtl List
            //string _ShowDesc = "";
            // _ShowDesc = SelectedQueryCase == "<=" ? Lang.txtValueEqualOrBelow : Lang.txtValueEqualOrAbove;
            //_ShowDesc = string.Format(string.Concat(_ShowDesc), wQueryValue.ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%");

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
                wResultValue = (wResultValue / 100).ToString(),
                wEffectYearMth = __curYearMth,
                wExpiryYearMth = "",
                wDesc = "",
                wStatus = 'A',
                wCrtDt = DateTime.Now,
                wUpdDt = DateTime.Now,
                wCrtBy = (long)LoginInfo.wUserRid,
                wUpdBy = (long)LoginInfo.wUserRid
            };
            AccountingCondition.Add(_newItem);

            AccountingCondition_Temp = new ObservableCollection<GetAccountingConditionResult>();

            int _seqNo = 0;
            foreach (GetAccountingConditionResult _rec in AccountingCondition.Where(q => q.wQueryCase == "<=").OrderBy(s => s.wQueryValue_Real)) {
                _seqNo++;
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                _rc.wSeqNo = _seqNo;
                AccountingCondition_Temp.Add(_rc);
            }

            foreach (GetAccountingConditionResult _rec in AccountingCondition.Where(q => q.wQueryCase == ">=").OrderBy(s => s.wQueryValue_Real)) {
                _seqNo++;
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                _rc.wSeqNo = _seqNo;
                AccountingCondition_Temp.Add(_rc);
            }

            string _ShowDesc = "";
            int _maxDecimalPlace = 0;
            decimal _upperboundValue = 0;
            decimal _lowerboundValue = 0;
            decimal _diffValue = 0;

            if (AccountingCondition_Temp.Where(q => q.wQueryCase == ">=").Select(s => BitConverter.GetBytes(decimal.GetBits((s.wQueryValue_Real * 100) / 1.000000000000000000000000000000000m)[3])[2]).Any())
                _maxDecimalPlace = AccountingCondition_Temp.Where(q => q.wQueryCase == ">=").Select(s => BitConverter.GetBytes(decimal.GetBits((s.wQueryValue_Real * 100) / 1.000000000000000000000000000000000m)[3])[2]).Max();
            else
                _maxDecimalPlace = 0;

            foreach (GetAccountingConditionResult _rec in AccountingCondition_Temp.Where(q => q.wQueryCase == ">=").OrderByDescending(s => s.wSeqNo)) {
                // Max of Above Rule
                if (_seqNo == _rec.wSeqNo) {
                    _ShowDesc = Lang.txtValueEqualOrAbove;
                    _ShowDesc = string.Format(string.Concat(_ShowDesc), (_rec.wQueryValue_Real * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%");
                } else {
                    _ShowDesc = (_rec.wQueryValue_Real * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%" + " ~ " + (_upperboundValue * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                }
                _diffValue = (decimal)(Math.Pow(10, _maxDecimalPlace));
                _diffValue = 1 / _diffValue;
                _upperboundValue = ((_rec.wQueryValue_Real * 100) - _diffValue) / 100;
                _rec.wDesc = _ShowDesc;
            }

            if (AccountingCondition_Temp.Where(q => q.wQueryCase == "<=").Select(s => BitConverter.GetBytes(decimal.GetBits((s.wQueryValue_Real * 100) / 1.000000000000000000000000000000000m)[3])[2]).Any())
                _maxDecimalPlace = AccountingCondition_Temp.Where(q => q.wQueryCase == "<=").Select(s => BitConverter.GetBytes(decimal.GetBits((s.wQueryValue_Real * 100) / 1.000000000000000000000000000000000m)[3])[2]).Max();
            else
                _maxDecimalPlace = 0;

            foreach (GetAccountingConditionResult _rec in AccountingCondition_Temp.Where(q => q.wQueryCase == "<=").OrderBy(s => s.wSeqNo)) {
                // Max of Above Rule
                if (_rec.wSeqNo == 1) {
                    _ShowDesc = Lang.txtValueEqualOrBelow;
                    _ShowDesc = string.Format(string.Concat(_ShowDesc), (_rec.wQueryValue_Real * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%");
                } else {
                    _ShowDesc = (_lowerboundValue * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%" + " ~ " + (_rec.wQueryValue_Real * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                }
                _diffValue = (decimal)(Math.Pow(10, _maxDecimalPlace));
                _diffValue = 1 / _diffValue;
                _lowerboundValue = ((_rec.wQueryValue_Real * 100) + _diffValue) / 100;
                _rec.wDesc = _ShowDesc;
            }


            // Clone Back
            AccountingCondition = new ObservableCollection<GetAccountingConditionResult>();

            foreach (GetAccountingConditionResult _rec in AccountingCondition_Temp.OrderByDescending(s => s.wSeqNo)) {
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                AccountingCondition.Add(_rc);
            }

            // Reset
            SelectedQueryCase = "";
            wQueryValue = 0;
            wResultValue = 0;
        }

        private void AddNewAgentShareDtl() {
            if (string.IsNullOrEmpty(SelectedAgentShare)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.global_msgInfoFieldInputMissing), string.Concat(Lang.global_txtShare)));
                return;
            } else if (wResultValue_AgentShare <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.global_msgInfoFieldInputMissing), string.Concat(Lang.txtBonusRate), " (", string.Concat(Lang.global_txtShare), ")"));
                return;
            }

            if (AccountingConditionByAgent == null) {
                AccountingConditionByAgent = new ObservableCollection<GetAccountingConditionResult>();
            } else {
                foreach (GetAccountingConditionResult _rc in AccountingConditionByAgent.Where(q => q.RecordState != "D").ToList()) {
                    if (_rc.wQueryValue == SelectedAgentShare) {
                        ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgRecordIsOverlayed)));
                        return;
                    }
                }
            }

            //Add new Dtl List            

            GetAccountingConditionResult _newItem = new GetAccountingConditionResult() {
                RecordState = "I",
                RowID = 0,
                wSeqNo = 0,
                wQueryType = __curQueryTypeByAgent,
                wQueryCase = "=",
                wQueryValue = SelectedAgentShare,
                wQueryValue_Real = 0,
                wQueryDataType = "",
                wResultDataType = "",
                wResultParamName = "",
                wResultValue = (wResultValue_AgentShare / 100).ToString(),
                wEffectYearMth = __curYearMth,
                wExpiryYearMth = "",
                wDesc = "",
                wAgentCodeIn = SelectedAgentShare,
                wAgentCode_Display = AgentShareLst.Where(q => q.Key == SelectedAgentShare).Select(s => s.Title).FirstOrDefault(),
                wStatus = 'A',
                wCrtDt = DateTime.Now,
                wUpdDt = DateTime.Now,
                wCrtBy = (long)LoginInfo.wUserRid,
                wUpdBy = (long)LoginInfo.wUserRid
            };
            AccountingConditionByAgent.Add(_newItem);

            AccountingCondition_Temp = new ObservableCollection<GetAccountingConditionResult>();

            foreach (GetAccountingConditionResult _rec in AccountingConditionByAgent) {
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                AccountingCondition_Temp.Add(_rc);
            }

            // Clone Back
            AccountingConditionByAgent = new ObservableCollection<GetAccountingConditionResult>();

            foreach (GetAccountingConditionResult _rec in AccountingCondition_Temp.OrderByDescending(s => s.wSeqNo)) {
                GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                AccountingConditionByAgent.Add(_rc);
            }

            // Reset
            SelectedAgentShare = "";
            wResultValue_AgentShare = 0;
        }

        private void DeleteRec(ModelBase pParam) {
            if (pParam is ModelBase) {
                if (pParam.bData is GetAccountingConditionResult) {
                    GetAccountingConditionResult _record = new GetAccountingConditionResult();
                    _record = ((GetAccountingConditionResult)pParam.bData);
                    if (pParam.bType == "") {
                        if (_record.RowID > 0) {
                            GetAccountingConditionResult _rm = new GetAccountingConditionResult();
                            _rm = (GetAccountingConditionResult)Share.Utils.CloneObject(_record);
                            _rm.RecordState = "D";
                            AccountingCondition_Remove.Add(_rm);
                        }
                        AccountingCondition.Remove(_record);

                        int _seqNo = 0;
                        AccountingCondition_Temp = new ObservableCollection<GetAccountingConditionResult>();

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

                    } else if (pParam.bType == "AGENT") {
                        if (_record.RowID > 0) {
                            GetAccountingConditionResult _rm = new GetAccountingConditionResult();
                            _rm = (GetAccountingConditionResult)Share.Utils.CloneObject(_record);
                            _rm.RecordState = "D";
                            AccountingConditionByAgent_Remove.Add(_rm);
                        }
                        AccountingConditionByAgent.Remove(_record);

                        int _seqNo = 0;
                        AccountingCondition_Temp = new ObservableCollection<GetAccountingConditionResult>();

                        foreach (GetAccountingConditionResult _rec in AccountingConditionByAgent.OrderByDescending(s => s.wQueryValue_Real)) {
                            _seqNo++;
                            GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                            _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                            _rc.wSeqNo = _seqNo;
                            AccountingCondition_Temp.Add(_rc);
                        }

                        // Clone Back
                        AccountingConditionByAgent = new ObservableCollection<GetAccountingConditionResult>();

                        foreach (GetAccountingConditionResult _rec in AccountingCondition_Temp.OrderByDescending(s => s.wSeqNo)) {
                            GetAccountingConditionResult _rc = new GetAccountingConditionResult();
                            _rc = (GetAccountingConditionResult)Share.Utils.CloneObject(_rec);
                            AccountingConditionByAgent.Add(_rc);
                        }
                    }
                }
            }
        }
        #endregion
    }
}
