using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using CRM.Share.View;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Data;
using System.Windows.Input;

namespace CRM.Share.ViewModel {

    /// <summary>
    /// CRM > 其他 > 工作日誌管理
    /// </summary>
    public class TaskSheetDtlViewModel : ViewModelBase, INotifyPropertyChanged {

        //Cleanup Action
        public override void Cleanup() {
            this.PropertyChanged -= _TaskTypeList_PropertyChanged;

            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= __ucUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
                __ucUserVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties

        private IShareRepository __repository;

        #endregion private properties

        #region Constructor

        public TaskSheetDtlViewModel(IShareRepository pRepository) {
            __repository = pRepository;
        }

        #endregion Constructor

        #region View Loaded
        public void TaskSheetView_Loaded(object sender, RoutedEventArgs e) {
            var view = sender as DependencyObject;
            if (view != null)
                Window.GetWindow(view)?.SetBinding(Window.TitleProperty, new Binding { Path = new PropertyPath("TitleName"), Source = this });
        }
        #endregion

        #region Option List

        public ObservableCollection<Option> DepartmentLst {
            get {
                return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            }
        }

        private ObservableCollection<Option> __CompanyLst;

        public ObservableCollection<Option> CompanyLst {
            get { return this.__CompanyLst; }
            set {
                Set(() => CompanyLst, ref __CompanyLst, value);
            }
        }
        private Provider.TypeChangeSuggestionProvider __typeProvide;
        public Provider.TypeChangeSuggestionProvider TypeProvide {
            get { return this.__typeProvide; }
            set {
                Set(() => TypeProvide, ref __typeProvide, value);
            }
        }
        private Provider.TypeChangeSuggestionProvider __subTypeProvide;
        public Provider.TypeChangeSuggestionProvider SubTypeProvide {
            get { return this.__subTypeProvide; }
            set {
                Set(() => SubTypeProvide, ref __subTypeProvide, value);
            }
        }

        private ObservableCollection<Option> __TaskTypeLst;

        public ObservableCollection<Option> TaskTypeLst {
            get { return this.__TaskTypeLst; }
            set {
                Set(() => TaskTypeLst, ref __TaskTypeLst, value);
                this.TypeProvide = new Provider.TypeChangeSuggestionProvider(value?.Select(typelst => new Option { Key = typelst.Key, Title = typelst.Title }).ToList());
            }
        }

        private ObservableCollection<Option> __SubTaskTypeLst;

        public ObservableCollection<Option> SubTaskTypeLst {
            get { return this.__SubTaskTypeLst; }
            set {
                Set(() => SubTaskTypeLst, ref __SubTaskTypeLst, value);
                this.SubTypeProvide = new Provider.TypeChangeSuggestionProvider(value?.Select(subtypelst => new Option { Key = subtypelst.Key, Title = subtypelst.Title }).ToList());
            }
        }

        private ObservableCollection<Option> __statusLst;

        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<Option> __tasksheetstatusLst;

        public ObservableCollection<Option> TaskSheetStatusLst {
            get { return this.__tasksheetstatusLst; }
            set {
                Set(() => TaskSheetStatusLst, ref __tasksheetstatusLst, value);
            }
        }

        private ObservableCollection<Option> __serviceCountLst;

        public ObservableCollection<Option> ServiceCountLst {
            get { return this.__serviceCountLst; }
            set {
                Set(() => ServiceCountLst, ref __serviceCountLst, value);
            }
        }

        private string __selectedServiceCounter;

        public string selectedServiceCounter {
            get { return this.__selectedServiceCounter; }
            set {
                Set(() => selectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }

        private Option __selectedServiceStrCounter;

        public Option SelectedServiceStrCounter {
            get {
                return __selectedServiceStrCounter;
            }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                selectedServiceCounter = value != null ? value.Key : string.Empty;
            }
        }

        private bool __isServiceCounterEnable = true;

        public bool IsServiceCounterEnable {
            get { return this.__isServiceCounterEnable; }
            set {
                Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value);
            }
        }
        private Option __selectedType;
        public Option SelectedType {
            get { return this.__selectedType; }
            set {
                Set(() => SelectedType, ref __selectedType, value);
                if (TaskSheetResultData != null)
                    TaskSheetResultData.wTaskType = value != null ? value.Key : string.Empty;
            }
        }
        private Option __selectedSubType;
        public Option SelectedSubType {
            get { return this.__selectedSubType; }
            set {
                Set(() => SelectedSubType, ref __selectedSubType, value);
                if (TaskSheetResultData != null)
                    TaskSheetResultData.wSubTaskType = value != null ? value.Key : string.Empty;
            }
        }
        #endregion Option List

        #region AutoComplete TextBing
        private string __serviceStrCounterName;
        public string ServiceStrCounterName {
            get { return this.__serviceStrCounterName; }
            set {
                Set(() => ServiceStrCounterName, ref __serviceStrCounterName, value);
            }
        }

        private string __typeName;
        public string TypeName {
            get { return this.__typeName; }
            set {
                Set(() => TypeName, ref __typeName, value);
            }
        }

        private string __subTypeName;
        public string SubTypeName {
            get { return this.__subTypeName; }
            set {
                Set(() => SubTypeName, ref __subTypeName, value);
            }
        }
        #endregion

        #region Related Booking

        private string __bookingRefNo;

        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { this.Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        public void ShowRelatedBooking() {
            Messenger.Default.Send(this.ParamIn, ViewModelCode.WORK_LOGBOOK);
        }
        #endregion Related Booking

        #region UC

        private UcUserViewModel __ucUserVM;

        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
                }
                return __ucUserVM;
            }
        }

        private UcAgentViewModel _UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                }
                return _UcAgentVM;
            }
        }

        #endregion UC

        #region Data

        private GetTaskSheetResult __TaskSheetResultData = new GetTaskSheetResult();

        public GetTaskSheetResult TaskSheetResultData {
            get { return __TaskSheetResultData; }
            set {
                Set(() => TaskSheetResultData, ref __TaskSheetResultData, value);
                TaskSheetResultData.PropertyChanged += _TaskTypeList_PropertyChanged;
            }
        }

        private GetTaskSheetResult __oldTaskSheetResultData;
        #endregion Data

        #region override functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_TASKSHEETDTL;
            ModuleTitle = "CRM_TASKSHEETDTL";
            TitleName = Lang.typeCRM_TASKSHEETDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.txtRequestAccount;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            TitleName = Lang.typeCRM_TASKSHEETDTL_Core;
            //Load data
            LoadCompany();
            LoadStatus();
            LoadTaskSheetStatus();

            this.BookingRefNo = null;
            if (ParamIn.bActionType == ActionType.UPDATE) {
                IsServiceCounterEnable = false;
                LoadTaskSheet(ParamIn.bRowID);
                LoadFollowStaff(ParamIn.bRowID);
                //show the related booking information
                if (ParamIn.bFunctionCd == ViewModelCode.WORK_LOGBOOK && ParamIn.bData != null) {
                    var refBooking = ParamIn.bData as TaskSheetRelatedModel;
                    if (refBooking != null) {
                        if (refBooking.RefRowId > 0 && !string.IsNullOrWhiteSpace(refBooking.RefNo))
                            this.BookingRefNo = refBooking.RefNo;

                        if (refBooking.RefType == "eHotelRequestDtl")
                            TitleName = Lang.wAssignRemark;
                    }
                } else {
                    if (ParamIn.bPageActionType?.ToString() == "eHotelRequestDtl") {
                        TitleName = Lang.wAssignRemark;
                    }
                }
            } else {
                if (ParamIn.bPageActionType?.ToString() == "eHotelRequestDtl") {
                    //从查询列表进入
                    if (ParamIn.bType?.ToString() == "Lst") {
                        IsShow = "Collapsed";
                    }
                    if (ParamIn.bType?.ToString() == "Edit") {
                        UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    }

                    TitleName = Lang.wAssignRemark;
                    //从酒店查询-- 拒绝派房 进入
                    IsServiceCounterEnable = false;
                    TaskSheetResultData = new GetTaskSheetResult();
                    TaskSheetResultData.wCompNo = LoginInfo.wCompNo;
                    TaskSheetResultData.wDeptCd = LoginInfo.wDept;
                    UcUserVM.SetUsrData((long)LoginInfo.wUserRid);
                    TaskSheetResultData.wUsrRid = (long)LoginInfo.wUserRid;
                    TaskSheetResultData.wDate = DateTime.Now.Date;
                    TaskSheetResultData.wStatus = 'A';
                    TaskSheetResultData.wTaskSheetStatus = "C";
                    TaskSheetResultData.wRelatedType = "eHotelRequestDtl";
                    TaskSheetResultData.wTaskType = "030";
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                        if (LoginInfo.wServiceCounterRid > 0) {
                            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                            mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == LoginInfo.wServiceCounterRid).FirstOrDefault();
                            _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                            SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                        }
                    }
                } else {
                    //LoadTaskType();
                    //Default value
                    IsServiceCounterEnable = true;
                    TaskSheetResultData = new GetTaskSheetResult();
                    TaskSheetResultData.wCompNo = LoginInfo.wCompNo;
                    //UcUserVM.wUsrRid = (long)LoginInfo.wUserRid;
                    TaskSheetResultData.wDeptCd = LoginInfo.wDept;
                    UcUserVM.SetUsrData((long)LoginInfo.wUserRid);
                    TaskSheetResultData.wUsrRid = (long)LoginInfo.wUserRid;
                    TaskSheetResultData.wDate = DateTime.Now.Date;
                    TaskSheetResultData.wStatus = 'A';
                    TaskSheetResultData.wTaskSheetStatus = "P";
                    TaskSheetResultData.wRelatedRid = ParamIn.bRowID;
                    TaskSheetResultData.wRelatedType = ((TaskSheetModel)ParamIn).pRelatedType;
                    if (TaskSheetResultData.wRelatedType == "eBooking") {
                        UcAgentVM.wAgentCodeIn = ((TaskSheetModel)ParamIn).pRelateAgentCodeIn;
                    } else {
                        UcAgentVM.wAgentCodeIn = "";
                    }

                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                        if (LoginInfo.wServiceCounterRid > 0) {
                            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                            mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == LoginInfo.wServiceCounterRid).FirstOrDefault();
                            _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                            SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                        }
                    }
                }
            }
            TaskSheetResultData.PropertyChanged += _TaskTypeList_PropertyChanged;
            base.Preload();
        }

        private void _TaskTypeList_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wTaskType":
                    LoadSubTaskType(TaskSheetResultData.wTaskType);
                    break;

                case "wDeptCd":
                    LoadTaskType();
                    break;
            }
        }

        private void __ucUserVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDeptCd") {
                if (DepartmentLst != null) {
                    var _q = DepartmentLst.Where(q => q.Key == __ucUserVM.wDeptCd);
                    if (_q.Any()) {
                        TaskSheetResultData.wDeptCd = __ucUserVM.wDeptCd;
                    } else {
                        TaskSheetResultData.wDeptCd = LoginInfo.wDept;
                    }
                }
            }
        }

        public override bool Before_SaveCommand() {
            SetTaskSheet();
            if (!ValidateAutoComplete()) return false;
            if (string.IsNullOrEmpty(selectedServiceCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            } else if (TaskSheetResultData.wCompNo <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCRMPlace)));
                return false;
            } else if (string.IsNullOrWhiteSpace(TaskSheetResultData.wDeptCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDept)));
                return false;
            } else if (TaskSheetResultData.wDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDateOption)));
                return false;
            } else if (TaskSheetResultData.wStatus == default(char) || TaskSheetResultData.wStatus == ' ') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStatus)));
                return false;
            } else if (UcUserVM.UsrData == null || UcUserVM.UsrData.RowID == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStaff)));
                return false;
            }
            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //服務櫃檯
            if (SelectedServiceStrCounter == null) {
                Provider.ServiceCounterSuggestionProvider _serviceCounterLst = new Provider.ServiceCounterSuggestionProvider();
                if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && _serviceCounterLst.ServiceCounterList != null) {
                    if (_serviceCounterLst.ServiceCounterList.Where(obj => obj.Title == ServiceStrCounterName).ToList().Count == 0) {
                        ServiceStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceStrCounter = _serviceCounterLst.ServiceCounterList.Where(dl => dl.Title == ServiceStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && (_serviceCounterLst.ServiceCounterList == null)) {
                    ServiceStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                    return false;
                }
            }
            //類別
            if (SelectedType == null) {
                if (!string.IsNullOrWhiteSpace(TypeName) && TaskTypeLst != null && TaskTypeLst.Count > 0) {
                    if (TaskTypeLst.Where(obj => obj.Title == TypeName).ToList().Count == 0) {
                        TypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtType)));
                        return false;
                    } else {
                        SelectedType = TaskTypeLst.Where(dl => dl.Title == TypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TypeName) && (TaskTypeLst == null || TaskTypeLst.Count == 0)) {
                    TypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtType)));
                    return false;
                }
            }
            //副類別
            if (SelectedSubType == null) {
                if (!string.IsNullOrWhiteSpace(SubTypeName) && SubTaskTypeLst != null && SubTaskTypeLst.Count > 0) {
                    if (SubTaskTypeLst.Where(obj => obj.Title == SubTypeName).ToList().Count == 0) {
                        SubTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtSubType)));
                        return false;
                    } else {
                        SelectedSubType = SubTaskTypeLst.Where(dl => dl.Title == SubTypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SubTypeName) && (SubTaskTypeLst == null || SubTaskTypeLst.Count == 0)) {
                    SubTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtSubType)));
                    return false;
                }
            }
            return true;
        }
        private void SetTaskSheet() {
            if (!string.IsNullOrEmpty(selectedServiceCounter)) {
                TaskSheetResultData.wCounterRid = Convert.ToInt64(selectedServiceCounter);
                TaskSheetResultData.wCompNo = SysInfo.mServiceCounter.Where(x => x.RowID == TaskSheetResultData.wCounterRid).FirstOrDefault().wRollexCompNo;
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRelateAgentCodeIn)) {
                TaskSheetResultData.wRelateAgentCodeIn = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRelatedType)) {
                TaskSheetResultData.wRelatedType = "";
            }
            if (TaskSheetResultData.wRelatedRid == null) {
                TaskSheetResultData.wRelatedRid = 0;
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wTaskType)) {
                TaskSheetResultData.wTaskType = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wSubTaskType)) {
                TaskSheetResultData.wSubTaskType = "";
            }
            if (TaskSheetResultData.wIsInhouse == default(char)) {
                TaskSheetResultData.wIsInhouse = 'N';
            }
            if (TaskSheetResultData.wHasDoc == default(char)) {
                TaskSheetResultData.wHasDoc = 'N';
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wContent)) {
                TaskSheetResultData.wContent = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRemark)) {
                TaskSheetResultData.wRemark = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRelateAgentCodeIn)) {
                TaskSheetResultData.wRelateAgentCodeIn = "";
            }
        }

        public override void Run_SaveCommand() {
            try {
                SaveResults();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion override functions

        #region load data

        private void LoadCompany() {
            ObservableCollection<Option> strList = new ObservableCollection<Option>();
            strList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                    if (result.wCageCodeIn != null) {
                        if (LoginInfo.wUsrSysLang.ToLower().Equals("en-gb")) {
                            strList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            strList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                    }
            }
            CompanyLst = strList;
        }

        private async void LoadTaskType() {
            await Task.Delay(1);
            IsBusy = true;
            string DepartmentCode;
            try {
                if (__TaskSheetResultData != null) {
                    if (__TaskSheetResultData.wDeptCd != null) {
                        DepartmentCode = __TaskSheetResultData.wDeptCd;
                    } else { DepartmentCode = LoginInfo.wDept; }
                } else { DepartmentCode = LoginInfo.wDept; }

                ObservableCollection<Option> _taskSheetTypeLst = new ObservableCollection<Option>();
                GetTaskSheetTypeLst_ShareRt _rt = new GetTaskSheetTypeLst_ShareRt() {
                    pDepartmentCode = DepartmentCode,
                    pParentCode = "",
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetTaskSheetTypeLst_ShareRp _u = __repository.GetTaskSheetTypeLst(_rt);
                ObservableCollection<Option> _taskTypeList = new ObservableCollection<Option>();
                _taskTypeList.Add(new Option { Title = string.Empty, Key = "" });
                if (_u != null && _u.wRecordCount > 0) {
                    foreach (GetTaskSheetTypeLst_ShareResult result in _u.wLst)
                        _taskTypeList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                }
                TaskTypeLst = _taskTypeList;
                if (TaskSheetResultData != null && !string.IsNullOrEmpty(TaskSheetResultData.wTaskType) && TaskTypeLst != null && TaskTypeLst.Count > 0)
                    SelectedType = TaskTypeLst.Where(obj => obj.Key == TaskSheetResultData.wTaskType).FirstOrDefault();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadSubTaskType(string parentCode) {
            await Task.Delay(1);

            if (string.IsNullOrWhiteSpace(parentCode))
                SubTaskTypeLst = new ObservableCollection<Option>();
            else {
                IsBusy = true;
                string DepartmentCode;
                try {
                    if (__TaskSheetResultData != null) {
                        if (__TaskSheetResultData.wDeptCd != null) {
                            DepartmentCode = __TaskSheetResultData.wDeptCd;
                        } else { DepartmentCode = LoginInfo.wDept; }
                    } else { DepartmentCode = LoginInfo.wDept; }

                    ObservableCollection<Option> _taskSheetTypeLst = new ObservableCollection<Option>();
                    GetTaskSheetTypeLst_ShareRt _rt = new GetTaskSheetTypeLst_ShareRt() {
                        pDepartmentCode = DepartmentCode,
                        pParentCode = parentCode,
                        pStatus = 'A',
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetTaskSheetTypeLst_ShareRp _u = __repository.GetTaskSheetTypeLst(_rt);
                    ObservableCollection<Option> _taskTypeList = new ObservableCollection<Option>();
                    _taskTypeList.Add(new Option { Title = string.Empty, Key = "" });
                    if (_u != null && _u.wRecordCount > 0) {
                        foreach (GetTaskSheetTypeLst_ShareResult result in _u.wLst)
                            _taskTypeList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                    }
                    SubTaskTypeLst = _taskTypeList;
                    if (SubTaskTypeLst != null && SubTaskTypeLst.Count > 0 && TaskSheetResultData != null && !string.IsNullOrEmpty(TaskSheetResultData.wSubTaskType))
                        SelectedSubType = SubTaskTypeLst.Where(obj => obj.Key == TaskSheetResultData.wSubTaskType).FirstOrDefault();
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _statusList = new ObservableCollection<Option>();
                _statusList.Add(new Option { Title = string.Empty, Key = " " });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        _statusList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                }
                StatusLst = _statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTaskSheetStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _tasksheetStatusList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "TASKSHEET_STATUS").ToList())
                        _tasksheetStatusList.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
                TaskSheetStatusLst = _tasksheetStatusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadTaskSheet(long pRowID) {
            try {
                GetTaskSheet_ShareRt request = new GetTaskSheet_ShareRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetTaskSheet_ShareRp response = await __repository.GetTaskSheetAsync(request);
                if (response.msg == "OK") {
                    if (response.wLst != null) {
                        TaskSheetResultData = response.wLst;
                        GetTaskSheetResult temp = new GetTaskSheetResult();
                        RollsMary.Share.Utils.CopyClassProperties(TaskSheetResultData, ref temp);
                        __oldTaskSheetResultData = temp;
                        UcUserVM.SetUsrData(__TaskSheetResultData.wUsrRid);
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = TaskSheetResultData.wRelateAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        if (!string.IsNullOrEmpty(TaskSheetResultData.wCounterRid.ToString())) {
                            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                                ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                                if (SysInfo.mServiceCounter.Where(s => s.RowID == TaskSheetResultData.wCounterRid).Any() && TaskSheetResultData.wCounterRid > 0) {
                                    mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == TaskSheetResultData.wCounterRid).FirstOrDefault();
                                    _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                                    SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                                }
                            }
                        }
                        if (TaskSheetResultData != null && TaskSheetResultData.wStatus == 'T') {
                            IsActive = false;
                        }
                        LoadTaskType();
                        LoadSubTaskType(TaskSheetResultData.wTaskType);
                    } else {
                        if (TaskSheetResultData != null)
                            TaskSheetResultData = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        #endregion load data

        #region Private functions

        private bool SaveResults() {
            try {
                if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType != null && ParamIn.bPageActionType.ToString() == "eHotelRequestDtl") {
                    TaskSheetResultData.wUpdBy = base.UpdateUserRid ?? 0;
                    TaskSheetResultData.wUpdDt = RollsMary.Share.Utils.Now;

                    if (ParamIn.bActionType == ActionType.INSERT) {
                        TaskSheetResultData.wCrtBy = base.UpdateUserRid ?? 0;
                        TaskSheetResultData.wFollowUpBy = base.UpdateUserRid ?? 0;
                        TaskSheetResultData.wFollowUpDt = DateTime.UtcNow.AddHours(8);
                    }

                    TaskSheetResultData.wUsrRid = UcUserVM.UsrData == null ? 0 : UcUserVM.UsrData.RowID;
                    TaskSheetResultData.wRelateAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
                    TaskSheetResultData.wHasDoc = 'N';
                    SetTaskSheet_ShareRt _rt = new SetTaskSheet_ShareRt();
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    List<GetTaskSheetResult> lst = ParamIn.bData as List<GetTaskSheetResult>;
                    GetTaskSheetResult[] _lst = new GetTaskSheetResult[lst.Count()];
                    for (int i = 0; i < lst.Count(); i++) {
                        GetTaskSheetResult tmp = new GetTaskSheetResult();
                        Utils.CopyClassProperties(TaskSheetResultData, ref tmp);
                        tmp.wRelatedRid = lst[i].wRelatedRid;
                        tmp.wRelateAgentCodeIn = lst[i].wRelateAgentCodeIn;
                        _lst[i] = tmp;
                    }
                    _rt.pData = _lst;
                    SetTaskSheet_ShareRp _rp = __repository.SetTaskSheet(_rt, ParamIn.bActionType);
                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                        ParamIn.bType = "0";
                        return false;
                    } else {
                        if (ParamIn.bActionType == ActionType.INSERT)
                            ParamIn.bActionType = ActionType.UPDATE;
                        LoadTaskSheet(_rp.wLst.FirstOrDefault().RowID);
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }

                    ParamIn.bType = "1";
                } else {
                    TaskSheetResultData.wUpdBy = base.UpdateUserRid ?? 0;
                    TaskSheetResultData.wUpdDt = RollsMary.Share.Utils.Now;

                    if (ParamIn.bActionType == ActionType.INSERT) {
                        TaskSheetResultData.wCrtBy = base.UpdateUserRid ?? 0;
                        TaskSheetResultData.wFollowUpBy = base.UpdateUserRid ?? 0;
                        TaskSheetResultData.wFollowUpDt = DateTime.UtcNow.AddHours(8);
                    }

                    TaskSheetResultData.wUsrRid = UcUserVM.UsrData == null ? 0 : UcUserVM.UsrData.RowID;
                    TaskSheetResultData.wRelateAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";

                    SetTaskSheet_ShareRt _rt = new SetTaskSheet_ShareRt();
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    GetTaskSheetResult[] _lst = new GetTaskSheetResult[1];
                    TaskSheetResultData.wHasDoc = 'N';
                    _lst[0] = TaskSheetResultData;
                    _rt.pData = _lst;
                    SetTaskSheet_ShareRp _rp = __repository.SetTaskSheet(_rt, ParamIn.bActionType);
                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    } else {
                        if (_rp != null && _rp.wLst.Count() > 0) {
                            TaskSheetResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                            //if (ParamIn.bActionType == ActionType.INSERT) 
                            LoadTaskSheet(_rp.wLst.FirstOrDefault().RowID);

                            if (ParamIn.bActionType == ActionType.INSERT)
                                ParamIn.bActionType = ActionType.UPDATE;
                        }
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        #endregion Private functions

        #region Enable

        private bool __isActive = true;

        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        #endregion Enable

        #region Visibility
        private string __isShow = "Visible";

        public string IsShow {
            get { return this.__isShow; }
            set {
                Set(() => IsShow, ref __isShow, value);
            }
        }
        #endregion

        #region Close Command
        public override bool Before_CloseCommand() {
            if (!IsDirty)
                IsDirty = CompareChanges();
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        private bool CompareChanges() {
            if (__oldTaskSheetResultData == null)
                return true;
            if (__oldTaskSheetResultData.wDate != TaskSheetResultData.wDate)
                return true;
            if (__oldTaskSheetResultData.wTaskType != TaskSheetResultData.wTaskType)
                return true;
            if (__oldTaskSheetResultData.wSubTaskType != TaskSheetResultData.wSubTaskType)
                return true;
            if (__oldTaskSheetResultData.wIsInhouse != TaskSheetResultData.wIsInhouse)
                return true;
            if (__oldTaskSheetResultData.wContent != TaskSheetResultData.wContent)
                return true;
            if (__oldTaskSheetResultData.wRemark != TaskSheetResultData.wRemark)
                return true;
            if (__oldTaskSheetResultData.wTaskSheetStatus != TaskSheetResultData.wTaskSheetStatus)
                return true;
            if (__oldTaskSheetResultData.wStatus != TaskSheetResultData.wStatus)
                return true;
            if (__oldTaskSheetResultData.wRelateAgentCodeIn != TaskSheetResultData.wRelateAgentCodeIn)
                return true;
            if (__oldTaskSheetResultData.wUsrRid != TaskSheetResultData.wUsrRid)
                return true;

            return false;
        }
        #endregion

        #region Add/Edit Follow Staff
        private ICommand _addFollowStaff;
        public ICommand AddFollowStaff {
            get {
                if (_addFollowStaff == null) {
                    _addFollowStaff = new RelayCommand<object>((param) => AddTaskSheetFollowStaff(param));
                }
                return _addFollowStaff;
            }
        }

        private void AddTaskSheetFollowStaff(object pRecord) {
            if (TaskSheetResultData.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_saveHotelBookingFirst);
                return;
            }
            GetTaskSheetUsrLstResult result = new GetTaskSheetUsrLstResult();
            result.wTaskSheetRid = TaskSheetResultData.RowID;
            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT };
            bool isNew = CreatePopup(typeof(TaskSheetFollowDtlView), "", _param, true, ActionType.INSERT);
            if (isNew) {
                LoadFollowStaff(TaskSheetResultData.RowID);
            }
        }

        private ICommand _editFollowStaff;
        public ICommand EditFollowStaff {
            get {
                if (_editFollowStaff == null) {
                    _editFollowStaff = new RelayCommand<object>((param) => EditTaskSheetFollowStaff(param));
                }
                return _editFollowStaff;
            }
        }

        private void EditTaskSheetFollowStaff(object pRecord) {
            GetTaskSheetUsrLstResult result = pRecord as GetTaskSheetUsrLstResult;
            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.UPDATE };
            bool isNew = CreatePopup(typeof(TaskSheetFollowDtlView), "", _param, true, ActionType.UPDATE);
            if (isNew) {
                LoadFollowStaff(TaskSheetResultData.RowID);
            }
        }

        private ICommand _removeFollowStaff;
        public ICommand RemoveFollowStaff {
            get {
                if (_removeFollowStaff == null) {
                    _removeFollowStaff = new RelayCommand<object>((param) => RemoveTaskSheetFollowStaff(param));
                }
                return _removeFollowStaff;
            }
        }


        public void RemoveTaskSheetFollowStaff(object pRecord) {
            try {
                var result = __repository.SetTaskSheetUsr(new SetTaskSheetUsr_ShareRt() {
                    bIp = LoginInfo.wCurrentIp,
                    pData = new[] { new GetTaskSheetUsrLstResult {
                        RowID=(pRecord as GetTaskSheetUsrLstResult).RowID,
                        wStatus=(pRecord as GetTaskSheetUsrLstResult).wStatus,

            }},
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo
                }, ActionType.DELETE);
                if (!result.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), result.msg));
                } else {
                    LoadFollowStaff(TaskSheetResultData.RowID);
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), ex.Message));
            }
        }

        private ObservableCollection<GetTaskSheetUsrLstResult> _taskSheetUsrLst;
        public ObservableCollection<GetTaskSheetUsrLstResult> TaskSheetUsrLst {
            get { return _taskSheetUsrLst; }
            set { Set(() => TaskSheetUsrLst, ref _taskSheetUsrLst, value); }
        }


        private void LoadFollowStaff(long wTaskSheetRid) {
            GetTaskSheetUsrLstRt _rt = new GetTaskSheetUsrLstRt() {
                pTaskSheetRid = wTaskSheetRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetTaskSheetUsrLstRp _u = __repository.GetTaskSheetUsrLst(_rt);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                TaskSheetUsrLst = new ObservableCollection<GetTaskSheetUsrLstResult>(_u.wLst);

            } else {
                TaskSheetUsrLst = null;
            }
            if (!_u.msg.Equals("OK") && _u.wRecordCount == null) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "GetTaskSheetUsrLst", _u.msg));
            }
        }

        #endregion
    }
}