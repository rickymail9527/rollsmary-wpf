using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel.ProfileAgent {
    public class ProfileAgentPointSetMstDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentMthEndUtilViewModel>(TypeKey);
        }

        #region Constructor
        public ProfileAgentPointSetMstDtlViewModel() {
            __repository = new AgentRepository();
        }
        #endregion

        #region private properties

        private IAgentRepository __repository;
        #endregion private properties

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PROFILEAGENTPOINTSETMSTDTL;
            ModuleTitle = Lang.typePROFILEAGENTPOINTSETMSTDTL_Core;
            SetDtlTitleName(Lang.typePROFILEAGENTPOINTSETMSTDTL_Core);

            base.Set_ViewModel();
        }

        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    //var defTime = new System.TimeSpan(0, 0, 0);
                    //OpFollowShiftResult = new GetMOpFollowShift_ByRowIDResult() { RowID = -1, wStartTime = defTime, wEndTime = defTime, wIsUnlimited = "N" };
                    break;
                case ActionType.EDIT:
                    LoadData();
                    break;
                default:
                    break;
            }
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region Getter / Setter
        private ObservableCollection<GetProfileAgent_PointSetMstDtlListResult> _ProfileAgent_PointSetMstDtlListResult;
        public ObservableCollection<GetProfileAgent_PointSetMstDtlListResult> ProfileAgent_PointSetMstDtlListResult {
            get {
                if (_ProfileAgent_PointSetMstDtlListResult == null) {
                    _ProfileAgent_PointSetMstDtlListResult = new ObservableCollection<GetProfileAgent_PointSetMstDtlListResult>();
                }
                return _ProfileAgent_PointSetMstDtlListResult;
            }
            set { Set(() => ProfileAgent_PointSetMstDtlListResult, ref _ProfileAgent_PointSetMstDtlListResult, value); }
        }
        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetProfileAgent_PointSetMstDtlListRt _rt = new GetProfileAgent_PointSetMstDtlListRt() {
                    pLocGrp = ParamIn.bData is string ? ParamIn.bData.ToString() : string.Empty
                };

                GetProfileAgent_PointSetMstDtlListRp _rp = await __repository.GetProfileAgent_PointSetMstDtlList(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Length > 0) {
                        ProfileAgent_PointSetMstDtlListResult = new ObservableCollection<GetProfileAgent_PointSetMstDtlListResult>(_rp.wLst);

                    } else {
                        if (ProfileAgent_PointSetMstDtlListResult != null) {
                            ProfileAgent_PointSetMstDtlListResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
            }

        }

        private async void SaveData() {
            base.Run_CloseCommand();
        }
        #endregion
    }
}
