using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Operate.ViewModel {
    public class OperateFollowShiftDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateFollowShiftDtlViewModel>(TypeKey);
        }

        #region private properties

        private OperateDbRepository __repository;
        #endregion private properties
        private List<GetOperateLocationMappingResult> MappingLst;
        public OperateFollowShiftDtlViewModel() {
            __repository = new OperateDbRepository();
        }

        #region getters and setters
        private ObservableCollection<Option> _FollowShiftList;
        public ObservableCollection<Option> FollowShiftList {
            get {
                if (_FollowShiftList == null) {
                    _FollowShiftList = new ObservableCollection<Option>(ShiftLst.Options_Follow);
                }
                return _FollowShiftList;
            }
            set {
                Set(() => FollowShiftList, ref _FollowShiftList, value);
            }
        }

        private ObservableCollection<Option> _LocationList;
        public ObservableCollection<Option> LocationList {
            get {
                return _LocationList;
            }
            set {
                Set(() => LocationList, ref _LocationList, value);
            }
        }

        private ObservableCollection<Option> _SiteList;
        public ObservableCollection<Option> SiteList {
            get {
                return _SiteList;
            }
            set {
                Set(() => SiteList, ref _SiteList, value);
            }
        }

        private GetOpFollowShift_ByRowIDResult _OpFollowShiftResult;
        public GetOpFollowShift_ByRowIDResult OpFollowShiftResult {
            get { return _OpFollowShiftResult; }
            set { Set(() => OpFollowShiftResult, ref _OpFollowShiftResult, value); }
        }

        private Option _CurLocation;
        public Option CurLocation {
            get { return _CurLocation; }
            set {
                Set(() => CurLocation, ref _CurLocation, value);
                LoadSiteList();
            }
        }

        #endregion

        #region public function

        private async void LoadLookup() {
            var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                pTitleField = "",
                pActiveField = 'Y',
                pTypeField = "OPERATELOCATION",
                bPageNumField = 1,
                bPageSizeField = 99999
            };
            var _rp = await __repository.OP_GetValue_GetOperateLoacationGrpLst(_rt);
            if (_rp.msg == "OK") {
                LocationList = new ObservableCollection<Option>(_rp.wLst.Select(s => new Option() { KeyID = s.rowIDField, Key = s.wCodeField, Title = s.wTitleField }).ToList());
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }
        private void LoadSiteList() {
            if (SiteList != null) {
                SiteList.Clear();
            }
            if (CurLocation != null) {
                if (MappingLst == null) {
                    var _rp = __repository.GetOperateLocationMapping(new GetOperateLocationMappingRt() { pLoacationGrpRid = null });
                    if (_rp.msg == "OK") {
                        MappingLst = _rp.wLst.ToList();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }

                if (MappingLst != null) {
                    var map = MappingLst.Where(w => w.wLocationGrpRid == CurLocation.KeyID).Select(s => s.wPlaceCode).ToList();
                    if (map.Count > 0) {
                        var siteLst = SysInfo.mLookup.Where(w => w.wType == "OPERATESITE" && map.Contains(w.wCode)).ToList();
                        var lst = siteLst.Select(s => new Option { Key = s.wCode, Title = s.wTitle }).ToList();
                        SiteList = new ObservableCollection<Option>(lst);
                    }
                }
            }
        }
        //Command Function
        public override bool Before_SaveCommand() {
            //if (CustomerResult == null) return false;

            if (OpFollowShiftResult.wDutyLocation == null || OpFollowShiftResult.wDutySiteCode == null || OpFollowShiftResult.wShift <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (OpFollowShiftResult.wStartDateTime > OpFollowShiftResult.wEndDateTime) {
                ShowMessage(DialogType.Caution, Lang.msgStartTimeLagerThanEndTime);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPERATEFOLLOWSHIFTDTL;
            ModuleTitle = Lang.typeOPERATEFOLLOWSHIFTDTL_Core;
            SetDtlTitleName(Lang.typeOPERATEFOLLOWSHIFTDTL_Core);

            base.Set_ViewModel();

        }
        public override void Preload() {
            LoadLookup();

            switch (PageActionType) {
                case ActionType.INSERT:
                    var defTime = new System.DateTime(System.DateTime.Now.Year, System.DateTime.Now.Month, System.DateTime.Now.Day);
                    OpFollowShiftResult = new GetOpFollowShift_ByRowIDResult() { RowID = -1, wDate = defTime, wStartDateTime = defTime, wEndDateTime = defTime };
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
            //測試數據
            //OpFollowShiftResult = new GetFollowShiftLstResult() { RowID = ParamIn.bRowID };

            var _rp = await __repository.GetOpFollowShift_ByRowID(new GetOpFollowShift_ByRowIDRt() { pRowID = ParamIn.bRowID });
            if (_rp.msg == "OK") {
                OpFollowShiftResult = _rp.wLst;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }

        }

        private async void SaveData() {
            OpFollowShiftResult.wUpdBy = base.UpdateUserRid ?? 0;
            OpFollowShiftResult.RecordState = OpFollowShiftResult.RowID == -1 ? 'I' : 'U';
            OpFollowShiftResult.wStatus = "A";
            List<GetOpFollowShift_ByRowIDResult> lst = new List<GetOpFollowShift_ByRowIDResult>();
            lst.Add(OpFollowShiftResult);
            SetOpFollowShiftRp _rtn = await __repository.SetOpFollowShift(new SetOpFollowShiftRt() {
                pOpFollowShiftLst = lst.ToArray(),
                pReturnResultSet = 'Y'
            });
            if (_rtn.msg == "OK") {
                OpFollowShiftResult.RowID = _rtn.RowID;
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        #endregion
    }
}
