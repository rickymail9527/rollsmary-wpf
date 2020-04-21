using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class RouteFerryDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RouteFerryDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private GetRoute_MasterResult __oldRouteResult = new GetRoute_MasterResult();
        private GetRoute_MasterResult __routeResult = new GetRoute_MasterResult { wStatus = 'A' };
        public GetRoute_MasterResult RouteResult {
            get { return __routeResult; }
            set { Set(() => RouteResult, ref __routeResult, value); }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedRouteFrom;
        public Option SelectedRouteFrom {
            get { return __selectedRouteFrom; }
            set {
                Set(() => SelectedRouteFrom, ref __selectedRouteFrom, value);
                if (RouteResult != null) {
                    RouteResult.wRouteFrom = (value?.Key).IsNull(string.Empty);
                }
            }
        }
        private Option __selectedRouteTo;
        public Option SelectedRouteTo {
            get { return __selectedRouteTo; }
            set {
                Set(() => SelectedRouteTo, ref __selectedRouteTo, value);
                if (RouteResult != null) {
                    RouteResult.wRouteTo = (value?.Key).IsNull(string.Empty);
                }
            }
        }

        private string __routeFromName;
        public string RouteFromName {
            get { return __routeFromName; }
            set { Set(() => RouteFromName, ref __routeFromName, value); }
        }

        private string __routeToName;
        public string RouteToName {
            get { return this.__routeToName; }
            set { Set(() => RouteToName, ref __routeToName, value); }
        }

        private bool __isTwoWay;
        public bool IsTwoWay {
            get { return this.__isTwoWay; }
            set { Set(() => IsTwoWay, ref __isTwoWay, value); }
        }

        private int? __sequenceNo;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public RouteFerryDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROUTEFERRYDTL;
            ModuleTitle = "ROUTEFERRYDTL";
            TitleName = Lang.typeROUTEFERRYDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var _routeResult = __oldRouteResult = ParamIn.bData as GetRoute_MasterResult;

                if (_routeResult != null) {
                    IsActive = _routeResult.wStatus == 'T';
                    IsTwoWay = _routeResult.wIsTwoWay == 'Y';
                    SequenceNo = _routeResult.wSeqNo;
                    RouteResult.RowID = _routeResult.RowID;
                    RouteResult.wRouteFrom = _routeResult.wRouteFromCode;
                    RouteResult.wRouteTo = _routeResult.wRouteToCode;
                    RouteResult.wSeqNo = _routeResult.wSeqNo;
                    RouteResult.wStatus = _routeResult.wStatus;

                    UcUpdatedbyVM.wUpdByCName = _routeResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _routeResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _routeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _routeResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;

                    SelectedRouteFrom = RouteLst.FirstOrDefault(item => item.Key == RouteResult.wRouteFrom);
                    SelectedRouteTo = RouteLst.FirstOrDefault(item => item.Key == RouteResult.wRouteTo);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetRoute_MasterResult>;

                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                RouteResult.wSeqNo = SequenceNo.GetValueOrDefault(1);

                __oldRouteResult.wSeqNo = SequenceNo.GetValueOrDefault();
                __oldRouteResult.wStatus = RouteResult.wStatus;
                __oldRouteResult.wIsTwoWay = 'N';

                UcUpdatedbyVM.IsShow = false;
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //出發地
            if (SelectedRouteFrom == null) {
                if (!string.IsNullOrWhiteSpace(RouteFromName)) {
                    SelectedRouteFrom = RouteLst?.FirstOrDefault(item => item.Title == RouteFromName);

                    if (SelectedRouteFrom == null) {
                        RouteFromName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wRouteFrom));
                        return false;
                    }
                }
            }

            //目的地
            if (SelectedRouteTo == null) {
                if (!string.IsNullOrWhiteSpace(RouteToName)) {
                    SelectedRouteTo = RouteLst?.FirstOrDefault(item => item.Title == RouteToName);

                    if (SelectedRouteTo == null) {
                        RouteToName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteTo)));
                        return false;
                    }
                }
            }

            if (string.IsNullOrEmpty(RouteResult.wRouteFrom) || RouteResult.wRouteFrom.Trim() == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wRouteFrom)));
                return false;
            } else if (string.IsNullOrEmpty(RouteResult.wRouteTo) || RouteResult.wRouteTo.Trim() == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wRouteTo)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(RouteResult.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wSeqNo)));
                return false;
            } else if (RouteResult.wRouteFrom.Trim() == RouteResult.wRouteTo.Trim()) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wRouteInvalid, "{RouteFrom}"), string.Concat("{RouteTo}")));
                return false;
            } else if (RouteResult.wStatus == null || RouteResult.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetRouteRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetRouteResult {
                            wVehicle = "FERRY",
                            RowID = RouteResult.RowID,
                             wRouteFrom = RouteResult.wRouteFrom,
                             wRouteTo = RouteResult.wRouteTo,
                             wIsTwoWay = IsTwoWay ? 'Y' : 'N',
                             wSeqNo = SequenceNo.GetValueOrDefault(1),
                             wStatus = RouteResult.wStatus,
                             wUpdBy = pUpdBy,
                             wUpdDt = DateTime.Now,
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetRoute(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.RouteLst.ClearRouteLst(); //当航线有更新 则设置mCRMRouteList为空，重新Load 航线

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ferry Route Setting", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ferry Route Setting", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRouteSetting();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override async void Run_DelCommand() {
            if (!this.IsBusy && __oldRouteResult != null) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetRouteRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetRouteResult {
                            RowID = __oldRouteResult.RowID,
                            wStatus = 'A',
                            wUpdBy = pUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetRoute(_rt, ActionType.DELETE));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.RouteLst.ClearRouteLst(); //当航线有更新 则设置mCRMRouteList为空，重新Load 航线

                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Route Setting Delete", _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Route Setting Delete", e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }
        #endregion

        private void LoadDropDownData() {
            RouteLst = Helper.Utils.GetLookupList("FERRY_ROUTE_LOCATION");
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
        }

        private bool CompareRouteSetting() {
            if (RouteResult.wRouteFrom != __oldRouteResult.wRouteFromCode)
                return true;

            if (RouteResult.wRouteTo != __oldRouteResult.wRouteToCode)
                return true;

            if (SequenceNo != __oldRouteResult.wSeqNo)
                return true;

            if (RouteResult.wStatus != __oldRouteResult.wStatus)
                return true;

            if (__oldRouteResult.wIsTwoWay != (IsTwoWay == true ? 'Y' : 'N'))
                return true;

            return false;
        }
    }
}
