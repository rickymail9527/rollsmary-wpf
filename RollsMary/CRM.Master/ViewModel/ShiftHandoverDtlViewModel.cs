using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    class ShiftHandoverDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftHandoverDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region Constructor
        public ShiftHandoverDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            ShowResultData = new GetShiftHandoverResult();
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private bool _isVisibleCnt;
        private string __wHeaderTitle;
        private string __department;
        private string __departureName;
        private string __serviceCounterName;
        private bool _isHiddenCnt;
        private Int32? __sequenceNo;
        private bool __isSelectedItem;
        private GetShiftHandoverResult __showResultData;
        private ObservableCollection<Option> __statusLst;
        private List<Option> __shiftPeriod;
        private ObservableCollection<Option> __departmentLst;
        private ObservableCollection<Option> __serviceCounterLst;
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        private GetShiftHandoverResult _oldShiftHandoverResult;
        private bool __isFirstLoad;
        #endregion

        #region Public Properties
        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }
        public string Department {
            get {
                return __department;
            }
            set {
                Set(() => Department, ref __department, value);
                LoadShift(__department);
            }
        }
        public string DepartureName {
            get { return __departureName; }
            set {
                Set(() => DepartureName, ref __departureName, value);
            }
        }
        public string ServiceCounterName {
            get { return __serviceCounterName; }
            set {
                Set(() => ServiceCounterName, ref __serviceCounterName, value);
            }
        }
        public bool IsVisibleCnt {
            get {
                return _isVisibleCnt;
            }
            set {
                Set(() => IsVisibleCnt, ref _isVisibleCnt, value);
                this.IsHiddenCnt = !value;
            }
        }
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
                RaisePropertyChanged("SequenceNo");
            }
        }
        public bool IsHiddenCnt {
            get {
                return _isHiddenCnt;
            }
            set {
                Set(() => IsHiddenCnt, ref _isHiddenCnt, value);
            }

        }
        public bool IsSelectedItem {
            get {
                return __isSelectedItem;
            }
            set {
                Set(() => IsSelectedItem, ref __isSelectedItem, value);
            }
        }
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        public ObservableCollection<Option> ServiceCounterLst {
            get { return this.__serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
                RaisePropertyChanged("ServiceCounterLst");
            }
        }
        public GetShiftHandoverResult ShowResultData {
            get { return __showResultData; }
            set {
                if (__showResultData != null)
                    __showResultData.PropertyChanged -= ShowResultData_PropertyChanged;

                if (value != null) {
                    value.PropertyChanged -= ShowResultData_PropertyChanged;
                    value.PropertyChanged += ShowResultData_PropertyChanged;
                }

                Set(() => ShowResultData, ref __showResultData, value);
                RaisePropertyChanged("ShowResultData");
            }
        }

        private void ShowResultData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wShiftDt":
                    if ((ShowResultData.wShiftDt == DateTime.MinValue ? default(DateTime?) : ShowResultData.wShiftDt) == null)
                        ShowResultData.wShiftDt = DateTime.Today;
                    break;

                default:
                    break;
            }
        }

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }
        public List<Option> ShiftPeriod {
            get { return this.__shiftPeriod; }
            set {
                Set(() => ShiftPeriod, ref __shiftPeriod, value);
                RaisePropertyChanged("CategoryLst");
            }
        }
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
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
        private Option __selectedDeparture;
        public Option SelectedDeparture {
            get { return this.__selectedDeparture; }
            set {
                Set(() => SelectedDeparture, ref __selectedDeparture, value);
                Department = (value?.Key).IsNull(string.Empty);
            }
        }
        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get { return this.__selectedServiceCounter; }
            set {
                Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value);
                if (ShowResultData != null) {
                    ShowResultData.wCounterRid = (value?.Key).TryParse<long>();
                }
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTHANDOVERDTL;
            ModuleTitle = "SHIFTHANDOVERDTL";
            TitleName = Lang.typeSHIFTHANDOVERLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            _oldShiftHandoverResult = new GetShiftHandoverResult();
            LoadDropDownData();
            ShowResultData.wShiftDt = DateTime.Now.Date;
            ShowResultData.wStatus = (char)Status.Active;
            IsActive = true;
            _oldShiftHandoverResult.wShiftDt = ShowResultData.wShiftDt;
            _oldShiftHandoverResult.wStatus = ShowResultData.wStatus;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __isFirstLoad = true;
                ShowResultData = new GetShiftHandoverResult();
                GetShiftHandoverResult _shiftHandoverResult = ParamIn.bData as GetShiftHandoverResult;
                _oldShiftHandoverResult = (GetShiftHandoverResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_shiftHandoverResult != null) {
                    if (_shiftHandoverResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    ShowResultData.RowID = _shiftHandoverResult.RowID;
                    ShowResultData.wShiftDt = _shiftHandoverResult.wShiftDt;
                    ShowResultData.wDepartment = _shiftHandoverResult.wDepartment;
                    Department = _shiftHandoverResult.wDepartment;
                    SelectedDeparture = DepartmentLst?.FirstOrDefault(item => item.Key == Department);
                    ShowResultData.wShiftRid = _shiftHandoverResult.wShiftRid;
                    ShowResultData.wCounterRid = _shiftHandoverResult.wCounterRid;
                    ShowResultData.wStatus = _shiftHandoverResult.wStatus;
                    SequenceNo = _shiftHandoverResult.wSeqNo;
                    ShowResultData.wSeqNo = _shiftHandoverResult.wSeqNo;
                    ShowResultData.wRemark = _shiftHandoverResult.wRemark;
                    UcUpdatedbyVM.wUpdByCName = _shiftHandoverResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _shiftHandoverResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _shiftHandoverResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _shiftHandoverResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ShowResultData.wStatus = (char)Status.Active;
                ShowResultData.wDepartment = LoginInfo.wDept;
                Department = LoginInfo.wDept;
                ObservableCollection<GetShiftHandoverResult> record = ParamIn.bData as ObservableCollection<GetShiftHandoverResult>;
                if (record != null && record.Count > 0) {
                    ShowResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    ShowResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;

                SelectedDeparture = DepartmentLst?.FirstOrDefault(item => item.Key == Department);
            }

            SelectedServiceCounter = ServiceCounterLst?.FirstOrDefault(item => item.Key == ShowResultData.wCounterRid.ToString());

            __isFirstLoad = false;
            base.Preload();
        }

        #endregion

        #region Private Function
        private void LoadDropDownData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);

            ObservableCollection<Option> ServiceCounterList = new ObservableCollection<Option>();
            ServiceCounterList.Add(new Option { Title = string.Empty, Key = " " });
            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel item in SysInfo.mServiceCounter) {
                    ServiceCounterList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
            }
            ServiceCounterLst = ServiceCounterList;
        }
        private void LoadShift(string Dept) {
            List<Option> ShiftList = new List<Option>();
            GetShiftPeriodByDepartmentRp _u = __repository.GetShiftPeriodByDepartment(new GetShiftPeriodByDepartmentRt { pwDepartment = Dept, bIp = LoginInfo.wCurrentIp });
            ShiftList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                if (__isFirstLoad) {
                    foreach (GetShiftPeriodByDepartmentResult result in _u.wLst)
                        ShiftList.Add(new Option { Title = result.wName, Key = result.RowID.ToString() });
                } else {
                    foreach (GetShiftPeriodByDepartmentResult result in _u.wLst.Where(obj => obj.wStatus == 'A'))
                        ShiftList.Add(new Option { Title = result.wName, Key = result.RowID.ToString() });
                }
            }
            ShiftPeriod = ShiftList;

            if (ShiftPeriod.Count(item => item.Key == ShowResultData.wShiftRid.ToString()) == 0)
                ShowResultData.wShiftRid = 0;
        }

        private bool CompareShiftHandoverDtl() {
            if (ShowResultData.wCounterRid != _oldShiftHandoverResult.wCounterRid)
                return true;
            else if (Department != _oldShiftHandoverResult.wDepartment)
                return true;
            else if (ShowResultData.wRemark != _oldShiftHandoverResult.wRemark)
                return true;
            else if (ShowResultData.wCounterRid != _oldShiftHandoverResult.wCounterRid)
                return true;
            else if (ShowResultData.wShiftDt != _oldShiftHandoverResult.wShiftDt)
                return true;
            else if (ShowResultData.wShiftRid != _oldShiftHandoverResult.wShiftRid)
                return true;
            else if (ShowResultData.wStatus != _oldShiftHandoverResult.wStatus)
                return true;

            return false;
        }
        #endregion

        #region Command

        #region Save command
        public override bool Before_SaveCommand() {
            //部門
            if (SelectedDeparture == null) {
                if (!string.IsNullOrWhiteSpace(DepartureName) && DepartmentLst != null && DepartmentLst.Count > 0) {
                    if (DepartmentLst.Where(obj => obj.Title == DepartureName).ToList().Count == 0) {
                        DepartureName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                        return false;
                    } else {
                        SelectedDeparture = DepartmentLst.Where(dl => dl.Title == DepartureName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartureName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DepartureName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }
            //場館
            if (SelectedServiceCounter == null) {
                if (!string.IsNullOrWhiteSpace(ServiceCounterName) && ServiceCounterLst != null && ServiceCounterLst.Count > 0) {
                    if (ServiceCounterLst.Where(obj => obj.Title == ServiceCounterName).ToList().Count == 0) {
                        ServiceCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceCounter = ServiceCounterLst.Where(dl => dl.Title == ServiceCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceCounterName) && (ServiceCounterLst == null || ServiceCounterLst.Count == 0)) {
                    ServiceCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wServiceCounter)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(Department) || Department.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wShiftHandover, " " + Lang.msgDepartmentError)));
                return false;
            } else if (ShowResultData.wShiftRid.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShiftHandover, " " + Lang.wShift)));
                return false;
            } else if (ShowResultData.wCounterRid.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wShiftHandover, " " + Lang.msgServiceCounterError)));
                return false;
            } else if (ShowResultData.wStatus.Equals('\0')) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShiftHandover, " " + Lang.wStatus)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetShiftHandoverDetailsResult> list = new List<SetShiftHandoverDetailsResult>();
                list.Add(
                     new SetShiftHandoverDetailsResult {
                         RowID = ShowResultData.RowID,
                         wDepartment = Department,
                         wShiftDt = ShowResultData.wShiftDt,
                         wCounterRid = ShowResultData.wCounterRid,
                         wShiftRid = ShowResultData.wShiftRid,
                         wRemark = String.IsNullOrEmpty(ShowResultData.wRemark) ? " " : ShowResultData.wRemark,
                         wSeqNo = (int)SequenceNo,
                         wStatus = ShowResultData.wStatus,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         wCrtDt = DateTime.Now,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetShiftHandoverDetailsRt rt = new SetShiftHandoverDetailsRt();
                SetShiftHandoverDetailsRp rp = new SetShiftHandoverDetailsRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = __repository.SetShiftHandoverDetails(rt, ParamIn.bActionType);

                if (!rp.msg.Equals("OK") && rp.msg.Contains("50001")) {
                    string _msg = rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShiftHandover, ParamIn.bActionType.ToString(), _msg));
                } else {
                    Run_CloseCommand();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShiftHandover, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion
        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ShowResultData = new GetShiftHandoverResult();
                LoadDropDownData();
                ShiftPeriod = new List<Option>();
                ShowResultData.wShiftDt = DateTime.Now.Date;
            }
            base.Run_ResetCommand();
        }
        #endregion
        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareShiftHandoverDtl();
            }
            return base.Before_CloseCommand();
        }
        #endregion
        #endregion
    }
}
