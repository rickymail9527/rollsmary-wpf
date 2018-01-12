using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運公司保證金記錄
    /// </summary>
    public class OperateCompCreditDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCompCreditDtlViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateCompCreditDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATECOMPCREDITDTL;
            ModuleTitle = Lang.eOperateCompCreditDtl;
            SetDtlTitleName(Lang.eOperateCompCreditDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            OpCompCredit = ParamIn.bData as GetOperateCompCreditResult;
            UcAmountVM.wAmount = OpCompCredit.wCredit;
            if (PageActionType == ActionType.EDIT) {
                UcAmountVM.IsReadOnlywAmount = true;
                IsCompEnable = false;
            } else {
                IsCompEnable = true;
            }
            LoadData();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion override

        #region properties

        private GetOperateCompCreditResult _OpCompCredit;
        public GetOperateCompCreditResult OpCompCredit {
            get { return _OpCompCredit; }
            set {
                Set(() => OpCompCredit, ref _OpCompCredit, value);
            }
        }

        public UcAmountViewModel _UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel() {
                        wTxtAmount = Lang.txtOperateCompCredit,
                        //VisAmountHKD = System.Windows.Visibility.Collapsed,
                        VisCurrCode = System.Windows.Visibility.Collapsed,
                        //VisFxRate = System.Windows.Visibility.Collapsed,
                        IsReadOnlywAmount = false
                    };
                }
                return _UcAmountVM;
            }
        }

        private bool _IsCompEnable;
        public bool IsCompEnable {
            get { return _IsCompEnable; }
            set { Set(() => IsCompEnable, ref _IsCompEnable, value); }
        }

        private ObservableCollection<GetOperateCompLstResult> _CompLst;
        public ObservableCollection<GetOperateCompLstResult> CompLst {
            get { return _CompLst; }
            set { Set(() => CompLst, ref _CompLst, value); }
        }
        #endregion

        #region function

        private async void LoadData() {
            var _rt = new GetOperateCompLstRt() {
                bPageNum = 0,
                bPageSize = int.MaxValue,
                pRowID = -1,
                pCompName = "",
                pIsSys = "",
                pStatus = ""
            };
            var _rp = await __repositoryDb.GetOperateCompLst(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                if (_rp.wRecordCount > 0) {
                    CompLst = new ObservableCollection<GetOperateCompLstResult>(_rp.wLst);
                } else {
                    if (CompLst != null) {
                        CompLst.Clear();
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void SaveData() {
            OpCompCredit.wCredit = UcAmountVM.wAmount;
            OpCompCredit.wUpdBy = base.UpdateUserRid ?? -1;
            OpCompCredit.wUpdDt = DateTime.UtcNow.AddHours(8);
            if (PageActionType == ActionType.INSERT) {
                OpCompCredit.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                OpCompCredit.wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8);
                OpCompCredit.wStatus = 'O';
                OpCompCredit.wOperateCompCName = CompLst.Where(q => q.RowID == OpCompCredit.wOperateCompRID).Select(q => q.wCompCName).FirstOrDefault();
                OpCompCredit.wCurDateTime = DateTime.UtcNow.AddHours(8);
                OpCompCredit.wCurrCode = "HKD";
            }
            var _rt = new SetOperateCompCreditRt() {
                pActionType = PageActionType == ActionType.EDIT ? 'U' : 'I',
                pMainCompNo = LoginInfo.wCompMainNo,
                pNonceToken = string.Empty,
                wLst = new GetOperateCompCreditResult[] { OpCompCredit }
            };
            var _rp = await __repositoryDb.SetOperateCompCredit(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            Run_CloseCommand();

        }

        #endregion
    }
}
