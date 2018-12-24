using RollsMary.Operate.Service;
using RollsMary.Operate.OperateService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using RollsMary.Base.ViewModel.UserControls;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupOperateCompCreditDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        #region private properties
        OperateRepository __repository;
        OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupOperateCompCreditDtlViewModel() {
            __repository = new OperateRepository();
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
            OpCompCredit = ParamIn.bData as OperateDbService.GetOperateCompCreditResult;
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

        private OperateDbService.GetOperateCompCreditResult _OpCompCredit;
        public OperateDbService.GetOperateCompCreditResult OpCompCredit {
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

        private ObservableCollection<OperateDbService.GetOperateCompLstResult> _CompLst;
        public ObservableCollection<OperateDbService.GetOperateCompLstResult> CompLst {
            get { return _CompLst; }
            set { Set(() => CompLst, ref _CompLst, value); }
        }
        #endregion

        #region function

        private async void LoadData() {
            var _rt = new OperateDbService.GetOperateCompLstRt() {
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
                    CompLst = new ObservableCollection<OperateDbService.GetOperateCompLstResult>(_rp.wLst);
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

                List<OpCodeKeyModel> _list = new List<OpCodeKeyModel>();//只有新增的時候才需要獲取匯率
                _list.Add(new OpCodeKeyModel() {
                    wKey = OpCompCredit.wCurrCode
                });
                var _usrRp = await __repository.GetOpCurrRate_ByCurrCodeList(new GetOp_ByCodeKeyListRt() { pOpKeyList = _list.ToArray() });
                if (_usrRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _usrRp.msg);
                    return;
                } else {
                    if (_usrRp.wRecordCount > 0) {
                        OpCompCredit.wFxRate = _usrRp.wLst.Where(x => x.wCurrCode == OpCompCredit.wCurrCode).Select(s => s.wFxRate).FirstOrDefault();
                    }
                }
            }
            var _rt = new OperateDbService.SetOperateCompCreditRt() {
                pActionType = PageActionType == ActionType.EDIT ? 'U' : 'I',
                pMainCompNo = LoginInfo.wCompMainNo,
                pNonceToken = string.Empty,
                wLst = new OperateDbService.GetOperateCompCreditResult[] { OpCompCredit }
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
