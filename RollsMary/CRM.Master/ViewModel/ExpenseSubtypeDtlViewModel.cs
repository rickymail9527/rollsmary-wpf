using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class ExpenseSubtypeDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpenseSubtypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        private GetExpenseSubtype_MasterResult _oldExpenseSubtypeResult;
        #endregion private properties


        private ObservableCollection<GetExpenseType_MasterResult> __expenseTypeResultData;
        public ObservableCollection<GetExpenseType_MasterResult> ExpenseTypeResultData {
            get { return __expenseTypeResultData; }
            set { Set(() => ExpenseTypeResultData, ref __expenseTypeResultData, value); }
        }

        private ObservableCollection<Option> _expenseCategoryLst;
        public ObservableCollection<Option> ExpenseCategoryLst {
            get { return this._expenseCategoryLst; }
            set {
                Set(() => ExpenseCategoryLst, ref _expenseCategoryLst, value);
            }
        }

        private ObservableCollection<Option> _expenseTypeLst;
        public ObservableCollection<Option> ExpenseTypeLst {
            get { return this._expenseTypeLst; }
            set {
                Set(() => ExpenseTypeLst, ref _expenseTypeLst, value);
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }


        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }
        private ObservableCollection<Option> _giftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return this._giftTypeLst; }
            set {
                Set(() => GiftTypeLst, ref _giftTypeLst, value);
            }
        }
        private ObservableCollection<Option> _giftSubtypeLst;
        public ObservableCollection<Option> GiftSubtypeLst {
            get { return this._giftSubtypeLst; }
            set {
                Set(() => GiftSubtypeLst, ref _giftSubtypeLst, value);
            }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
            }
        }

        private GetExpenseSubtype_MasterResult _ExpenseSubtypeResultData;
        public GetExpenseSubtype_MasterResult ExpenseSubtypeResultData {
            get { return _ExpenseSubtypeResultData; }
            set {
                Set(() => ExpenseSubtypeResultData, ref _ExpenseSubtypeResultData, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private string __giftTypeCode;
        public string GiftTypeCode {
            get { return __giftTypeCode; }
            set {
                Set(() => GiftTypeCode, ref __giftTypeCode, value);
                if (!string.IsNullOrEmpty(value))
                    LoadGiftSubType();

            }
        }
        private string __expenseTypeName;
        public string ExpenseTypeName {
            get { return __expenseTypeName; }
            set {
                Set(() => ExpenseTypeName, ref __expenseTypeName, value);
            }
        }

        private Option __selectedExpenseType;
        public Option SelectedExpenseType {
            get {
                return __selectedExpenseType;
            }
            set {
                Set(() => SelectedExpenseType, ref __selectedExpenseType, value);
                if (ExpenseSubtypeResultData != null) {
                    ExpenseSubtypeResultData.wExpenseTypeId = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }
        public ExpenseSubtypeDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPENSESUBTYPEDTL;
            ModuleTitle = "EXPENSESUBTYPEDTL";
            TitleName = Lang.typeEXPENSESUBTYPEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadExpenseTypeData()));
            _taskList.Add(Task.Factory.StartNew(() => LoadData()));
            Task.WaitAll(_taskList.ToArray());
            ExpenseSubtypeResultData = new GetExpenseSubtype_MasterResult();
            _oldExpenseSubtypeResult = new GetExpenseSubtype_MasterResult();
            ExpenseSubtypeResultData.wStatus = (char)Status.Active;
            IsActive = true;
            GetExpenseSubtype_MasterResult _expenseSubtypeResult = ParamIn.bData as GetExpenseSubtype_MasterResult;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldExpenseSubtypeResult = ParamIn.bData as GetExpenseSubtype_MasterResult;
                if (_expenseSubtypeResult != null) {
                    if (_expenseSubtypeResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    ExpenseSubtypeResultData.RowID = _expenseSubtypeResult.RowID;
                    ExpenseSubtypeResultData.wCode = _expenseSubtypeResult.wCode;
                    ExpenseSubtypeResultData.wName = _expenseSubtypeResult.wName;
                    ExpenseSubtypeResultData.wExpenseTypeId = _expenseSubtypeResult.wExpenseTypeId;
                    if (ExpenseTypeLst != null && ExpenseTypeLst.Count > 0 && ExpenseSubtypeResultData.wExpenseTypeId > 0) {
                        SelectedExpenseType = ExpenseTypeLst.Where(obj => obj.Key == ExpenseSubtypeResultData.wExpenseTypeId.ToString()).FirstOrDefault();
                    }
                    ExpenseSubtypeResultData.wExpCat = _expenseSubtypeResult.wExpCat;
                    GiftTypeCode = ExpenseSubtypeResultData.wGiftType = _expenseSubtypeResult.wGiftType;
                    ExpenseSubtypeResultData.wGiftSubtype = _expenseSubtypeResult.wGiftSubtype;
                    ExpenseSubtypeResultData.wStatus = _expenseSubtypeResult.wStatus;
                    ExpenseSubtypeResultData.wSeqNo = _expenseSubtypeResult.wSeqNo;
                    SequenceNo = _expenseSubtypeResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _expenseSubtypeResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _expenseSubtypeResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _expenseSubtypeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _expenseSubtypeResult.wCreatedByCName;

                    UcUpdatedbyVM.IsShow = true;
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetExpenseSubtype_MasterResult> record = ParamIn.bData as ObservableCollection<GetExpenseSubtype_MasterResult>;
                if (record != null && record.Count > 0) {
                    ExpenseSubtypeResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                    _oldExpenseSubtypeResult.wSeqNo = SequenceNo.GetValueOrDefault();

                } else {
                    if (_expenseSubtypeResult != null) {
                        ExpenseSubtypeResultData.wExpenseTypeId = _expenseSubtypeResult.wExpenseTypeId;
                        if (ExpenseTypeLst != null && ExpenseTypeLst.Count > 0 && ExpenseSubtypeResultData.wExpenseTypeId > 0) {
                            SelectedExpenseType = ExpenseTypeLst.Where(obj => obj.Key == ExpenseSubtypeResultData.wExpenseTypeId.ToString()).FirstOrDefault();
                        }
                        _oldExpenseSubtypeResult.wExpenseTypeId = ExpenseSubtypeResultData.wExpenseTypeId;
                    }
                    ExpenseSubtypeResultData.wSeqNo = 1;
                    SequenceNo = 1;
                    _oldExpenseSubtypeResult.wSeqNo = SequenceNo.GetValueOrDefault();
                }
                UcUpdatedbyVM.IsShow = false;


                _oldExpenseSubtypeResult.wStatus = ExpenseSubtypeResultData.wStatus;
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(ExpenseSubtypeResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(ExpenseSubtypeResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            ExpenseSubtypeResultData = new GetExpenseSubtype_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //消費類型
            if (SelectedExpenseType == null) {
                if (!string.IsNullOrWhiteSpace(ExpenseTypeName) && ExpenseTypeLst != null && ExpenseTypeLst.Count > 0) {
                    if (ExpenseTypeLst.Where(obj => obj.Title == ExpenseTypeName).ToList().Count == 0) {
                        ExpenseTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wExpenseType)));
                        return false;
                    } else {
                        SelectedExpenseType = ExpenseTypeLst.Where(dl => dl.Title == ExpenseTypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ExpenseTypeName) && (ExpenseTypeLst == null || ExpenseTypeLst.Count == 0)) {
                    ExpenseTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wExpenseType)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(ExpenseSubtypeResultData.wCode) || ExpenseSubtypeResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseSubtypeResultData.wName) || ExpenseSubtypeResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wName)));
                return false;
            } else if (ExpenseSubtypeResultData.wExpenseTypeId <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wExpenseSubtype, " " + Lang.msgExpenseTypeError)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseSubtypeResultData.wExpCat) || ExpenseSubtypeResultData.wExpCat.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wExpenseCategory)));
                return false;
            } else if (string.IsNullOrEmpty(GiftTypeCode) || GiftTypeCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wGiftType)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseSubtypeResultData.wGiftSubtype) || ExpenseSubtypeResultData.wGiftSubtype.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wExpenseSubtype, " " + Lang.msgGiftSubtypeError)));
                return false;
            } else if (ExpenseSubtypeResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wStatus)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseSubtypeResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wSeqNo)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                ExpenseSubtypeResultData.wGiftType = GiftTypeCode;
                List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
                list.Add(
                     new SetExpenseSubtypeResult {
                         RowId = ExpenseSubtypeResultData.RowID,
                         wCode = ExpenseSubtypeResultData.wCode,
                         wName = ExpenseSubtypeResultData.wName,
                         wExpenseTypeId = ExpenseSubtypeResultData.wExpenseTypeId,
                         wExpCat = ExpenseSubtypeResultData.wExpCat,
                         wGiftType = ExpenseSubtypeResultData.wGiftType,
                         wGiftSubtype = ExpenseSubtypeResultData.wGiftSubtype,
                         wStatus = ExpenseSubtypeResultData.wStatus,
                         //wSeqNo = ExpenseSubtypeResultData.wSeqNo,
                         wSeqNo = (int)SequenceNo,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });

                SetExpenseSubtypeRt rt = new SetExpenseSubtypeRt();
                SetExpenseSubtypeRp _rp = new SetExpenseSubtypeRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rp = _repository.SetExpenseSubtype(rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    string _msg = _rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Expense Type Details ", ParamIn.bActionType.ToString(), _msg));

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "ExpenseSubtype", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareExpenseSubTypeDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteComman
        public override void Run_DelCommand() {
            try {
                GetExpenseSubtype_MasterResult result = _oldExpenseSubtypeResult;
                List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
                list.Add(
                    new SetExpenseSubtypeResult {
                        RowId = result.RowID,
                        wUpdBy = result.wUpdBy,
                        wStatus = 'A'
                    });
                SetExpenseSubtypeRt rt = new SetExpenseSubtypeRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetExpenseSubtype(rt, ActionType.DELETE);
                if (_repository.SetExpenseSubtype(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Contact Delete", ex.Message));
            }

        }
        #endregion
        #endregion
        private bool CompareExpenseSubTypeDtl() {
            if (ExpenseSubtypeResultData.wCode != _oldExpenseSubtypeResult.wCode)
                return true;
            if (ExpenseSubtypeResultData.wExpCat != _oldExpenseSubtypeResult.wExpCat)
                return true;
            if (ExpenseSubtypeResultData.wExpenseTypeId != _oldExpenseSubtypeResult.wExpenseTypeId)
                return true;
            if (ExpenseSubtypeResultData.wGiftSubtype != _oldExpenseSubtypeResult.wGiftSubtype)
                return true;
            if (GiftTypeCode != _oldExpenseSubtypeResult.wGiftType)
                return true;
            if (ExpenseSubtypeResultData.wName != _oldExpenseSubtypeResult.wName)
                return true;
            if (SequenceNo != _oldExpenseSubtypeResult.wSeqNo)
                return true;
            if (ExpenseSubtypeResultData.wStatus != _oldExpenseSubtypeResult.wStatus)
                return true;

            return false;
        }

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }
        private void LoadExpenseTypeData() {
            IsBusy = true;
            try {
                GetExpenseTypeRp _u = _repository.GetExpenseType(new GetExpenseTypeRt { bPageSize = int.MaxValue, pwExpenseCategory = "", pwCode = "", pwName = "", pwStatus = ' ', bIp = LoginInfo.wCurrentIp });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    ExpenseTypeResultData = new ObservableCollection<GetExpenseType_MasterResult>(_u.wLst.OrderBy(q => q.wCode));
                    ObservableCollection<Option> expenseTypeLst = new ObservableCollection<Option>();
                    foreach (GetExpenseType_MasterResult result in ExpenseTypeResultData.ToList())
                        expenseTypeLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                    ExpenseTypeLst = expenseTypeLst;
                } else {
                    ExpenseTypeResultData = new ObservableCollection<GetExpenseType_MasterResult>();
                    ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wExpenseSubtype, Lang.global_msgNoRecord));
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                ExpenseCategoryLst = Helper.Utils.GetLookupList("EXPENSE_CATEGORY");
                GiftTypeLst = Helper.Utils.GetLookupList("GIFT_TYPE", true);

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadGiftSubType() {
            GiftSubtypeLst = Helper.Utils.GetLookupList("GIFT_SUB_TYPE", true, GiftTypeCode);
        }

    }
}
