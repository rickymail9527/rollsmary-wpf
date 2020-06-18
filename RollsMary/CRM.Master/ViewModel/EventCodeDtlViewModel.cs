using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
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
    public class EventCodeDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventCodeDtlViewModel>(TypeKey);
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

        private GetEventCodeLstResult __oldEventCodeResult = new GetEventCodeLstResult { wStatus = 'A' };
        private GetEventCodeLstResult __eventCodeResult;
        public GetEventCodeLstResult EventCodeResult {
            get { return __eventCodeResult ?? (__eventCodeResult = new GetEventCodeLstResult { wStatus = 'A', wStartDt = DateTime.Now, wEndDt = DateTime.Now }); }
            set { Set(() => EventCodeResult, ref __eventCodeResult, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                EventCodeResult.wRegion = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public EventCodeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EVENTCODEDTL;
            ModuleTitle = "EVENTCODEDTL";
            TitleName = Lang.typeEVENTCODEDTL_Core;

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

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldEventCodeResult = (GetEventCodeLstResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldEventCodeResult != null) {
                    EventCodeResult.RowID = __oldEventCodeResult.RowID;
                    EventCodeResult.wEventCode = __oldEventCodeResult.wEventCode;
                    EventCodeResult.wCName = __oldEventCodeResult.wCName;
                    EventCodeResult.wEName = __oldEventCodeResult.wEName;
                    EventCodeResult.wRegion = __oldEventCodeResult.wRegion;
                    EventCodeResult.wStartDt = __oldEventCodeResult.wStartDt;
                    EventCodeResult.wEndDt = __oldEventCodeResult.wEndDt;
                    EventCodeResult.wRemark = __oldEventCodeResult.wRemark;
                    EventCodeResult.wYear = __oldEventCodeResult.wYear;
                    EventCodeResult.wStatus = __oldEventCodeResult.wStatus;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldEventCodeResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldEventCodeResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldEventCodeResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldEventCodeResult.wUpdByCName;

                    SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == __oldEventCodeResult.wRegion);

                    this.IsActive = EventCodeResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //地區
            if (SelectedRegion == null && !string.IsNullOrWhiteSpace(RegionName)) {
                SelectedRegion = RegionLst?.FirstOrDefault(item => item.Title == RegionName);
                if (SelectedRegion == null) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wRegion));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(EventCodeResult.wEventCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEventCode));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(EventCodeResult.wStatus)) {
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

                    var _rt = new SetEventCodeRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetEventCodeResult {
                             RowID = EventCodeResult.RowID,
                             wEventCode = EventCodeResult.wEventCode,
                             wCName = EventCodeResult.wCName.IsNull(string.Empty),
                             wEName = EventCodeResult.wEName.IsNull(string.Empty),
                             wRegion = EventCodeResult.wRegion.IsNull(string.Empty),
                             wStartDt = EventCodeResult.wStartDt?.Date,
                             wEndDt = EventCodeResult.wEndDt?.Date,
                             wRemark = EventCodeResult.wRemark.IsNull(string.Empty),
                             wYear = EventCodeResult.wYear.IsNull(string.Empty),
                             wStatus = EventCodeResult.wStatus,
                             wUpdBy = pUpdBy
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetEventCode(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.EventCodeLst.Cleanup();

                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", Lang.wEventCode, Lang.Msg_SaveSuccess));

                        Run_CloseCommand();

                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wEventCode, ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wEventCode, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareEventCodeDtl();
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
            StatusLst = LookupLst.Get("COMMON_STATUS");
            RegionLst = LookupLst.Get("REGION");
        }

        private bool CompareEventCodeDtl() {
            if (EventCodeResult.wCName != __oldEventCodeResult.wCName)
                return true;
            else if (EventCodeResult.wEName != __oldEventCodeResult.wEName)
                return true;
            else if (EventCodeResult.wEndDt != __oldEventCodeResult.wEndDt)
                return true;
            else if (EventCodeResult.wEventCode != __oldEventCodeResult.wEventCode)
                return true;
            else if (EventCodeResult.wRegion != __oldEventCodeResult.wRegion)
                return true;
            else if (EventCodeResult.wRemark != __oldEventCodeResult.wRemark)
                return true;
            else if (EventCodeResult.wStartDt != __oldEventCodeResult.wStartDt)
                return true;
            else if (EventCodeResult.wStatus != __oldEventCodeResult.wStatus)
                return true;
            else if (EventCodeResult.wYear != __oldEventCodeResult.wYear)
                return true;

            return false;
        }
        #endregion
    }
}
