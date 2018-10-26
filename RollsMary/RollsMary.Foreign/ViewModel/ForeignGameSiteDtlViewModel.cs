using RollsMary.Base.ViewModel;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignGameSiteDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignGameSiteDtlViewModel>(TypeKey);
        }

        #region private members
        private IForeignRepository __repository;
        #endregion

        public ForeignGameSiteDtlViewModel(IForeignRepository pRepository) {
            __repository = pRepository;
        }

        #region data binding
        private GetForeignGameSiteDtl_ByRowIDResult _ForeignGameSiteDtlResult;
        public GetForeignGameSiteDtl_ByRowIDResult ForeignGameSiteDtlResult { get { return _ForeignGameSiteDtlResult; } set { Set(() => ForeignGameSiteDtlResult, ref _ForeignGameSiteDtlResult, value); } }
        #endregion

        #region ICommand
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNGAMESITEDTL;
            SetDtlTitleName(Lang.typeFOREIGNGAMESITEDTL_Core);
            ModuleTitle = Lang.typeFOREIGNGAMESITEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            var _data = ParamIn.bData as GetForeignGameSiteResult;
            switch (ParamIn.bActionType) {
                case ActionType.INSERT:
                    ForeignGameSiteDtlResult = new GetForeignGameSiteDtl_ByRowIDResult() {
                        wForeignGameSiteRID = _data.RowID,
                        wGameSiteCName = _data.wGameSiteCName,
                        wCurrCode = _data.wCurrCode,
                        wStatus = 'O',
                        wUpdBy = 0,
                        wRemark = "",
                        wType = "",
                    };

                    break;
                case ActionType.EDIT:
                    LoadData(ParamIn.bRowID);
                    break;
                default:
                    break;
            }
        }

        public override bool Before_SaveCommand() {

            if ((ForeignGameSiteDtlResult.wType == "" || String.IsNullOrEmpty(ForeignGameSiteDtlResult.wType))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            } else if ((ForeignGameSiteDtlResult.wStatus != 'O' && ForeignGameSiteDtlResult.wStatus != 'C')) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            ForeignGameSiteDtlResult.wUpdBy = UpdateUserRid ?? (LoginInfo.wUserRid ?? 0);
            ForeignGameSiteDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            ForeignGameSiteDtlResult.wCreateDateTime = ParamIn.bActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : ForeignGameSiteDtlResult.wCreateDateTime;
            SubmitData(PageActionType);
        }

        public override void Run_DelCommand() {
            SubmitData(ActionType.DELETE);
        }
        #endregion

        #region private functions
        private async void LoadData(long pRowId) {
            IsBusy = true;
            try {
                GetForeignGameSiteDtl_ByRowIDRp _rp = await __repository.GetForeignGameSiteDtl_ByRowID(pRowId);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignGameSiteDtlResult = _rp.wLst.FirstOrDefault();
                }
            } finally {
                IsBusy = false;
            }
        }
        private async void SubmitData(ActionType actionType) {
            IsBusy = true;
            SetBaseRp _rp = await __repository.SetForeignGameSiteDtl(new List<GetForeignGameSiteDtl_ByRowIDResult>() { ForeignGameSiteDtlResult }, actionType);
            if (_rp.msg == "OK" && _rp.ReturnRowIDList.Any(x => x > 0)) {
                ShowMessage(DialogType.Information, actionType == ActionType.DELETE ? Lang.global_msgDelSuccess : Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, (actionType == ActionType.DELETE ? Lang.global_msgDelFail : Lang.global_msgFail) + Environment.NewLine + _rp.msg);
            }
            IsBusy = false;
        }
        #endregion
    }
}
