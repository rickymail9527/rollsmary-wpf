using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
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
    /// CRM > 基本管理 > 高爾夫球場管理
    /// </summary>
    public class GolfCourseDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GolfCourseDtlViewModel>(TypeKey);
            /**************************************************************/
        }


        #region private properties
        private IMasterRepository __repository;
        private GetGolfCourseResult _oldGetGolfCourseResult;
        #endregion private properties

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

        private GetGolfCourseResult __GolfCourseResultData;
        public GetGolfCourseResult GolfCourseResultData {
            get { return __GolfCourseResultData; }
            set {
                Set(() => GolfCourseResultData, ref __GolfCourseResultData, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }
        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private GetGolfCourseResult[] __GolfCourseResultLst;
        public GetGolfCourseResult[] GolfCourseResultDataLst {
            get { return __GolfCourseResultLst; }
            set {
                Set(() => GolfCourseResultDataLst, ref __GolfCourseResultLst, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        public GolfCourseDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.GOLFCOURSEDTL;
            ModuleTitle = "GOLFCOURSEDTL";
            TitleName = Lang.typeGolfCourseDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            GolfCourseResultData = new GetGolfCourseResult();
            _oldGetGolfCourseResult = new GetGolfCourseResult();

            GolfCourseResultData.wStatus = (char)Status.Active;
            _oldGetGolfCourseResult.wStatus = GolfCourseResultData.wStatus;
            IsActive = true;
            LoadDropDown();
            LoadGolfCourseData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetGolfCourseResult _getGolfCourseResult = ParamIn.bData as GetGolfCourseResult;
                _oldGetGolfCourseResult = (GetGolfCourseResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_getGolfCourseResult != null) {
                    if (_getGolfCourseResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    GolfCourseResultData.RowID = _getGolfCourseResult.RowID;
                    GolfCourseResultData.wCName = _getGolfCourseResult.wCName;
                    GolfCourseResultData.wEName = _getGolfCourseResult.wEName;
                    GolfCourseResultData.wCode = _getGolfCourseResult.wCode;
                    GolfCourseResultData.wRemark = _getGolfCourseResult.wRemark;
                    SequenceNo = _getGolfCourseResult.wSeqNo;
                    GolfCourseResultData.wStatus = _getGolfCourseResult.wStatus;
                    UcUpdatedbyVM.wUpdByCName = _getGolfCourseResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _getGolfCourseResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _getGolfCourseResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _getGolfCourseResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetGolfCourseResult> record = ParamIn.bData as ObservableCollection<GetGolfCourseResult>;
                if (record != null && record.Count > 0) {
                    GolfCourseResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    GolfCourseResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                _oldGetGolfCourseResult.wSeqNo = GolfCourseResultData.wSeqNo;

                UcUpdatedbyVM.IsShow = false;

            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(GolfCourseResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(GolfCourseResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            GolfCourseResultData = new GetGolfCourseResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(GolfCourseResultData.wCName) || GolfCourseResultData.wCName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wGolfCourse, " " + Lang.wCName)));
                return false;
            } else if (string.IsNullOrEmpty(GolfCourseResultData.wEName) || GolfCourseResultData.wEName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wGolfCourse, " " + Lang.wEName)));
                return false;
            } else if (string.IsNullOrEmpty(GolfCourseResultData.wCode) || GolfCourseResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wGolfCourse, " " + Lang.wCode)));
                return false;
            } else if (GolfCourseResultData.wStatus == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wGolfCourse, " " + Lang.wStatus)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wGolfCourse, " " + Lang.wSeqNo)));
                return false;
            }

            if (!BeforeSaveGolfCourseData()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        private bool BeforeSaveGolfCourseData() {

            if (GolfCourseResultDataLst != null && GolfCourseResultDataLst.Length > 0) {
                if (GolfCourseResultDataLst.Any(x => (x.wCName.ToLower() == GolfCourseResultData.wCName.ToLower()) && x.RowID != GolfCourseResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wGolfCourse, " " + Lang.wCName)));
                    return false;
                } else if (GolfCourseResultDataLst.Any(x => (x.wEName.ToLower() == GolfCourseResultData.wEName.ToLower()) && x.RowID != GolfCourseResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wGolfCourse, " " + Lang.wEName)));
                    return false;
                } else if (GolfCourseResultDataLst.Any(x => (x.wCode.ToLower() == GolfCourseResultData.wCode.ToLower()) && x.RowID != GolfCourseResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wGolfCourse, " " + Lang.wCode)));
                    return false;
                }
            }

            return true;
        }

        public override void Run_SaveCommand() {
            try {
                List<SetGolfCourseResult> list = new List<SetGolfCourseResult>();

                SetGolfCourseResult _result = new SetGolfCourseResult {
                    RowID = GolfCourseResultData.RowID,
                    wCName = GolfCourseResultData.wCName,
                    wEName = GolfCourseResultData.wEName,
                    wCode = GolfCourseResultData.wCode,
                    wRemark = string.IsNullOrEmpty(GolfCourseResultData.wRemark) ? string.Empty : GolfCourseResultData.wRemark,
                    wSeqNo = (int)SequenceNo,
                    wStatus = GolfCourseResultData.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                };


                list.Add(_result);

                SetGolfCourseRt rt = new SetGolfCourseRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetGolfCourseRp _setGolfCourseRp = __repository.SetGolfCourse(rt, ParamIn.bActionType);
                if (_setGolfCourseRp.msg == "OK") {
                    //static GolfCourseList 要重新Load 更新 GolfCourseList
                    GolfCourseList.ClearGolfCourseLst();
                    ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", "GolfCourse ", ParamIn.bActionType.ToString(), Lang.Msg_SaveSuccess));
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "GolfCourse ", ParamIn.bActionType.ToString(), _setGolfCourseRp.msg));
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "GolfCourse ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareGolfCourseDtl();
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
                GetGolfCourseResult result = _oldGetGolfCourseResult;
                List<SetGolfCourseResult> list = new List<SetGolfCourseResult>();
                list.Add(
                    new SetGolfCourseResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetGolfCourseRt rt = new SetGolfCourseRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetGolfCourse(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "GolfCourse Delete", ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion

        #endregion

        private bool CompareGolfCourseDtl() {
            if (_oldGetGolfCourseResult.wCode != GolfCourseResultData.wCode)
                return true;
            else if (_oldGetGolfCourseResult.wCName != GolfCourseResultData.wCName)
                return true;
            else if (_oldGetGolfCourseResult.wEName != GolfCourseResultData.wEName)
                return true;
            else if (_oldGetGolfCourseResult.wRemark != GolfCourseResultData.wRemark)
                return true;
            else if (_oldGetGolfCourseResult.wSeqNo != SequenceNo)
                return true;
            else if (_oldGetGolfCourseResult.wStatus != GolfCourseResultData.wStatus)
                return true;

            return false;
        }

        private void LoadDropDown() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            foreach (Option result in CRMStatusOptionLst.Options)
                statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
            StatusLst = statusList;
        }

        private async void LoadGolfCourseData() {
            IsBusy = true;

            try {
                GetGolfCourseRt _rt = new GetGolfCourseRt() {
                    pLangcd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 9999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetGolfCourseRp _u = await __repository.GetGolfCourseAsync(_rt);
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    GolfCourseResultDataLst = _u.wLst;
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }


    }
}
