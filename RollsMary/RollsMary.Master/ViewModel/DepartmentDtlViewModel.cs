using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Master.ViewModel {
    public class DepartmentDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DepartmentDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DEPARTMENTDTL;
            SetDtlTitleName(Lang.txtCRMDept);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        private GetDepartment_ByRowIDResult _DepartmentResult = new GetDepartment_ByRowIDResult();
        public GetDepartment_ByRowIDResult DepartmentResult {
            get { return _DepartmentResult; }
            set {
                Set(() => DepartmentResult, ref _DepartmentResult, value);
                //_DepartmentResult.wUserLineGrp = LoginInfo.wLineGrp;
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (DepartmentResult.wCode == null || string.IsNullOrEmpty(DepartmentResult.wCName)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Function
        private async void LoadData() {
            GetDepartment_ByRowIDRp _u = await _repository.GetDepartment_ByRowId((ParamIn == null) ? -1 : ParamIn.bRowID);
            if (_u.msg == "OK") {
                DepartmentResult = _u.wData;
                if (DepartmentResult == null) {
                    DepartmentResult = new GetDepartment_ByRowIDResult() {
                        wCreateDate = DateTime.UtcNow.AddHours(8),
                        wUserLineGrp = LoginInfo.wLineGrp,
                        wActive = 'A',
                        wDescr = string.Empty,
                        wIsForAgentRemark = 'N',
                        wIsRealDept = 'N'
                    };
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + Environment.NewLine + _u.msg);
            }

        }

        private async void SaveData() {
            DepartmentResult.wUpdBy = base.UpdateUserRid ?? 0;
            //pRt.pData
            DepartmentResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            string _rtn = await _repository.SetDepartment(new List<GetDepartment_ByRowIDResult>() { DepartmentResult }, ParamIn.bActionType);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        #endregion

    }
}