using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class ExpenseTypeDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpenseTypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetExpenseTypeLstResult __oldExpenseTypeResult = new GetExpenseTypeLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetExpenseTypeLstResult __expenseTypeResult;
        public GetExpenseTypeLstResult ExpenseTypeResult {
            get { return __expenseTypeResult ?? (__expenseTypeResult = new GetExpenseTypeLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => ExpenseTypeResult, ref __expenseTypeResult, value); }
        }

        private ObservableCollection<Option> __expenseCategoryLst;
        public ObservableCollection<Option> ExpenseCategoryLst {
            get { return __expenseCategoryLst; }
            set { Set(() => ExpenseCategoryLst, ref __expenseCategoryLst, value); }
        }

        private ObservableCollection<Option> __giftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return __giftTypeLst; }
            set { Set(() => GiftTypeLst, ref __giftTypeLst, value); }
        }

        private ObservableCollection<Option> __giftSubtypeLst;
        public ObservableCollection<Option> GiftSubtypeLst {
            get { return __giftSubtypeLst; }
            set { Set(() => GiftSubtypeLst, ref __giftSubtypeLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private string __giftTypeCode;
        public string GiftTypeCode {
            get { return __giftTypeCode; }
            set {
                Set(() => GiftTypeCode, ref __giftTypeCode, value);
                LoadGiftSubType(value);
            }
        }

        private int? __sequenceNo = 1;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public ExpenseTypeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPENSETYPEDTL;
            ModuleTitle = "EXPENSETYPEDTL";
            TitleName = Lang.typeEXPENSETYPEDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetExpenseTypeLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                ExpenseTypeResult.wSeqNo = SequenceNo.Value;
                __oldExpenseTypeResult.wSeqNo = SequenceNo.Value;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldExpenseTypeResult = ParamIn.bData as GetExpenseTypeLstResult;

                if (__oldExpenseTypeResult != null) {
                    ExpenseTypeResult.RowID = __oldExpenseTypeResult.RowID;
                    ExpenseTypeResult.wCode = __oldExpenseTypeResult.wCode;
                    ExpenseTypeResult.wName = __oldExpenseTypeResult.wName;
                    ExpenseTypeResult.wExpenseCategory = __oldExpenseTypeResult.wExpenseCategory;
                    ExpenseTypeResult.wGiftType = __oldExpenseTypeResult.wGiftType;
                    ExpenseTypeResult.wGiftSubtype = __oldExpenseTypeResult.wGiftSubtype;
                    ExpenseTypeResult.wStatus = __oldExpenseTypeResult.wStatus;
                    ExpenseTypeResult.wSeqNo = __oldExpenseTypeResult.wSeqNo;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldExpenseTypeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldExpenseTypeResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldExpenseTypeResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldExpenseTypeResult.wUpdByCName;

                    SequenceNo = __oldExpenseTypeResult.wSeqNo;
                    GiftTypeCode = __oldExpenseTypeResult.wGiftType;

                    this.IsActive = __oldExpenseTypeResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(ExpenseTypeResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ExpenseTypeResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ExpenseTypeResult.wExpenseCategory)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wExpenseCategory)));
                return false;
            } else if (string.IsNullOrWhiteSpace(GiftTypeCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wGiftType)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ExpenseTypeResult.wGiftSubtype)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wExpenseType, " " + Lang.msgGiftSubtypeError)));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(ExpenseTypeResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wStatus)));
                return false;
            } else if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseType, " " + Lang.wSeqNo)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetExpenseTypeRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp,
                    };
                    _rt.pLst = new[] {
                        new SetExpenseTypeResult {
                             RowID = ExpenseTypeResult.RowID,
                             wCode = ExpenseTypeResult.wCode,
                             wName = ExpenseTypeResult.wName,
                             wExpenseCategory = ExpenseTypeResult.wExpenseCategory,
                             wGiftType = GiftTypeCode,
                             wGiftSubtype = ExpenseTypeResult.wGiftSubtype,
                             wSeqNo = SequenceNo.Value,
                             wStatus = ExpenseTypeResult.wStatus,
                             wUpdBy = pUpdBy
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetExpenseType(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Expense Type", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Expense Type", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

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

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            ExpenseCategoryLst = Helper.Utils.GetLookupList("EXPENSE_CATEGORY");
            GiftTypeLst = Helper.Utils.GetLookupList("GIFT_TYPE");
            StatusLst = new ObservableCollection<Option>(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key }));
        }

        private void LoadGiftSubType(string pGiftType) {
            GiftSubtypeLst = Helper.Utils.GetLookupList("GIFT_SUB_TYPE", true, pGiftType);
        }

        private bool CompareExpenseTypeDtl() {
            if (ExpenseTypeResult.wCode != __oldExpenseTypeResult.wCode)
                return true;
            if (ExpenseTypeResult.wExpenseCategory != __oldExpenseTypeResult.wExpenseCategory)
                return true;
            if (ExpenseTypeResult.wGiftSubtype != __oldExpenseTypeResult.wGiftSubtype)
                return true;
            if (GiftTypeCode != __oldExpenseTypeResult.wGiftType)
                return true;
            if (ExpenseTypeResult.wName != __oldExpenseTypeResult.wName)
                return true;
            if (SequenceNo != __oldExpenseTypeResult.wSeqNo)
                return true;
            if (ExpenseTypeResult.wStatus != __oldExpenseTypeResult.wStatus)
                return true;

            return false;
        }
        #endregion
    }
}
