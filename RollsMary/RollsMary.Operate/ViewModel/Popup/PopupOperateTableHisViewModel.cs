using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupOperateTableHisViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateDtlSMSResendViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupOperateTableHisViewModel() {
            __repositoryDb = new OperateDbRepository();

        }
        #endregion

        #region properties
        private GetOperateTableHis_ByRowIDResult _OperateTableHisResult;
        public GetOperateTableHis_ByRowIDResult OperateTableHisResult { get { return _OperateTableHisResult; } set { Set(() => OperateTableHisResult, ref _OperateTableHisResult, value); } }

        private decimal? _TxtRolling;
        public decimal? TxtRolling {
            get {

                return _TxtRolling;
            }
            set { Set(() => TxtRolling, ref _TxtRolling, value); }
        }

        private decimal? _TxtWinLoss;
        public decimal? TxtWinLoss {
            get {

                return _TxtWinLoss;
            }
            set { Set(() => TxtWinLoss, ref _TxtWinLoss, value); }
        }
        #endregion

        #region command
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPERATETABLEHIS;
            ModuleTitle = Lang.typePOPUPOPERATETABLEHIS_Core;
            this.TitleName = Lang.typePOPUPOPERATETABLEHIS_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(OperateTableHisResult.wTableName) || string.IsNullOrEmpty(OperateTableHisResult.wTableLimit) || string.IsNullOrEmpty(OperateTableHisResult.wTableAmt)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetByRowIdRt _rt = new GetByRowIdRt {
                    RowID = (ParamIn == null) ? -1 : ParamIn.bRowID
                };
                var _rp = await __repositoryDb.GetOperateTableHis_ByRowID(_rt);
                if (_rp.msg == "OK") {
                    OperateTableHisResult = _rp.wLst;
                    if (OperateTableHisResult != null) {
                        TxtWinLoss = OperateTableHisResult.wWinLoss;
                        TxtRolling = OperateTableHisResult.wRolling;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                if(OperateTableHisResult == null) {
                    OperateTableHisResult = new GetOperateTableHis_ByRowIDResult() {
                        wOperateTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wTableName = string.Empty,
                        wTableLimit = string.Empty,
                        wTableAmt = string.Empty,
                        wWinLoss = 0,
                        wRolling = 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wUpdBy = LoginInfo.wUserRid ?? 0,
                        wStatus = 'A'
                    };

                    TxtWinLoss = null;
                    TxtRolling = null;
                }
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;

                OperateTableHisResult.wUpdBy = base.UpdateUserRid ?? 0;
                OperateTableHisResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                OperateTableHisResult.wWinLoss = TxtWinLoss ?? 0;
                OperateTableHisResult.wRolling = TxtRolling ?? 0;
                OperateTableHisResult.RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U";

                SetOperateTableHisRt _rt = new SetOperateTableHisRt() {
                    pOperateTableHisLst = new List<GetOperateTableHis_ByRowIDResult>() { OperateTableHisResult }.ToArray()
                };
                OnlyMsgRp _rtn = await __repositoryDb.SetOperateTableHis(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
