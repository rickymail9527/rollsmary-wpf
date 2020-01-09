using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel {
    public class KPICommSetDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<KPICommSetDtlViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();
        private GetRoleTargetRt _paramIn = new GetRoleTargetRt();
        private ActionType __ActionType;
        private DataList<GetKPICommSetResult> _DataSet_KPICommSet;
        public DataList<GetKPICommSetResult> DataSet_KPICommSet { get { return _DataSet_KPICommSet; } set { Set(() => DataSet_KPICommSet, ref _DataSet_KPICommSet, value); } }
        private GetKPICommSetResult _Filter_KPICommSet = null;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.KPICOMMSETDTL;
            base.TitleName = Lang.typeKPICOMMSETDTL_Core;
            //SetDtlTitleName(Lang.typeROLETARGETDTL_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                __ActionType = ParamIn.bActionType;
                switch (ParamIn.bActionType) {
                    case ActionType.UPDATE:
                        _Filter_KPICommSet = ParamIn.bData as GetKPICommSetResult;
                        LoadData();
                        //LoadTeamList();
                        break;
                    case ActionType.INSERT:
                        _Filter_KPICommSet = ParamIn.bData as GetKPICommSetResult;
                        LoadData();
                        break;
                }
                base.Preload();
            }
        }


        //Command Function
        public override bool Before_SaveCommand() {
            //if (RoleTargetResult.wCompNo == null || string.IsNullOrEmpty(RoleTargetResult.wCName)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #region Function

        private async void LoadData() {
            try {

                IsBusy = true;
                GetKPICommSetRt _rt = new GetKPICommSetRt();

                if (__ActionType == ActionType.INSERT) {
                    _rt = new GetKPICommSetRt() {
                        pRowID = 0,
                        pYear = _Filter_KPICommSet.wYear,
                        pMth = _Filter_KPICommSet.wMonth,
                        pDeptRID = 0,
                        pGroup = null,
                        pTeamLocation = null,
                        pAddRecord = "Y"
                    };
                } else if (__ActionType == ActionType.UPDATE) {
                    _rt = new GetKPICommSetRt() {
                        pRowID = 0,
                        pYear = _Filter_KPICommSet.wYear,
                        pMth = _Filter_KPICommSet.wMonth,
                        pDeptRID = _Filter_KPICommSet.wDeptRid,
                        pGroup = _Filter_KPICommSet.wGroupID,
                        pTeamLocation = _Filter_KPICommSet.wLocation,
                        pAddRecord = "N"
                    };
                }

                GetKPICommSetRp _u = await _repository.GetKPICommSetAsync(_rt);

                if (_u.wRecordCount > 0) {
                    foreach (var item in _u.wLst) {
                        if (__ActionType == ActionType.INSERT) {
                            item.wYear = _Filter_KPICommSet.wYear;
                            item.wMonth = _Filter_KPICommSet.wMonth;
                        }
                    }
                    DataSet_KPICommSet = new DataList<GetKPICommSetResult>(_u.wLst);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SaveData() {
            IsBusy = true;
            try {
                List<GetKPICommSetResult> updateData = null;

                if (__ActionType == ActionType.INSERT)
                    updateData = DataSet_KPICommSet.ToList();
                else
                    updateData = DataSet_KPICommSet.GetChange().ToList();

                foreach (var item in updateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wUpdDt = DateTime.Now;
                    item.RecordState = "U";
                    if (__ActionType == ActionType.INSERT) {
                        item.wYear = _Filter_KPICommSet.wYear;
                        item.wMonth = _Filter_KPICommSet.wMonth;
                        item.RecordState = "I";
                    }
                }

                SetKPICommSetRt _rt = new SetKPICommSetRt() {
                    pData = updateData.ToArray(),
                    bMainCompNo = LoginInfo.wCompNo
                };

                SetKPICommSetRp _u = _repository.SetKPICommSet(_rt);

                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}