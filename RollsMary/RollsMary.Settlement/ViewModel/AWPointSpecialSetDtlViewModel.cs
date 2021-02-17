using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Settlement.ViewModel {
    public class AWPointSpecialSetDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                _UcAgentVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AWPointSpecialSetDtlViewModel>(TypeKey);
        }


        #region private properties

        private ISettlementRepository __repository = new SettlementRepository();


        #endregion

        #region Constructor
        public AWPointSpecialSetDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTWYNNPOINTSPECIALSETDTL;
            SetDtlTitleName(Lang.typeAGENTWYNNPOINTSPECIALSETDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_DelCommand() {
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            SaveData(ActionType.DELETE);
            base.Run_DelCommand();
        }


        public override void Run_SaveCommand() {

            SaveData(PageActionType);
            base.Run_SaveCommand();
        }

        #endregion


        #region getter and setter



        private bool _IsChangeStatus;
        public bool IsChangeStatus {
            get {
                return _IsChangeStatus;
            }
            set {
                Set(() => IsChangeStatus, ref _IsChangeStatus, value);
            }
        }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(FunctionCd);
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }



        private GetAgentWynnPointSpecialSetByRowIDResult _AgentWynnPointSpecialSetByRowIDResult;
        public GetAgentWynnPointSpecialSetByRowIDResult AgentWynnPointSpecialSetByRowIDResult {
            get {
                return _AgentWynnPointSpecialSetByRowIDResult;
            }

            set {
                Set(() => AgentWynnPointSpecialSetByRowIDResult, ref _AgentWynnPointSpecialSetByRowIDResult, value);
            }
        }

        private List<GetWynnPointByAgentResult> _WynnPointByAgentResult;
        public List<GetWynnPointByAgentResult> WynnPointByAgentResult {
            get { return _WynnPointByAgentResult; }
            set {
                Set(() => WynnPointByAgentResult, ref _WynnPointByAgentResult, value);
                Raise_PointInfo();
            }
        }

        private void Raise_PointInfo() {
            RaisePropertyChanged("WYNN_POINT");
            RaisePropertyChanged("WYNN_NONSHAR");
        }

        public GetWynnPointByAgentResult WYNN_POINT {
            get {
                if (WynnPointByAgentResult != null) {
                    return WynnPointByAgentResult.Where(q => q.wPointType == "WYNN_POINT").FirstOrDefault();
                } else {
                    return null;
                }
            }
        }

        public GetWynnPointByAgentResult WYNN_NONSHAR {
            get {
                if (WynnPointByAgentResult != null) {
                    return WynnPointByAgentResult.Where(q => q.wPointType == "WYNN_NONSHARE_POINT").FirstOrDefault();
                } else {
                    return null;
                }
            }

        }


        #endregion

        #region private function



        private async void LoadData() {
            if (ParamIn.bActionType == ActionType.INSERT) {
                AgentWynnPointSpecialSetByRowIDResult = new GetAgentWynnPointSpecialSetByRowIDResult {
                    RecStatus = "ACTIVE",
                    RecordState = "I"
                };
                IsChangeStatus = false;
                PageActionType = ActionType.INSERT;
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                GetAgentWynnPointSpecialSetByRowIDRt _rt = new GetAgentWynnPointSpecialSetByRowIDRt() { pRowID = (ParamIn == null) ? -1 : ParamIn.bRowID };
                GetAgentWynnPointSpecialSetByRowIDRp _c = await __repository.GetAgentWynnPointSpecialSetByRowIDRp(_rt);
                if (_c.msg == "OK") {
                    AgentWynnPointSpecialSetByRowIDResult = new GetAgentWynnPointSpecialSetByRowIDResult();
                    AgentWynnPointSpecialSetByRowIDResult = _c.wAWPonitSpecialSetByRowID;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

                if (AgentWynnPointSpecialSetByRowIDResult == null) {
                    AgentWynnPointSpecialSetByRowIDResult = new GetAgentWynnPointSpecialSetByRowIDResult() { RowID = -1 };
                }

                if (!string.IsNullOrEmpty(AgentWynnPointSpecialSetByRowIDResult.AgentCodeIn)) {
                    _UcAgentVM.wAgentCodeIn = AgentWynnPointSpecialSetByRowIDResult.AgentCodeIn;
                    _UcAgentVM.wIsEnabled = false;
                }
                if (!(AgentWynnPointSpecialSetByRowIDResult.RecStatus == "ACTIVE")) {
                    IsChangeStatus = false;
                } else {
                    IsChangeStatus = true;
                }
                PageActionType = ActionType.UPDATE;

            }

        }

        //OP#27709 新增一行 顯示永利通用積分 永利不通用積分
        private async void LoadDataWynnPoint() {
            GetWynnPointByAgentRp _rp = new GetWynnPointByAgentRp();
            GetWynnPointByAgentRt _rt = new GetWynnPointByAgentRt() {
                //pYearMth = "201902",
                pYearMth = DateTime.Now.ToString("yyyyMM"),
                pAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn
            };
            _rp = await __repository.GetWynnPointByAgent(_rt);
            if (_rp.msg == "OK") {
                WynnPointByAgentResult = new List<GetWynnPointByAgentResult>(_rp.wLst);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }


        }


        private async void SaveData(ActionType _actionType) {
            AgentWynnPointSpecialSetByRowIDResult.CompNo = LoginInfo.wCompNo;
            SetProcessAgentWynnPointSpecialSetRt _rt = new SetProcessAgentWynnPointSpecialSetRt() { bMainCompNo = LoginInfo.wCompMainNo };

            if (_actionType == ActionType.INSERT) {
                AgentWynnPointSpecialSetByRowIDResult.RecordState = "I";
                AgentWynnPointSpecialSetByRowIDResult.CrtBy = base.UpdateUserRid ?? 0;
                //AgentWynnPointSpecialSetByRowIDResult.CrtByCName = base.UpdateUserRid.ToString();

            } else if (_actionType == ActionType.UPDATE) {
                AgentWynnPointSpecialSetByRowIDResult.RecordState = "U";
                //AgentWynnPointSpecialSetByRowIDResult.UpdDT = Utils.Now;
            }
            AgentWynnPointSpecialSetByRowIDResult.UpdBy = base.UpdateUserRid ?? 0;
            AgentWynnPointSpecialSetByRowIDResult.CompNo = LoginInfo.wCompNo;
            AgentWynnPointSpecialSetByRowIDResult.CageCodeIn = LoginInfo.wCageCodeIn;
            AgentWynnPointSpecialSetByRowIDResult.AgentCodeIn = UcAgentVM.wAgentCodeIn;

            List<GetAgentWynnPointSpecialSetByRowIDResult> _lst = new List<GetAgentWynnPointSpecialSetByRowIDResult> {
                AgentWynnPointSpecialSetByRowIDResult
            };


            SetProcessAgentWynnPointSpecialSetRp _rp = await __repository.SetProcessAgentWynnPointSpecialSetRp(_lst, 'Y');
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }


        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            var obj = (UcAgentViewModel)sender;
            if (e.PropertyName == "AgentData" && obj.AgentData != null) {
                LoadDataWynnPoint();
            }
        }


        #endregion



    }
}
