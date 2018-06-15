using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Master.ViewModel {
    public class CompWinLossCompDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompWinLossCompDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPWINLOSSCOMPDTL;
            SetDtlTitleName(Lang.global_txtCompWinLossComp);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        private GetCompWinLossComp_ByRowIDResult _CompWinLossCompResult = new GetCompWinLossComp_ByRowIDResult();
        public GetCompWinLossComp_ByRowIDResult CompWinLossCompResult {
            get { return _CompWinLossCompResult; }
            set {
                Set(() => CompWinLossCompResult, ref _CompWinLossCompResult, value);
                //_CompWinLossCompResult.wUserLineGrp = LoginInfo.wLineGrp;
            }
        }

        private bool __IsEdit = false;

        public bool IsEdit {
            get {
                return __IsEdit;
            }
            set {
                __IsEdit = value;
                RaisePropertyChanged("IsEdit");
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (CompWinLossCompResult.wCode == null || string.IsNullOrEmpty(CompWinLossCompResult.wTitle)) {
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
            GetCompWinLossComp_ByRowIDRp _u = await _repository.GetCompWinLossComp_ByRowId((ParamIn == null) ? -1 : ParamIn.bRowID);
            if (_u.msg == "OK") {
                CompWinLossCompResult = _u.wData;
                if (CompWinLossCompResult == null) {
                    CompWinLossCompResult = new GetCompWinLossComp_ByRowIDResult() {
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        //wUserLineGrp = LoginInfo.wLineGrp
                    };
                }
                IsEdit = ParamIn.bActionType == ActionType.EDIT;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }

        private async void SaveData() {
            CompWinLossCompResult.wUpdBy = base.UpdateUserRid ?? 0;
            //pRt.pData
            CompWinLossCompResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            CompWinLossCompResult.wCanEdit = 'Y';
            CompWinLossCompResult.wCanSelect = CompWinLossCompResult.wActive;
            string _rtn = await _repository.SetCompWinLossComp(new List<GetCompWinLossComp_ByRowIDResult>() { CompWinLossCompResult }, ParamIn.bActionType);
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