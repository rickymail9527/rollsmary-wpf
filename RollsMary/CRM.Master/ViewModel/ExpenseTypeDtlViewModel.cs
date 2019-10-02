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

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class ExpenseTypeDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpenseTypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        private GetExpenseType_MasterResult _oldExpenseTypeResult;
        #endregion private properties

        private ObservableCollection<Option> __expenseCategoryLst;
        public ObservableCollection<Option> ExpenseCategoryLst {
            get { return this.__expenseCategoryLst; }
            set {
                Set(() => ExpenseCategoryLst, ref __expenseCategoryLst, value);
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


        private string __giftTypeCode;
        public string GiftTypeCode {
            get { return __giftTypeCode; }
            set {
                Set(() => GiftTypeCode, ref __giftTypeCode, value);
                if (!string.IsNullOrEmpty(value))
                    LoadGiftSubType();

            }
        }

        private ObservableCollection<Option> __giftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return this.__giftTypeLst; }
            set {
                Set(() => GiftTypeLst, ref __giftTypeLst, value);
            }
        }
        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private ObservableCollection<Option> __giftSubtypeLst;
        public ObservableCollection<Option> GiftSubtypeLst {
            get { return this.__giftSubtypeLst; }
            set {
                Set(() => GiftSubtypeLst, ref __giftSubtypeLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private GetExpenseType_MasterResult __ExpenseTypeResultData;
        public GetExpenseType_MasterResult ExpenseTypeResultData {
            get { return __ExpenseTypeResultData; }
            set {
                Set(() => ExpenseTypeResultData, ref __ExpenseTypeResultData, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        public ExpenseTypeDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPENSETYPEDTL;
            ModuleTitle = "EXPENSETYPEDTL";
            TitleName = Lang.typeEXPENSETYPEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            ExpenseTypeResultData = new GetExpenseType_MasterResult();
            _oldExpenseTypeResult = new GetExpenseType_MasterResult();
            IsActive = true;
            ExpenseTypeResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetExpenseType_MasterResult _expenseTypeResult = ParamIn.bData as GetExpenseType_MasterResult;
                _oldExpenseTypeResult = ParamIn.bData as GetExpenseType_MasterResult;
                if (_expenseTypeResult != null) {
                    if (_expenseTypeResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    ExpenseTypeResultData.RowID = _expenseTypeResult.RowID;
                    ExpenseTypeResultData.wCode = _expenseTypeResult.wCode;
                    ExpenseTypeResultData.wName = _expenseTypeResult.wName;
                    ExpenseTypeResultData.wExpenseCategory = _expenseTypeResult.wExpenseCategory;
                    GiftTypeCode = ExpenseTypeResultData.wGiftType = _expenseTypeResult.wGiftType;
                    ExpenseTypeResultData.wGiftSubtype = _expenseTypeResult.wGiftSubtype;
                    ExpenseTypeResultData.wStatus = _expenseTypeResult.wStatus;
                    ExpenseTypeResultData.wSeqNo = _expenseTypeResult.wSeqNo;
                    SequenceNo = _expenseTypeResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _expenseTypeResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _expenseTypeResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _expenseTypeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _expenseTypeResult.wCreatedByCName;

                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetExpenseType_MasterResult> record = ParamIn.bData as ObservableCollection<GetExpenseType_MasterResult>;
                if (record != null && record.Count > 0) {
                    ExpenseTypeResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    ExpenseTypeResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                ExpenseTypeResultData.RowID = 0;
                UcUpdatedbyVM.IsShow = false;
                _oldExpenseTypeResult.wSeqNo = ExpenseTypeResultData.wSeqNo;
                _oldExpenseTypeResult.wStatus = ExpenseTypeResultData.wStatus;
            }


            LoadData();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(ExpenseTypeResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(ExpenseTypeResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            ExpenseTypeResultData = new GetExpenseType_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(ExpenseTypeResultData.wCode) || ExpenseTypeResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseTypeResultData.wName) || ExpenseTypeResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseTypeResultData.wExpenseCategory) || ExpenseTypeResultData.wExpenseCategory.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wExpenseCategory)));
                return false;
            } else if (string.IsNullOrEmpty(GiftTypeCode) || GiftTypeCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wGiftType)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseTypeResultData.wGiftSubtype) || ExpenseTypeResultData.wGiftSubtype.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wExpenseType, " " + Lang.msgGiftSubtypeError)));
                return false;
            } else if (ExpenseTypeResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wStatus)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(ExpenseTypeResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wSeqNo)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                ExpenseTypeResultData.wGiftType = GiftTypeCode;

                List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
                list.Add(
                     new SetExpenseTypeResult {
                         RowID = ExpenseTypeResultData.RowID,
                         wCode = ExpenseTypeResultData.wCode,
                         wName = ExpenseTypeResultData.wName,
                         wExpenseCategory = ExpenseTypeResultData.wExpenseCategory,
                         wGiftType = ExpenseTypeResultData.wGiftType,
                         wGiftSubtype = ExpenseTypeResultData.wGiftSubtype,
                         wSeqNo = (int)SequenceNo,
                         wStatus = ExpenseTypeResultData.wStatus,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });

                SetExpenseTypeRt rt = new SetExpenseTypeRt();
                SetExpenseTypeRp _rp = new SetExpenseTypeRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rp = _repository.SetExpenseType(rt, ParamIn.bActionType);

                if (!_rp.msg.Equals("OK")) {
                    string _msg = _rp.msg;
                    if (_rp.msg.Contains("50001"))
                        _msg = _rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Expense Type Details ", ParamIn.bActionType.ToString(), _msg));
                } else {
                    Run_CloseCommand();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Expense Type ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareExpenseTypeDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetExpenseType_MasterResult result = _oldExpenseTypeResult;
                List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
                list.Add(
                    new SetExpenseTypeResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0,
                    });
                SetExpenseTypeRt rt = new SetExpenseTypeRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetExpenseType(rt, ActionType.DELETE);
                if (_repository.SetExpenseType(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", ex.Message));
            }

        }
        #endregion
        #endregion
        private bool CompareExpenseTypeDtl() {
            if (ExpenseTypeResultData.wCode != _oldExpenseTypeResult.wCode)
                return true;
            if (ExpenseTypeResultData.wExpenseCategory != _oldExpenseTypeResult.wExpenseCategory)
                return true;
            if (ExpenseTypeResultData.wGiftSubtype != _oldExpenseTypeResult.wGiftSubtype)
                return true;
            if (GiftTypeCode != _oldExpenseTypeResult.wGiftType)
                return true;
            if (ExpenseTypeResultData.wName != _oldExpenseTypeResult.wName)
                return true;
            if (SequenceNo != _oldExpenseTypeResult.wSeqNo)
                return true;
            if (ExpenseTypeResultData.wStatus != _oldExpenseTypeResult.wStatus)
                return true;

            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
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
