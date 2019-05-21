using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Accounting.ViewModel {
    public class DepartmentDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DepartmentDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository;
        #endregion private properties

        #region Constructor
        public DepartmentDtlViewModel(IAccountingRepository repository) {
            __repository = repository;
        }
        #endregion Constructor

        #region getters and setters
        private GetGlDept_ByRowIDResult _GlDeptResult;

        public GetGlDept_ByRowIDResult GlDeptResult {
            get { return _GlDeptResult; }
            set {
                Set(() => GlDeptResult, ref _GlDeptResult, value);
            }
        }

        public bool IsEnable {
            get {
                if ((ModelBase)ParamIn == null) {
                    return false;
                }
                return ((ModelBase)ParamIn).bActionType == ActionType.INSERT;
            }
        }
        public bool IsAddNew {
            get { return ((ModelBase)ParamIn).bActionType == ActionType.INSERT; }
        }

        #endregion getters and setters

        #region Command
        #endregion Command

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ACCOUNTING_DEPARTMENTDTL;
            SetDtlTitleName(Lang.txtDepartmentDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            RaisePropertyChanged("IsEnable");
            if (IsAddNew) {
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (GlDeptResult == null || string.IsNullOrEmpty(GlDeptResult.wDeptCode)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            DeleteDepartment();
            base.Run_DelCommand();
        }



        #endregion public function

        #region private Function
        private async void LoadData() {
            if (ParamIn.bActionType == ActionType.INSERT) {
                GlDeptResult = new GetGlDept_ByRowIDResult() {
                    RowID = -1,
                    wDeptCode = "",
                    wDeptName = "",
                    wOrdering = -1
                };

            } else {
                GetByRowIdRt _rt = new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ((ModelBase)ParamIn).bRowID };
                GetGlDept_ByRowIDRp _c = await __repository.GetGlDept_ByRowIDAsync(_rt);
                if (_c.msg == "OK") {
                    GlDeptResult = _c.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            }


        }

        private async void SaveData() {
            GlDeptResult.wUpdBy = base.UpdateUserRid ?? 0;
            GlDeptResult.wUpdDt = Utils.Now;
            SetGlDeptRt _rt = new SetGlDeptRt() { pGlDeptData = new List<GetGlDept_ByRowIDResult>() { GlDeptResult }.ToArray(), bActionType = Func.ActionBitwiseToActionString(ParamIn.bActionType) };
            SetBaseRp _rtn = await __repository.SetGlDept(_rt);
            if (_rtn.msg == "OK") {
                GlDeptResult.RowID = _rtn.ReturnRowID;
                ((ModelBase)ParamIn).bActionType = ActionType.UPDATE;
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void DeleteDepartment() {
            //由於這裡用類結構轉換的話不是很好，直接傳RowID就好
            SetGlDeptRt _rt = new SetGlDeptRt() { pGlDeptData = new List<GetGlDept_ByRowIDResult>() { new GetGlDept_ByRowIDResult() { RowID = GlDeptResult.RowID } }.ToArray(), bActionType = 'D' };
            SetBaseRp _rtn = await __repository.SetGlDept(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
            }


        }
        #endregion private Function
    }
}
