using CRM.Master.MasterService;
using CRM.Master.Service;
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
    public class TicketCollectionPointDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TicketCollectionPointDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetTicketCollectionPointLstResult __oldTicketCollectionPointResult = new GetTicketCollectionPointLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetTicketCollectionPointLstResult __ticketCollectionPointResult;
        public GetTicketCollectionPointLstResult TicketCollectionPointResult {
            get { return __ticketCollectionPointResult ?? (__ticketCollectionPointResult = new GetTicketCollectionPointLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => TicketCollectionPointResult, ref __ticketCollectionPointResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private bool __hasShowTic;
        public bool HasShowTic {
            get { return __hasShowTic; }
            set { Set(() => HasShowTic, ref __hasShowTic, value); }
        }

        private bool __hasVisa;
        public bool HasVisa {
            get { return __hasVisa; }
            set { Set(() => HasVisa, ref __hasVisa, value); }
        }

        private bool __hasFerryTic;
        public bool HasFerryTic {
            get { return __hasFerryTic; }
            set { Set(() => HasFerryTic, ref __hasFerryTic, value); }
        }

        private bool __hasAirTic;
        public bool HasAirTic {
            get { return __hasAirTic; }
            set { Set(() => HasAirTic, ref __hasAirTic, value); }
        }

        private bool __hasCheckInService;
        public bool HasCheckInService {
            get { return __hasCheckInService; }
            set { Set(() => HasCheckInService, ref __hasCheckInService, value); }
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
        public TicketCollectionPointDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTDTL;
            ModuleTitle = "CRMTICKETCOLLECTIONPOINTDTL";
            TitleName = Lang.typeCRMTICKETCOLLECTIONPOINTDTL_Core;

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

            if (ParamIn.bActionType == ActionType.INSERT) {
                var _lst = ParamIn.bData as ObservableCollection<GetTicketCollectionPointLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                TicketCollectionPointResult.wSeqNo = SequenceNo.Value;
                __oldTicketCollectionPointResult.wSeqNo = SequenceNo.Value;

                __oldTicketCollectionPointResult.wHasAirTic = 'N';
                __oldTicketCollectionPointResult.wHasCheckInService = 'N';
                __oldTicketCollectionPointResult.wHasFerryTic = 'N';
                __oldTicketCollectionPointResult.wHasShowTic = 'N';
                __oldTicketCollectionPointResult.wHasVisa = 'N';

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldTicketCollectionPointResult = ParamIn.bData as GetTicketCollectionPointLstResult;

                if (__oldTicketCollectionPointResult != null) {
                    TicketCollectionPointResult.RowID = __oldTicketCollectionPointResult.RowID;
                    TicketCollectionPointResult.wCode = __oldTicketCollectionPointResult.wCode;
                    TicketCollectionPointResult.wName = __oldTicketCollectionPointResult.wName;
                    TicketCollectionPointResult.wStatus = __oldTicketCollectionPointResult.wStatus;
                    TicketCollectionPointResult.wAddress = __oldTicketCollectionPointResult.wAddress;
                    TicketCollectionPointResult.wSeqNo = __oldTicketCollectionPointResult.wSeqNo;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldTicketCollectionPointResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldTicketCollectionPointResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldTicketCollectionPointResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldTicketCollectionPointResult.wUpdByCName;

                    HasFerryTic = __oldTicketCollectionPointResult.wHasFerryTic == 'Y';
                    HasAirTic = __oldTicketCollectionPointResult.wHasAirTic == 'Y';
                    HasCheckInService = __oldTicketCollectionPointResult.wHasCheckInService == 'Y';
                    HasShowTic = __oldTicketCollectionPointResult.wHasShowTic == 'Y';
                    HasVisa = __oldTicketCollectionPointResult.wHasVisa == 'Y';

                    SequenceNo = __oldTicketCollectionPointResult.wSeqNo;

                    IsActive = __oldTicketCollectionPointResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionPointResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCode));
                return false;
            } else if (string.IsNullOrWhiteSpace(TicketCollectionPointResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wName));
                return false;
            } else if (SequenceNo.GetValueOrDefault(0) == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wSeqNo));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(TicketCollectionPointResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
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

                    var _rt = new SetTicketCollectionPointRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetTicketCollectionPointResult {
                            RowID = TicketCollectionPointResult.RowID,
                            wCode = TicketCollectionPointResult.wCode,
                            wName = TicketCollectionPointResult.wName,
                            wAddress = TicketCollectionPointResult.wAddress,
                            wIsFerryTic = HasFerryTic ? 'Y' : 'N',
                            wIsAirTic = HasAirTic ? 'Y' : 'N',
                            wIsCheckInService = HasCheckInService ? 'Y' : 'N',
                            wIsShowTic = HasShowTic ? 'Y' : 'N',
                            wIsVisa = HasVisa ? 'Y' : 'N',
                            wSeqNo = SequenceNo.Value,
                            wStatus = TicketCollectionPointResult.wStatus,
                            wUpdBy = pUpdBy,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetTicketCollectionPoint(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.TicketCollectionPointLst.Cleanup();//取票地点有更新，则清空重新Load 取票地点

                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), _rp?.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTicketCollectionPoint, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketCollectionPointDtl();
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
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key }));

            StatusLst = _lst;
        }

        private bool CompareTicketCollectionPointDtl() {
            char wHasAirTic = HasAirTic ? 'Y' : 'N';
            char wHasFerryTic = HasFerryTic ? 'Y' : 'N';
            char wHasShowTic = HasShowTic ? 'Y' : 'N';
            char wHasVisa = HasVisa ? 'Y' : 'N';
            char wHasCheckInService = HasCheckInService ? 'Y' : 'N';

            if (TicketCollectionPointResult.wCode != __oldTicketCollectionPointResult.wCode)
                return true;
            if (wHasAirTic != __oldTicketCollectionPointResult.wHasAirTic)
                return true;
            if (wHasFerryTic != __oldTicketCollectionPointResult.wHasFerryTic)
                return true;
            if (wHasShowTic != __oldTicketCollectionPointResult.wHasShowTic)
                return true;
            if (wHasVisa != __oldTicketCollectionPointResult.wHasVisa)
                return true;
            if (TicketCollectionPointResult.wName != __oldTicketCollectionPointResult.wName)
                return true;
            if (SequenceNo != __oldTicketCollectionPointResult.wSeqNo)
                return true;
            if (TicketCollectionPointResult.wStatus != __oldTicketCollectionPointResult.wStatus)
                return true;
            if (wHasCheckInService != __oldTicketCollectionPointResult.wHasCheckInService)
                return true;

            return false;
        }
        #endregion
    }
}
