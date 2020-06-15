using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class RouteHeliDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RouteHeliDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetRouteLstResult __oldRouteResult = new GetRouteLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetRouteLstResult __routeResult;
        public GetRouteLstResult RouteResult {
            get { return __routeResult ?? (__routeResult = new GetRouteLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => RouteResult, ref __routeResult, value); }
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
                RouteResult.wRouteFrom = (value?.Key).IsNull(string.Empty);
            }
        }
        private Option __selectedRouteTo;
        public Option SelectedRouteTo {
            get { return __selectedRouteTo; }
            set {
                Set(() => SelectedRouteTo, ref __selectedRouteTo, value);
                RouteResult.wRouteTo = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __routeFromName;
        public string RouteFromName {
            get { return __routeFromName; }
            set { Set(() => RouteFromName, ref __routeFromName, value); }
        }

        private string __routeToName;
        public string RouteToName {
            get { return __routeToName; }
            set { Set(() => RouteToName, ref __routeToName, value); }
        }

        private string __vehicleType = "HELI";
        public string VehicleType {
            get { return __vehicleType; }
            set { Set(() => VehicleType, ref __vehicleType, value); }
        }

        private int? __sequenceNo = 1;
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
        public RouteHeliDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROUTEHELIDTL;
            ModuleTitle = "ROUTEHELIDTL";
            TitleName = Lang.typeROUTEHELIDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetRouteLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                RouteResult.wSeqNo = SequenceNo.Value;
                __oldRouteResult.wSeqNo = SequenceNo.Value;

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldRouteResult = ParamIn.bData as GetRouteLstResult;

                if (__oldRouteResult != null) {
                    RouteResult.RowID = __oldRouteResult.RowID;
                    RouteResult.wRouteFrom = __oldRouteResult.wRouteFromCode;
                    RouteResult.wRouteTo = __oldRouteResult.wRouteToCode;
                    RouteResult.wVehicle = __oldRouteResult.wVehicle;
                    RouteResult.wSeqNo = __oldRouteResult.wSeqNo;
                    RouteResult.wStatus = __oldRouteResult.wStatus;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldRouteResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldRouteResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldRouteResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldRouteResult.wUpdByCName;

                    SequenceNo = __oldRouteResult.wSeqNo;
                    VehicleType = __oldRouteResult.wVehicle;

                    SelectedRouteFrom = RouteLst.FirstOrDefault(item => item.Key == RouteResult.wRouteFrom);
                    SelectedRouteTo = RouteLst.FirstOrDefault(item => item.Key == RouteResult.wRouteTo);

                    this.IsActive = __oldRouteResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //出發地
            if (SelectedRouteFrom == null && !string.IsNullOrWhiteSpace(RouteFromName)) {
                SelectedRouteFrom = RouteLst.FirstOrDefault(item => item.Title == RouteFromName);
                if (SelectedRouteFrom == null) {
                    RouteFromName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteFrom)));
                    return false;
                }
            }

            //目的地
            if (SelectedRouteTo == null && !string.IsNullOrWhiteSpace(RouteToName)) {
                SelectedRouteTo = RouteLst.FirstOrDefault(item => item.Title == RouteToName);
                if (SelectedRouteTo == null) {
                    RouteToName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRouteTo)));
                    return false;
                }
            }

            if (RouteResult.wRouteFrom.IsNull("0") == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wRouteFrom)));
                return false;
            } else if (RouteResult.wRouteTo.IsNull("0") == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wRouteTo)));
                return false;
            } else if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoute, " " + Lang.wSeqNo)));
                return false;
            } else if (RouteResult.wRouteFrom.Trim() == RouteResult.wRouteTo.Trim()) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wRouteInvalid, "{RouteFrom}"), string.Concat("{RouteTo}")));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(RouteResult.wStatus.GetValueOrDefault())) {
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
                             RowID = RouteResult.RowID,
                             wRouteFrom = RouteResult.wRouteFrom,
                             wRouteTo = RouteResult.wRouteTo,
                             wIsTwoWay = 'N',
                             wVehicle = VehicleType,
                             wSeqNo = (int)SequenceNo,
                             wStatus = RouteResult.wStatus,
                             wUpdBy = pUpdBy,
                             wUpdDt = DateTime.Now,
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetRoute(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        //当航线有更新 则设置mCRMRouteList为空，重新Load 航线
                        CRM.Share.Global.OptionLst.RouteLst.Cleanup();

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Heli Route", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Heli Route", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRouteHeliDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            RouteLst = LookupLst.Get("HELICOPTER_ROUTE_LOCATION");
            StatusLst = new ObservableCollection<Option>(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key }));
        }

        private bool CompareRouteHeliDtl() {
            if (RouteResult.wRouteFrom != __oldRouteResult.wRouteFromCode)
                return true;
            if (RouteResult.wRouteTo != __oldRouteResult.wRouteToCode)
                return true;
            if (SequenceNo != __oldRouteResult.wSeqNo)
                return true;
            if (RouteResult.wStatus != __oldRouteResult.wStatus)
                return true;

            return false;
        }
        #endregion
    }
}