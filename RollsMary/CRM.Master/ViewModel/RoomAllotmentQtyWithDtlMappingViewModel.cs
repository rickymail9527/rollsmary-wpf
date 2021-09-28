using CRM.Master.MasterService;
using CRM.Master.Service;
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
    public class RoomAllotmentQtyWithDtlMappingViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQtyWithDtlMappingViewModel>(TypeKey);
            /**************************************************************/
        }

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private ObservableCollection<Option> __roomAllotNameLst;
        public ObservableCollection<Option> RoomAllotNameLst {
            get { return __roomAllotNameLst ?? (__roomAllotNameLst = new ObservableCollection<Option>()); }
            set { Set(() => RoomAllotNameLst, ref __roomAllotNameLst, value); }
        }

        private GetAllotmentHotelDtlResult __oldRoomAllotmentQtyResult = new GetAllotmentHotelDtlResult();
        private GetAllotmentHotelDtlResult __roomAllotmentQtyResult;
        public GetAllotmentHotelDtlResult RoomAllotmentQtyResult {
            get { return __roomAllotmentQtyResult ?? (__roomAllotmentQtyResult = new GetAllotmentHotelDtlResult()); }
            set { Set(() => RoomAllotmentQtyResult, ref __roomAllotmentQtyResult, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentQtyWithDtlMappingViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYWITHDTLMAPPING;
            ModuleTitle = "ROOMALLOTMENTQTYWITHDTLMAPPING";
            TitleName = Lang.typeROOMALLOTMENTQTYWITHDTLMAPPING_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetAllotmentHotelDtlResult>;
                RoomAllotmentQtyResult.wSeqNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                __oldRoomAllotmentQtyResult.wSeqNo = RoomAllotmentQtyResult.wSeqNo;
            }

            LoadRoomAllotmentNameLst();

            base.Preload();
        }

        public override void Run_ResetCommand() {
            RoomAllotmentQtyResult = new GetAllotmentHotelDtlResult();
            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            if (RoomAllotmentQtyResult.wAllotmentGroupRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantityDtl, " " + Lang.txtRoomAllotmentName)));
                IsDirty = false;
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                RoomAllotmentQtyResult.wRoomAllotmentName = RoomAllotNameLst.FirstOrDefault(item => item.Key == RoomAllotmentQtyResult.wAllotmentGroupRid.ToString()).Title;
                RoomAllotmentQtyResult.wCrtDt = DateTime.Now;
                RoomAllotmentQtyResult.wUpdBy = base.UpdateUserRid ?? 0;
                RoomAllotmentQtyResult.wCrtBy = base.UpdateUserRid ?? 0;
                ParamIn.bData = RoomAllotmentQtyResult;
                ParamOut = ParamIn;
                Run_CloseCommand(true);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "RoomAllotmentQtyWithDtlMapping", ParamIn.bActionType.ToString(), e.Message));
            } finally {
                IsBusy = false;
            }

            base.Run_SaveCommand();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRoomAllotmentQty();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        private async void LoadRoomAllotmentNameLst() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };

            var _rt = new GetRoomAllotmentRt() {
                pStatus = "A",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => __repository.GetRoomAllotment(_rt));

            var _oldLst = ParamIn.bData as ObservableCollection<GetAllotmentHotelDtlResult>;
            _lst.AddRange(_rp?.wLst?.Where(item => _oldLst == null || _oldLst.Count(x => x.wAllotmentGroupRid == item.RowID) == 0).Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            RoomAllotNameLst = _lst;
        }

        private bool CompareRoomAllotmentQty() {
            if (RoomAllotmentQtyResult.wAllotmentGroupRid != __oldRoomAllotmentQtyResult.wAllotmentGroupRid)
                return true;
            else if (RoomAllotmentQtyResult.wFriQty != __oldRoomAllotmentQtyResult.wFriQty)
                return true;
            else if (RoomAllotmentQtyResult.wMonQty != __oldRoomAllotmentQtyResult.wMonQty)
                return true;
            else if (RoomAllotmentQtyResult.wTueQty != __oldRoomAllotmentQtyResult.wTueQty)
                return true;
            else if (RoomAllotmentQtyResult.wWedQty != __oldRoomAllotmentQtyResult.wWedQty)
                return true;
            else if (RoomAllotmentQtyResult.wThuQty != __oldRoomAllotmentQtyResult.wThuQty)
                return true;
            else if (RoomAllotmentQtyResult.wSatQty != __oldRoomAllotmentQtyResult.wSatQty)
                return true;
            else if (RoomAllotmentQtyResult.wSunQty != __oldRoomAllotmentQtyResult.wSunQty)
                return true;

            return false;
        }
    }
}
