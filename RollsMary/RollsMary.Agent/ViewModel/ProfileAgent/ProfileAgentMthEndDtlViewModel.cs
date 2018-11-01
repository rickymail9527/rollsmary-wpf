using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Agent.ViewModel.ProfileAgent {
    public class ProfileAgentMthEndDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentMthEndDtlViewModel>(TypeKey);
        }

        #region private properties

        private IAgentRepository __repository;
        #endregion private properties

        public ProfileAgentMthEndDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        #region getters and setters

        private GetProfileAgent_MthEndDtlResult _ProfileAgentMthEndDtlResult;
        public GetProfileAgent_MthEndDtlResult ProfileAgentMthEndDtlResult {
            get { return _ProfileAgentMthEndDtlResult; }
            set { Set(() => ProfileAgentMthEndDtlResult, ref _ProfileAgentMthEndDtlResult, value); }
        }

        private ObservableCollection<GetProfileAgent_MthEndDtlListResult> _ProfileAgentMthEndDtlLstResult;
        public ObservableCollection<GetProfileAgent_MthEndDtlListResult> ProfileAgentMthEndDtlLstResult {
            get { return _ProfileAgentMthEndDtlLstResult; }
            set { Set(() => ProfileAgentMthEndDtlLstResult, ref _ProfileAgentMthEndDtlLstResult, value); }
        }

        private ObservableCollection<GetProfileAgent_MthEndDtlListResult> _ProfileAgentMthEndDtlDnLstResult;
        public ObservableCollection<GetProfileAgent_MthEndDtlListResult> ProfileAgentMthEndDtlDnLstResult {
            get { return _ProfileAgentMthEndDtlDnLstResult; }
            set { Set(() => ProfileAgentMthEndDtlDnLstResult, ref _ProfileAgentMthEndDtlDnLstResult, value); }
        }

        private ObservableCollection<GetProfileAgent_PointSetDtlListResult> _ProfileAgent_PointSetDtlListResult;
        public ObservableCollection<GetProfileAgent_PointSetDtlListResult> ProfileAgent_PointSetDtlListResult {
            get { return _ProfileAgent_PointSetDtlListResult; }
            set { Set(() => ProfileAgent_PointSetDtlListResult, ref _ProfileAgent_PointSetDtlListResult, value); }
        }

        private ObservableCollection<GetProfileAgent_BPlayDtlListResult> _ProfileAgent_BPlayDtlListResult;
        public ObservableCollection<GetProfileAgent_BPlayDtlListResult> ProfileAgent_BPlayDtlListResult {
            get { return _ProfileAgent_BPlayDtlListResult; }
            set { Set(() => ProfileAgent_BPlayDtlListResult, ref _ProfileAgent_BPlayDtlListResult, value); }
        }

        private ObservableCollection<GetProfileAgent_PenaltySetDtlListResult> _ProfileAgent_PenaltySetDtlListResult;
        public ObservableCollection<GetProfileAgent_PenaltySetDtlListResult> ProfileAgent_PenaltySetDtlListResult {
            get { return _ProfileAgent_PenaltySetDtlListResult; }
            set { Set(() => ProfileAgent_PenaltySetDtlListResult, ref _ProfileAgent_PenaltySetDtlListResult, value); }
        }

        private int _PointCash = 50;
        public int PointCash {
            get { return _PointCash; }
            set { Set(() => PointCash, ref _PointCash, value); }
        }

        private bool _IsSpecialMarkerComm;
        public bool IsSpecialMarkerComm {
            get { return _IsSpecialMarkerComm; }
            set { Set(() => IsSpecialMarkerComm, ref _IsSpecialMarkerComm, value); }
        }

        private decimal _RollingAmt = 999;
        public decimal RollingAmt {
            get { return _RollingAmt; }
            set { Set(() => RollingAmt, ref _RollingAmt, value); }
        }

        private string _MarkerGrade = "1";
        public string MarkerGrade {
            get { return _MarkerGrade; }
            set { Set(() => MarkerGrade, ref _MarkerGrade, value); }
        }

        private ObservableCollection<GetProfileAgent_SettleInstantDtlListResult> _ProfileAgent_SettleInstantDtlListResult;
        public ObservableCollection<GetProfileAgent_SettleInstantDtlListResult> ProfileAgent_SettleInstantDtlListResult {
            get { return _ProfileAgent_SettleInstantDtlListResult; }
            set { Set(() => ProfileAgent_SettleInstantDtlListResult, ref _ProfileAgent_SettleInstantDtlListResult, value); }
        }

        private ObservableCollection<GetProfileAgent_SettleInstantDtlListResult> _ProfileAgent_SettleInstantDtlListDnResult;
        public ObservableCollection<GetProfileAgent_SettleInstantDtlListResult> ProfileAgent_SettleInstantDtlListDnResult {
            get { return _ProfileAgent_SettleInstantDtlListDnResult; }
            set { Set(() => ProfileAgent_SettleInstantDtlListDnResult, ref _ProfileAgent_SettleInstantDtlListDnResult, value); }
        }
        #endregion

        private RelayCommand<object> __popPageCommand;

        public RelayCommand<object> PopPageCommand {
            get {
                return __popPageCommand ??
                       (__popPageCommand =
                           new RelayCommand<object>(OnPopPageCommand, item => !IsBusy)
                       );
            }
        }

        private async void OnPopPageCommand(object pItem) {
            string _pType = (pItem as object[])[0].ToString();
            string _pValue = (pItem as object[])[1].ToString();
            //CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowDtlView), this.FunctionCd, new ModelBase() { bRefNo = tranNo },
            //                  false, ActionType.NONE, true, true, false);
            var _GridView = new GridView();

            GridViewColumn _Col_wCageName = new GridViewColumn { Header = "公司編號", DisplayMemberBinding = new Binding("wCageName") };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = "貨幣", DisplayMemberBinding = new Binding("wCurrCode") };
            GridViewColumn _Col_wClass1_CommBase = new GridViewColumn { Header = "1級\r\n佣金", DisplayMemberBinding = new Binding("wClass1_CommBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wClass1_PointBase = new GridViewColumn { Header = "積分", DisplayMemberBinding = new Binding("wClass1_PointBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wClass2_CommBase = new GridViewColumn { Header = "2級\r\n佣金", DisplayMemberBinding = new Binding("wClass2_CommBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wClass2_PointBase = new GridViewColumn { Header = "積分", DisplayMemberBinding = new Binding("wClass2_PointBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wClass3_CommBase = new GridViewColumn { Header = "3級\r\n佣金", DisplayMemberBinding = new Binding("wClass3_CommBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wClass3_PointBase = new GridViewColumn { Header = "積分", DisplayMemberBinding = new Binding("wClass3_PointBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };

            GridViewColumn _Col_wInstant_Comm_Adj = new GridViewColumn { Header = "即出\r\n佣金", DisplayMemberBinding = new Binding("wClass3_CommBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wInstant_Point_Adj = new GridViewColumn { Header = "積分", DisplayMemberBinding = new Binding("wClass3_PointBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };

            GridViewColumn _Col_wCash_MaxRate = new GridViewColumn { Header = "現金\r\n最高占成", DisplayMemberBinding = new Binding("wClass1_CommBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wMarker_MaxRate = new GridViewColumn { Header = "簽碼\r\n最高占成", DisplayMemberBinding = new Binding("wClass1_PointBase") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            if (_pType == "MthEnd") {
                _GridView.Columns.Add(_Col_wCageName);
                _GridView.Columns.Add(_Col_wCurrCode);
                _GridView.Columns.Add(_Col_wClass1_CommBase);
                _GridView.Columns.Add(_Col_wClass1_PointBase);
                _GridView.Columns.Add(_Col_wClass2_CommBase);
                _GridView.Columns.Add(_Col_wClass2_PointBase);
                _GridView.Columns.Add(_Col_wClass3_CommBase);
                _GridView.Columns.Add(_Col_wClass3_PointBase);
            } else if (_pType == "Instant") {
                _GridView.Columns.Add(_Col_wCageName);
                _GridView.Columns.Add(_Col_wCurrCode);
                _GridView.Columns.Add(_Col_wClass1_CommBase);
                _GridView.Columns.Add(_Col_wClass1_PointBase);
                _GridView.Columns.Add(_Col_wClass2_CommBase);
                _GridView.Columns.Add(_Col_wClass2_PointBase);
                _GridView.Columns.Add(_Col_wClass3_CommBase);
                _GridView.Columns.Add(_Col_wClass3_PointBase);
                _GridView.Columns.Add(_Col_wInstant_Comm_Adj);
                _GridView.Columns.Add(_Col_wInstant_Point_Adj);
            } else if (_pType == "BPlay") {
                _GridView.Columns.Add(_Col_wCageName);
                _GridView.Columns.Add(_Col_wCurrCode);
                _GridView.Columns.Add(_Col_wCash_MaxRate);
                _GridView.Columns.Add(_Col_wMarker_MaxRate);
            }

            var _rp = await __repository.GetProfileAgent_MthEndMstList(new GetProfileAgent_MthEndMstListRt() { pSetType = "MTHEND", pRegionGrp = _pValue, pCompNo = 0, pCageCodeIn = "", pCurrCode = "" });
            if (_rp.msg == "OK") {
                List<object> data = new List<object>(_rp.wLst);
                CreatePopup_List(new PopupListModel() {
                    pView = _GridView,
                    pDataSet = data,
                    pTitle = Lang.txtDetailInfo
                });
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
        }

        #region public function

        //Command Function
        public override bool Before_SaveCommand() {
            //if (OpFollowShiftResult.wShiftName == null || OpFollowShiftResult.wShortName == null || OpFollowShiftResult.wStatus == null) {
            //    ShowMessage(DialogType.Caution, Lang.msgFollowShiftInput);
            //    return false;
            //}
            //if (OpFollowShiftResult.wIsUnlimited == "N" && (OpFollowShiftResult.wStartTime > OpFollowShiftResult.wEndTime)) {
            //    ShowMessage(DialogType.Caution, Lang.msgStartTimeLagerThanEndTime);
            //    return false;
            //}
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PROFILEAGENTMTHENDDTL;
            ModuleTitle = Lang.typePROFILEAGENTMTHENDDTL_Core;
            SetDtlTitleName(Lang.typePROFILEAGENTMTHENDDTL_Core);

            base.Set_ViewModel();

        }
        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    var defTime = new System.TimeSpan(0, 0, 0);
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

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion

        #region private Function
        private async void LoadData() {
            IsBusy = true;
            try {
                //Agent信息
                var _rpAgent = await __repository.GetProfileAgent_MthEndDtl(new GetProfileAgent_MthEndDtlRt() { pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpAgent.msg == "OK") {
                    ProfileAgentMthEndDtlResult = _rpAgent.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rpAgent.msg);
                }

                //月結條件
                var _rpMthEnd = await __repository.GetProfileAgent_MthEndDtlList(new GetProfileAgent_MthEndDtlListRt() { pSetType = "MTHEND", pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpMthEnd.msg == "OK") {
                    ProfileAgentMthEndDtlLstResult = new ObservableCollection<GetProfileAgent_MthEndDtlListResult>(_rpMthEnd.wLst.Where(w => w.wSetType == "AGENT"));
                    ProfileAgentMthEndDtlDnLstResult = new ObservableCollection<GetProfileAgent_MthEndDtlListResult>(_rpMthEnd.wLst.Where(w => w.wSetType == "AGENTDN"));
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rpMthEnd.msg);
                }

                //積分期限
                var _rpPointSetDtl = await __repository.GetProfileAgent_PointSetDtlList(new GetProfileAgent_PointSetDtlListRt() { pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpPointSetDtl.msg == "OK") {
                    ProfileAgent_PointSetDtlListResult = new ObservableCollection<GetProfileAgent_PointSetDtlListResult>(_rpPointSetDtl.wLst);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rpPointSetDtl.msg);
                }

                //即出條件
                var _rpInstant = await __repository.GetProfileAgent_SettleInstantDtlList(new GetProfileAgent_SettleInstantDtlListRt() { pProfileSetType = "INSTANTSETTLE", pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpInstant.msg == "OK") {
                    ProfileAgent_SettleInstantDtlListResult = new ObservableCollection<GetProfileAgent_SettleInstantDtlListResult>(_rpInstant.wLst.Where(w => w.wSetType == "AGENT"));
                    ProfileAgent_SettleInstantDtlListDnResult = new ObservableCollection<GetProfileAgent_SettleInstantDtlListResult>(_rpInstant.wLst.Where(w => w.wSetType == "AGENTDN"));
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rpInstant.msg);
                }

                //B佣
                var _rpBPlay = await __repository.GetProfileAgent_BPlayDtlList(new GetProfileAgent_BPlayDtlListRt() { pSetType = "BPLAY", pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpBPlay.msg == "OK") {
                    ProfileAgent_BPlayDtlListResult = new ObservableCollection<GetProfileAgent_BPlayDtlListResult>(_rpBPlay.wLst);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rpBPlay.msg);
                }

                //罚息设定
                var _rpPenaltySetDtl = await __repository.GetProfileAgent_PenaltySetDtlList(new GetProfileAgent_PenaltySetDtlListRt() { pSetType = "PENALTYSET", pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpPenaltySetDtl.msg == "OK") {
                    ProfileAgent_PenaltySetDtlListResult = new ObservableCollection<GetProfileAgent_PenaltySetDtlListResult>(_rpPenaltySetDtl.wLst);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rpPenaltySetDtl.msg);
                }
            } catch (System.Exception) {

                throw;
            } finally {
                IsBusy = false;
            }


        }

        private async void SaveData() {
            //OpFollowShiftResult.wUpdBy = base.UpdateUserRid ?? 0;
            //OpFollowShiftResult.RecordState = PageActionType == ActionType.INSERT ? 'I' : 'U';
            //OpFollowShiftResult.wIsStartNextDay = OpFollowShiftResult.wStartTime.Ticks == 0 ? "Y" : "N";
            //List<GetMOpFollowShift_ByRowIDResult> lst = new List<GetMOpFollowShift_ByRowIDResult>();
            //lst.Add(OpFollowShiftResult);
            //var _rtn = await __repository.SetProcessMOpFollowShift(new SetProcessMOpFollowShiftRt() {
            //    pMOpFollowShiftLst = lst.ToArray(),
            //    pReturnResultSet = 'N'
            //});
            //if (_rtn.msg == "OK") {
            //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //    base.Run_CloseCommand();
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            //}
        }

        #endregion
    }
}