using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RouteFerryDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RouteFerryDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        private GetRoute_MasterResult _oldRouteResult;
        #endregion private properties

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this.__routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }
        private bool __isEnableRoute;
        public bool IsEnableRoute {
            get { return this.__isEnableRoute; }
            set {
                Set(() => IsEnableRoute, ref __isEnableRoute, value);
            }
        }

        private string _vehicleType;
        public string VehicleType {
            get { return this._vehicleType; }
            set {
                Set(() => VehicleType, ref _vehicleType, value);
            }
        }
        private string _routeFromName;
        public string RouteFromName {
            get { return this._routeFromName; }
            set {
                Set(() => RouteFromName, ref _routeFromName, value);
            }
        }
        private string _routeToName;
        public string RouteToName {
            get { return this._routeToName; }
            set {
                Set(() => RouteToName, ref _routeToName, value);
            }
        }
        private bool __isTwoWay;
        public bool IsTwoWay {
            get { return this.__isTwoWay; }
            set {
                Set(() => IsTwoWay, ref __isTwoWay, value);

            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private GetRoute_MasterResult __RouteResultData;
        public GetRoute_MasterResult RouteResultData {
            get { return __RouteResultData; }
            set {
                Set(() => RouteResultData, ref __RouteResultData, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private Option __selectedRouteFrom;
        public Option SelectedRouteFrom {
            get {
                return __selectedRouteFrom;
            }
            set {
                Set(() => SelectedRouteFrom, ref __selectedRouteFrom, value);
                if (RouteResultData != null) { RouteResultData.wRouteFrom = value != null ? value.Key : string.Empty; }
            }
        }
        private Option __selectedRouteTo;
        public Option SelectedRouteTo {
            get {
                return __selectedRouteTo;
            }
            set {
                Set(() => SelectedRouteTo, ref __selectedRouteTo, value);
                if (RouteResultData != null) { RouteResultData.wRouteTo = value != null ? value.Key : string.Empty; }
            }
        }

        public RouteFerryDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROUTEFERRYDTL;
            ModuleTitle = "ROUTEFERRYDTL";
            TitleName = Lang.typeROUTEFERRYDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            LoadRouteDropDown();
            RouteResultData = new GetRoute_MasterResult();
            _oldRouteResult = new GetRoute_MasterResult();
            VehicleType = "FERRY";
            RouteResultData.wStatus = (char)Status.Active;
            IsActive = true;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetRoute_MasterResult _routeResult = ParamIn.bData as GetRoute_MasterResult;
                _oldRouteResult = ParamIn.bData as GetRoute_MasterResult;
                if (_routeResult != null) {
                    if (_routeResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    RouteResultData.RowID = _routeResult.RowID;
                    RouteResultData.wRouteFrom = _routeResult.wRouteFromCode;
                    if (RouteLst != null && RouteLst.Count > 0 && RouteResultData.wRouteFrom != null) {
                        SelectedRouteFrom = RouteLst.Where(obj => obj.Key == RouteResultData.wRouteFrom).FirstOrDefault();
                    }
                    RouteResultData.wRouteTo = _routeResult.wRouteToCode;
                    if (RouteLst != null && RouteLst.Count > 0 && RouteResultData.wRouteTo != null) {
                        SelectedRouteTo = RouteLst.Where(obj => obj.Key == RouteResultData.wRouteTo).FirstOrDefault();
                    }
                    VehicleType = RouteResultData.wVehicle = _routeResult.wVehicle;
                    RouteResultData.wSeqNo = _routeResult.wSeqNo;
                    RouteResultData.wStatus = _routeResult.wStatus;
                    SequenceNo = _routeResult.wSeqNo;
                    IsTwoWay = _routeResult.wIsTwoWay.Equals('Y');
                    UcUpdatedbyVM.wUpdByCName = _routeResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _routeResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _routeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _routeResult.wCreatedByCName;

                    UcUpdatedbyVM.IsShow = true;
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetRoute_MasterResult> record = ParamIn.bData as ObservableCollection<GetRoute_MasterResult>;
                if (record != null && record.Count > 0) {
                    RouteResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    RouteResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;
                _oldRouteResult.wSeqNo = SequenceNo.GetValueOrDefault();
                _oldRouteResult.wStatus = RouteResultData.wStatus;
                _oldRouteResult.wIsTwoWay = 'N';
            }

            LoadDropDown();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(RouteResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(RouteResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region ResetCommand
        public override void Run_ResetCommand() {
            RouteResultData = new GetRoute_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //出發地
            if (SelectedRouteFrom == null) {
                if (!string.IsNullOrWhiteSpace(RouteFromName) && RouteLst != null && RouteLst.Count > 0) {
                    if (RouteLst.Where(obj => obj.Title == RouteFromName).ToList().Count == 0) {
                        RouteFromName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteFrom)));
                        return false;
                    } else {
                        SelectedRouteFrom = RouteLst.Where(dl => dl.Title == RouteFromName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RouteFromName) && (RouteLst == null || RouteLst.Count == 0)) {
                    RouteFromName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteFrom)));
                    return false;
                }
            }
            //目的地
            if (SelectedRouteTo == null) {
                if (!string.IsNullOrWhiteSpace(RouteToName) && RouteLst != null && RouteLst.Count > 0) {
                    if (RouteLst.Where(obj => obj.Title == RouteToName).ToList().Count == 0) {
                        RouteToName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteTo)));
                        return false;
                    } else {
                        SelectedRouteTo = RouteLst.Where(dl => dl.Title == RouteToName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RouteToName) && (RouteLst == null || RouteLst.Count == 0)) {
                    RouteToName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteTo)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(RouteResultData.wRouteFrom) || RouteResultData.wRouteFrom.Trim() == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wRouteFrom)));
                return false;
            } else if (string.IsNullOrEmpty(RouteResultData.wRouteTo) || RouteResultData.wRouteTo.Trim() == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wRouteTo)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(RouteResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wSeqNo)));
                return false;
            } else if (RouteResultData.wRouteFrom.Trim() == RouteResultData.wRouteTo.Trim()) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wRouteInvalid, "{RouteFrom}"), string.Concat("{RouteTo}")));
                return false;
            } else if (RouteResultData.wStatus == null || RouteResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetRouteResult> list = new List<SetRouteResult>();
                list.Add(
                     new SetRouteResult {
                         RowID = RouteResultData.RowID,
                         wRouteFrom = RouteResultData.wRouteFrom,
                         wRouteTo = RouteResultData.wRouteTo,
                         wIsTwoWay = (IsTwoWay) ? 'Y' : 'N',
                         wVehicle = VehicleType,
                         wSeqNo = (int)SequenceNo,
                         wStatus = RouteResultData.wStatus,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetRouteRt rt = new SetRouteRt();
                SetRouteRp rp = new SetRouteRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = _repository.SetRoute(rt, ParamIn.bActionType);

                if (!rp.msg.Equals("OK") && rp.msg.Contains("50001")) {
                    string _msg = rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Route Details ", ParamIn.bActionType.ToString(), _msg));
                } else {
                    //当航线有更新 则设置mCRMRouteList为空，重新Load 航线
                    CRM.Share.Global.OptionLst.RouteLst.ClearRouteLst();
                    Run_CloseCommand();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Route Details ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareFerryHeliDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetRoute_MasterResult result = _oldRouteResult;
                List<SetRouteResult> list = new List<SetRouteResult>();
                list.Add(
                    new SetRouteResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wIsTwoWay = 'Y',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetRouteRt rt = new SetRouteRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetRoute(rt, ActionType.DELETE);
                if (_repository.SetRoute(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Route Delete", ex.Message));
            }
        }
        #endregion
        private bool CompareFerryHeliDtl() {
            char TwoWay = IsTwoWay == true ? 'Y' : 'N';
            if (RouteResultData.wRouteFrom != _oldRouteResult.wRouteFromCode)
                return true;
            if (RouteResultData.wRouteTo != _oldRouteResult.wRouteToCode)
                return true;
            if (SequenceNo != _oldRouteResult.wSeqNo)
                return true;
            if (RouteResultData.wStatus != _oldRouteResult.wStatus)
                return true;
            if (TwoWay != _oldRouteResult.wIsTwoWay)
                return true;

            return false;
        }

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadDropDown() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            foreach (Option result in CRMStatusOptionLst.Options)
                statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
            StatusLst = statusList;

        }

        private void LoadRouteDropDown() {


            ObservableCollection<Option> routeLst = new ObservableCollection<Option>();
            RouteLst = Helper.Utils.GetLookupList("FERRY_ROUTE_LOCATION");
            IsEnableRoute = true;
        }

    }
}
