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
    class RouteTicketDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RouteTicketDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;

        #endregion private properties

        private ObservableCollection<Option> _ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return this._ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref _ticketTypeLst, value);
            }
        }

        private ObservableCollection<Option> _routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this._routeLst; }
            set {
                Set(() => RouteLst, ref _routeLst, value);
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

        private GetRouteTicketResult[] __RouteTicketResultLst;
        public GetRouteTicketResult[] RouteTicketResultLst {

            get { return __RouteTicketResultLst; }
            set {

                Set(() => RouteTicketResultLst, ref __RouteTicketResultLst, value);
                RaisePropertyChanged("RouteTicketResultLst");
            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
                RaisePropertyChanged("SequenceNo");
            }
        }
        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private GetRouteTicketResult __RouteTicketResultData;
        public GetRouteTicketResult RouteTicketResultData {

            get { return __RouteTicketResultData; }
            set {

                Set(() => RouteTicketResultData, ref __RouteTicketResultData, value);
                RaisePropertyChanged("RouteTicketResultData");
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                RaisePropertyChanged("IsActive");
            }
        }

        public RouteTicketDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROUTETICKETDTL;
            ModuleTitle = "ROUTETICKETDTL";
            TitleName = Lang.typeROUTETICKETDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            RouteTicketResultData = new GetRouteTicketResult();
            IsActive = true;
            RouteTicketResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetRouteTicketResult _routeTicketResult = ParamIn.bData as GetRouteTicketResult;
                if (_routeTicketResult != null) {
                    if (_routeTicketResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    RouteTicketResultData.RowID = _routeTicketResult.RowID;
                    RouteTicketResultData.wRouteRid = _routeTicketResult.wRouteRid;
                    RouteTicketResultData.wTicketType = _routeTicketResult.wTicketType;
                    RouteTicketResultData.wStatus = _routeTicketResult.wStatus;
                    RouteTicketResultData.wSeqNo = _routeTicketResult.wSeqNo;
                    SequenceNo = _routeTicketResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _routeTicketResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _routeTicketResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _routeTicketResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _routeTicketResult.wCreatedByCName;

                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetRouteTicketResult> record = ParamIn.bData as ObservableCollection<GetRouteTicketResult>;
                if (record != null && record.Count > 0) {
                    RouteTicketResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    RouteTicketResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;
            }

            LoadData();
            LoadRouteTicketData();

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            RouteTicketResultData = new GetRouteTicketResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {

            if (string.IsNullOrEmpty(RouteTicketResultData.wTicketType) || RouteTicketResultData.wTicketType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRouteTicket, " " + Lang.wTicketType)));
                return false;
            } else if (RouteTicketResultData.wStatus == null || RouteTicketResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRouteTicket, " " + Lang.wStatus)));
                return false;
            } else if (RouteTicketResultData.wRouteRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRouteTicket, " " + Lang.wRoute)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRouteTicket, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(RouteTicketResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRouteTicket, " " + Lang.wSeqNo)));
                return false;
            }

            if (!BeforeSaveRouteTicketData()) {
                return false;
            }
            return base.Before_SaveCommand();
        }

        private bool BeforeSaveRouteTicketData() {
            if (RouteTicketResultLst != null && RouteTicketResultLst.Length > 0) {
                if (RouteTicketResultLst.Any(x => (x.wRouteRid.ToString().ToLower() == RouteTicketResultData.wRouteRid.ToString().ToLower()) && x.wTicketTypeCode.ToLower() == RouteTicketResultData.wTicketType.ToLower() && x.RowID != RouteTicketResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wRouteTicket, " " + Lang.wTicketType)));
                    return false;
                }
            }
            return true;
        }

        public override void Run_SaveCommand() {

            try {

                List<SetRouteTicketResult> list = new List<SetRouteTicketResult>();
                list.Add(

                new SetRouteTicketResult {

                    RowID = RouteTicketResultData.RowID,
                    wRouteRid = RouteTicketResultData.wRouteRid,
                    wTicketType = RouteTicketResultData.wTicketType,
                    wStatus = RouteTicketResultData.wStatus,
                    wSeqNo = (int)SequenceNo,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                });

                SetRouteTicketRt rt = new SetRouteTicketRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                _repository.SetRouteTicket(rt, ParamIn.bActionType);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Route Ticket ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #endregion

        private void LoadData() {
            IsBusy = true;
            try {
                TicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");

                if (TicketTypeLst != null && TicketTypeLst.Count > 0) {
                    RouteTicketResultData.wTicketType = (from obj in TicketTypeLst where obj.Title == RouteTicketResultData.wTicketType select obj.Key).FirstOrDefault();
                }

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = statusList;

                LoadRouteLst();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRouteLst() {
            ObservableCollection<Option> routeList = new ObservableCollection<Option>();
            GetRouteRp _u = _repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetRoute_MasterResult result in _u.wLst)
                    routeList.Add(new Option { Title = result.wRouteFrom + " to " + result.wRouteTo, Key = result.RowID.ToString() });
            }
            RouteLst = routeList;
        }

        private void LoadRouteTicketData() {
            GetRouteTicketRp _u = _repository.GetRouteTicket(new GetRouteTicketRt { bPageSize = int.MaxValue, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });

            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                RouteTicketResultLst = _u.wLst;
            }
        }

    }

}