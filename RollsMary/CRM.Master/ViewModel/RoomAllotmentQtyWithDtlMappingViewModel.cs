using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RoomAllotmentQtyWithDtlMappingViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQtyWithDtlMappingViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private GetAllotmentHotelDtlResult _oldRoomAllotmentQtyWithDtlMappingData;
        #endregion private properties

        private ObservableCollection<Option> __roomAllotNameList;
        public ObservableCollection<Option> RoomAllotNameList {
            get { return this.__roomAllotNameList; }
            set {
                Set(() => RoomAllotNameList, ref __roomAllotNameList, value);
                RaisePropertyChanged("RoomAllotNameList");
            }
        }

        private GetAllotmentHotelDtlResult __RoomAllotmentQtyWithDtlMappingData;
        public GetAllotmentHotelDtlResult RoomAllotmentQtyWithDtlMappingData {
            get { return __RoomAllotmentQtyWithDtlMappingData; }
            set {
                Set(() => RoomAllotmentQtyWithDtlMappingData, ref __RoomAllotmentQtyWithDtlMappingData, value);
                RaisePropertyChanged("RoomAllotmentQtyWithDtlMappingData");
            }
        }

        public RoomAllotmentQtyWithDtlMappingViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYWITHDTLMAPPING;
            ModuleTitle = "ROOMALLOTMENTQTYWITHDTLMAPPING";
            TitleName = Lang.typeROOMALLOTMENTQTYWITHDTLMAPPING_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            _oldRoomAllotmentQtyWithDtlMappingData = new GetAllotmentHotelDtlResult();
            RoomAllotmentQtyWithDtlMappingData = new GetAllotmentHotelDtlResult();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetAllotmentHotelDtlResult> record = ParamIn.bData as ObservableCollection<GetAllotmentHotelDtlResult>;
                if (record != null && record.Count > 0)
                    RoomAllotmentQtyWithDtlMappingData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                else {
                    RoomAllotmentQtyWithDtlMappingData.wSeqNo = 1;
                }
                _oldRoomAllotmentQtyWithDtlMappingData.wSeqNo = RoomAllotmentQtyWithDtlMappingData.wSeqNo;
            }

            LoadRoomAllotmentNameList();

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            RoomAllotmentQtyWithDtlMappingData = new GetAllotmentHotelDtlResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (RoomAllotmentQtyWithDtlMappingData.wAllotmentGroupRid.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantityDtl, " " + Lang.txtRoomAllotmentName)));
                IsDirty = false;
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                RoomAllotmentQtyWithDtlMappingData.wRoomAllotmentName = (from roomAltName in RoomAllotNameList where roomAltName.Key == RoomAllotmentQtyWithDtlMappingData.wAllotmentGroupRid.ToString() select roomAltName.Title).FirstOrDefault();
                RoomAllotmentQtyWithDtlMappingData.wCrtDt = DateTime.Now;
                RoomAllotmentQtyWithDtlMappingData.wUpdBy = base.UpdateUserRid ?? 0;
                RoomAllotmentQtyWithDtlMappingData.wCrtBy = base.UpdateUserRid ?? 0;
                ParamIn.bData = RoomAllotmentQtyWithDtlMappingData;
                ParamOut = ParamIn;
                Run_CloseCommand(true);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "RoomAllotmentQtyWithDtlMapping", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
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
        #endregion

        private bool CompareRoomAllotmentQty() {
            if (RoomAllotmentQtyWithDtlMappingData.wAllotmentGroupRid != _oldRoomAllotmentQtyWithDtlMappingData.wAllotmentGroupRid)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wFriQty != _oldRoomAllotmentQtyWithDtlMappingData.wFriQty)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wMonQty != _oldRoomAllotmentQtyWithDtlMappingData.wMonQty)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wTueQty != _oldRoomAllotmentQtyWithDtlMappingData.wTueQty)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wWedQty != _oldRoomAllotmentQtyWithDtlMappingData.wWedQty)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wThuQty != _oldRoomAllotmentQtyWithDtlMappingData.wThuQty)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wSatQty != _oldRoomAllotmentQtyWithDtlMappingData.wSatQty)
                return true;
            else if (RoomAllotmentQtyWithDtlMappingData.wSunQty != _oldRoomAllotmentQtyWithDtlMappingData.wSunQty)
                return true;


            return false;
        }
        private async void LoadRoomAllotmentNameList() {

            ObservableCollection<Option> _RoomAllotNameList = new ObservableCollection<Option>();
            GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetRoomAllotmentRp _rp = await __repository.GetRoomAllotmentAsync(_rt);

            _RoomAllotNameList.Add(new Option { Title = string.Empty, Key = " " });

            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {

                ObservableCollection<GetAllotmentHotelDtlResult> temp = ParamIn.bData as ObservableCollection<GetAllotmentHotelDtlResult>;
                foreach (GetRoomAllotment_MasterResult result in _rp.wLst) {
                    if ((temp == null) || ((temp != null) && (!(temp.Any(t => t.wAllotmentGroupRid == result.RowID)))))
                        _RoomAllotNameList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });

                }
            }

            RoomAllotNameList = _RoomAllotNameList;
        }
    }
}
