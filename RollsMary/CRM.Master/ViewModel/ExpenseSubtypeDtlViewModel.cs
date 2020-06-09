using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class ExpenseSubtypeDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpenseSubtypeDtlViewModel>(TypeKey);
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

        private GetExpenseSubtypeLstResult __oldExpenseSubtypeResult = new GetExpenseSubtypeLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetExpenseSubtypeLstResult __expenseSubtypeResult;
        public GetExpenseSubtypeLstResult ExpenseSubtypeResult {
            get { return __expenseSubtypeResult ?? (__expenseSubtypeResult = new GetExpenseSubtypeLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => ExpenseSubtypeResult, ref __expenseSubtypeResult, value); }
        }

        private ObservableCollection<Option> __expenseTypeLst;
        public ObservableCollection<Option> ExpenseTypeLst {
            get { return __expenseTypeLst; }
            set { Set(() => ExpenseTypeLst, ref __expenseTypeLst, value); }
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

        private Option __selectedExpenseType;
        public Option SelectedExpenseType {
            get { return __selectedExpenseType; }
            set {
                Set(() => SelectedExpenseType, ref __selectedExpenseType, value);
                ExpenseSubtypeResult.wExpenseTypeId = (value?.Key).TryParse<long>();
            }
        }

        private string __expenseTypeName;
        public string ExpenseTypeName {
            get { return __expenseTypeName; }
            set { Set(() => ExpenseTypeName, ref __expenseTypeName, value); }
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
        public ExpenseSubtypeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPENSESUBTYPEDTL;
            ModuleTitle = "EXPENSESUBTYPEDTL";
            TitleName = Lang.typeEXPENSESUBTYPEDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetExpenseSubtypeLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                ExpenseSubtypeResult.wSeqNo = SequenceNo.Value;
                __oldExpenseSubtypeResult.wSeqNo = SequenceNo.Value;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldExpenseSubtypeResult = ParamIn.bData as GetExpenseSubtypeLstResult;

                if (__oldExpenseSubtypeResult != null) {
                    ExpenseSubtypeResult.RowID = __oldExpenseSubtypeResult.RowID;
                    ExpenseSubtypeResult.wCode = __oldExpenseSubtypeResult.wCode;
                    ExpenseSubtypeResult.wName = __oldExpenseSubtypeResult.wName;
                    ExpenseSubtypeResult.wExpenseTypeId = __oldExpenseSubtypeResult.wExpenseTypeId;
                    ExpenseSubtypeResult.wExpCat = __oldExpenseSubtypeResult.wExpCat;
                    ExpenseSubtypeResult.wGiftType = __oldExpenseSubtypeResult.wGiftType;
                    ExpenseSubtypeResult.wGiftSubtype = __oldExpenseSubtypeResult.wGiftSubtype;
                    ExpenseSubtypeResult.wStatus = __oldExpenseSubtypeResult.wStatus;
                    ExpenseSubtypeResult.wSeqNo = __oldExpenseSubtypeResult.wSeqNo;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wUpdDt = __oldExpenseSubtypeResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldExpenseSubtypeResult.wUpdByCName;
                    UcUpdatedbyVM.wCreateDate = __oldExpenseSubtypeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldExpenseSubtypeResult.wCreatedByCName;

                    GiftTypeCode = __oldExpenseSubtypeResult.wGiftType;
                    SequenceNo = __oldExpenseSubtypeResult.wSeqNo;

                    SelectedExpenseType = ExpenseTypeLst?.FirstOrDefault(item => item.Key == ExpenseSubtypeResult.wExpenseTypeId.ToString());

                    this.IsActive = __oldExpenseSubtypeResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //消費類型
            if (SelectedExpenseType == null && !string.IsNullOrWhiteSpace(ExpenseTypeName)) {
                SelectedExpenseType = ExpenseTypeLst?.FirstOrDefault(item => item.Title == ExpenseTypeName);
                if (SelectedExpenseType == null) {
                    ExpenseTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wExpenseType)));
                    return false;
                }
            }

            if (string.IsNullOrEmpty(ExpenseSubtypeResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ExpenseSubtypeResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wName)));
                return false;
            } else if (ExpenseSubtypeResult.wExpenseTypeId <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wExpenseSubtype, " " + Lang.msgExpenseTypeError)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ExpenseSubtypeResult.wExpCat)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wExpenseCategory)));
                return false;
            } else if (string.IsNullOrWhiteSpace(GiftTypeCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wGiftType)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ExpenseSubtypeResult.wGiftSubtype)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wExpenseSubtype, " " + Lang.msgGiftSubtypeError)));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(ExpenseSubtypeResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wStatus)));
                return false;
            } else if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wExpenseSubtype, " " + Lang.wSeqNo)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetExpenseSubtypeRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetExpenseSubtypeResult {
                             RowID = ExpenseSubtypeResult.RowID,
                             wCode = ExpenseSubtypeResult.wCode,
                             wName = ExpenseSubtypeResult.wName,
                             wExpenseTypeId = ExpenseSubtypeResult.wExpenseTypeId,
                             wExpCat = ExpenseSubtypeResult.wExpCat,
                             wGiftType = GiftTypeCode,
                             wGiftSubtype = ExpenseSubtypeResult.wGiftSubtype,
                             wStatus = ExpenseSubtypeResult.wStatus,
                             wSeqNo = SequenceNo.Value,
                             wUpdBy = pUpdBy,
                         }
                    };

                    var _rp = __repository.SetExpenseSubtype(_rt, ParamIn.bActionType);
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "ExpenseSubtype", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "ExpenseSubtype", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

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

        #region PRIVATE FUNCTION
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _expenseTypeLst = null;
                ObservableCollection<Option> _giftTypeLst = null;
                ObservableCollection<Option> _expenseCategoryLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _expenseTypeLst = this.LoadExpenseTypeLst(),
                        () => _giftTypeLst = Helper.Utils.GetLookupList("GIFT_TYPE"),
                        () => _expenseCategoryLst = Helper.Utils.GetLookupList("EXPENSE_CATEGORY"),
                        () => _statusLst = new ObservableCollection<Option>(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key })));
                });

                this.ExpenseTypeLst = _expenseTypeLst;
                this.GiftTypeLst = _giftTypeLst;
                this.ExpenseCategoryLst = _expenseCategoryLst;
                this.StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadExpenseTypeLst() {
            var _rt = new GetExpenseTypeLstRt {
                pExpenseCategory = "",
                pCode = "",
                pName = "",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetExpenseTypeLst(_rt);
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private void LoadGiftSubType(string pGiftType) {
            GiftSubtypeLst = Helper.Utils.GetLookupList("GIFT_SUB_TYPE", true, pGiftType);
        }

        private bool CompareExpenseSubTypeDtl() {
            if (ExpenseSubtypeResult.wCode != __oldExpenseSubtypeResult.wCode)
                return true;
            if (ExpenseSubtypeResult.wExpCat != __oldExpenseSubtypeResult.wExpCat)
                return true;
            if (ExpenseSubtypeResult.wExpenseTypeId != __oldExpenseSubtypeResult.wExpenseTypeId)
                return true;
            if (ExpenseSubtypeResult.wGiftSubtype != __oldExpenseSubtypeResult.wGiftSubtype)
                return true;
            if (GiftTypeCode != __oldExpenseSubtypeResult.wGiftType)
                return true;
            if (ExpenseSubtypeResult.wName != __oldExpenseSubtypeResult.wName)
                return true;
            if (SequenceNo != __oldExpenseSubtypeResult.wSeqNo)
                return true;
            if (ExpenseSubtypeResult.wStatus != __oldExpenseSubtypeResult.wStatus)
                return true;

            return false;
        }
        #endregion
    }
}
