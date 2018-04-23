using CRM.Master.MasterService;
using CRM.Master.Service;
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
    public class DepartmentTeamDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DepartmentTeamDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
            }
        }

        private ObservableCollection<Option> _regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this._regionLst; }
            set {
                Set(() => RegionLst, ref _regionLst, value);
            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }
        private ObservableCollection<Option> _departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this._departmentLst; }
            set {
                Set(() => DepartmentLst, ref _departmentLst, value);
            }
        }

        private GetDepartmentTeamResult __DepartmentTeamResultData;
        public GetDepartmentTeamResult DepartmentTeamResultData {
            get { return __DepartmentTeamResultData; }
            set {
                Set(() => DepartmentTeamResultData, ref __DepartmentTeamResultData, value);
            }
        }

        public DepartmentTeamDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DEPARTMENTTEAMDTL;
            ModuleTitle = "DEPARTMENTTEAMDTL";
            TitleName = Lang.typeDEPARTMENTTEAMDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            DepartmentTeamResultData = new GetDepartmentTeamResult();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetDepartmentTeamResult _departmentTeamResult = ParamIn.bData as GetDepartmentTeamResult;
                DepartmentTeamResultData.RowID = _departmentTeamResult.RowID;
                DepartmentTeamResultData.wCode = _departmentTeamResult.wCode;
                DepartmentTeamResultData.wName = _departmentTeamResult.wName;
                DepartmentTeamResultData.wDepartment = _departmentTeamResult.wDepartment;
                DepartmentTeamResultData.wRegion = _departmentTeamResult.wRegion;
                DepartmentTeamResultData.wStatus = _departmentTeamResult.wStatus;
                DepartmentTeamResultData.wSeqNo = _departmentTeamResult.wSeqNo;
                SequenceNo = _departmentTeamResult.wSeqNo;
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {

                ObservableCollection<GetDepartmentTeamResult> record = ParamIn.bData as ObservableCollection<GetDepartmentTeamResult>;
                if (record != null && record.Count > 0) {
                    DepartmentTeamResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    DepartmentTeamResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
            }

            LoadData();

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            DepartmentTeamResultData = new GetDepartmentTeamResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(DepartmentTeamResultData.wCode) || DepartmentTeamResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDeptmentTeam, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(DepartmentTeamResultData.wName) || DepartmentTeamResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDeptmentTeam, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrEmpty(DepartmentTeamResultData.wDepartment) || DepartmentTeamResultData.wDepartment.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDeptmentTeam, " " + Lang.wDepartment)));
                return false;
            } else if (string.IsNullOrEmpty(DepartmentTeamResultData.wRegion) || DepartmentTeamResultData.wRegion.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDeptmentTeam, " " + Lang.wRegion)));
                return false;
            } else if (SequenceNo == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDeptmentTeam, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(DepartmentTeamResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDeptmentTeam, " " + Lang.wSeqNo)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetDepartmentTeamResult> list = new List<SetDepartmentTeamResult>();
                list.Add(
                     new SetDepartmentTeamResult {
                         RowID = DepartmentTeamResultData.RowID,
                         wCode = DepartmentTeamResultData.wCode,
                         wName = DepartmentTeamResultData.wName,
                         wDepartment = DepartmentTeamResultData.wDepartment,
                         wRegion = DepartmentTeamResultData.wRegion,
                         wSeqNo = (int)SequenceNo,
                         wStatus = DepartmentTeamResultData.wStatus,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });

                SetDepartmentTeamRt rt = new SetDepartmentTeamRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                _repository.SetDepartmentTeam(rt, ParamIn.bActionType);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Department Team", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #endregion

        #region Function
        private void LoadData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> regionList = new ObservableCollection<Option>();
                GetLookupByLangCdRp _u = _repository.GetLookupByLangCd(new GetCounterRt() { bIp = LoginInfo.wCurrentIp });

                regionList.Add(new Option { Title = string.Empty, Key = " " });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetLookupByLangCdResult result in _u.wLst.Where(x => x.wType.Equals("REGION")))
                        regionList.Add(new Option { Title = result.wCode, Key = result.wCode.ToString() });
                }
                RegionLst = regionList;

                LoadDepartmentData();

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDepartmentData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> departmentList = new ObservableCollection<Option>();
                CRM.Master.MasterService.GetDepartmentRp _u = _repository.GetDepartment();
                departmentList.Add(new Option { Title = string.Empty, Key = " " });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (CRM.Master.MasterService.GetDepartmentResult result in _u.wLst)
                        departmentList.Add(new Option { Title = result.wCName, Key = result.wCName.ToString() });
                }
                DepartmentLst = departmentList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }

}
