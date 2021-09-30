using CRM.Master.MasterService;
using CRM.Master.Model;
using CRM.Master.Service;
using CRM.Master.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class TaskSheetTypeLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetTypeLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        #region Constructor
        public TaskSheetTypeLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        private ObservableCollection<Option> __departmentList;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentList; }
            set {
                Set(() => DepartmentLst, ref __departmentList, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }

        private ObservableCollection<Option> __taskSheetTypeLst;
        public ObservableCollection<Option> TaskSheetTypeLst {
            get { return this.__taskSheetTypeLst; }
            set {
                Set(() => TaskSheetTypeLst, ref __taskSheetTypeLst, value);
                RaisePropertyChanged("TaskSheetTypeLst");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }


        private ObservableCollection<GetTaskSheetTypeLstResult> _TaskSheetTypeResult;
        public ObservableCollection<GetTaskSheetTypeLstResult> TaskSheetTypeResult { get { return _TaskSheetTypeResult; } set { Set(() => TaskSheetTypeResult, ref _TaskSheetTypeResult, value); } }

        #endregion
        public override void Preload() {
            __spvm.UcList1VM.SelectedValue = LoginInfo.wDept;
            //LoadData();
            //RaisePropertyChanged("IsEnable");
            //RaisePropertyChanged("IsAddNew");
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_TASKSHEETTYPELST;
            SetDtlTitleName(Lang.typeCRM_TASKSHEETTYPELST_Core);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        #region Function
        private void LoadDepartmentLst() {
            IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadTaskSheetTypeLst() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _taskSheetTypeLst = new ObservableCollection<Option>();
                GetTaskSheetTypeLstRt _rt = new GetTaskSheetTypeLstRt() {
                    pDepartmentCode = "",
                    pParentCode = "",
                    pStatus = ' ',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetTaskSheetTypeLstRp _u = _repository.GetTaskSheetTypeLst(_rt);
                ObservableCollection<Option> _taskSheetTypeList = new ObservableCollection<Option>();
                _taskSheetTypeList.Add(new Option { Title = string.Empty, Key = "" });
                if (_u != null && _u.wRecordCount > 0) {
                    foreach (GetTaskSheetTypeLstResult result in _u.wLst)
                        _taskSheetTypeList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                }
                TaskSheetTypeLst = _taskSheetTypeList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void EditData(object pRecord) {
            ModelBase _param = new ModelBase() { bData = pRecord, bActionType = ActionType.UPDATE };
            CreatePopup(typeof(TaskSheetTypeDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }
        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditTaskSheetTypeMessage() { wDepartmentCode = "", wCode = "", bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePopup(typeof(TaskSheetTypeDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetTaskSheetTypeLstResult>(pListView);
        }

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        #endregion

        #region Command
        //Grid Command

        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _delGrid;
            }
        }
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region private Function
        private async void LoadData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _taskSheetTypeLst = new ObservableCollection<Option>();
                GetTaskSheetTypeLstRt _rt = new GetTaskSheetTypeLstRt() {
                    pDepartmentCode = string.IsNullOrWhiteSpace(__spvm.UcList1VM.Key) ? "" : __spvm.UcList1VM.Key,
                    pParentCode = string.IsNullOrWhiteSpace(__spvm.UcList2VM.Key) ? "L" : __spvm.UcList2VM.Key,
                    pStatus = string.IsNullOrWhiteSpace(__spvm.UcList3VM.Key) ? ' ' : __spvm.UcList3VM.Key.ToCharArray()[0],
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetTaskSheetTypeLstRp _u = await _repository.GetTaskSheetTypeLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetTaskSheetTypeLstResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wDepartmentCode_DESC|") == 0) {//wDepartmentCode
                                _lst = _lst.OrderByDescending(s => s.wDepartmentCode).ToArray();
                            } else if (_sort.IndexOf("|wDepartmentCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDepartmentCode).ToArray();
                            } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wParentCode_DESC|") == 0) { //wParentCode
                                _lst = _lst.OrderByDescending(s => s.wParentCode).ToArray();
                            } else if (_sort.IndexOf("|wParentCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wParentCode).ToArray();
                            } else if (_sort.IndexOf("|wTitle_DESC|") == 0) { //wTitle
                                _lst = _lst.OrderByDescending(s => s.wTitle).ToArray();
                            } else if (_sort.IndexOf("|wTitle|") == 0) {
                                _lst = _lst.OrderBy(s => s.wTitle).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) { //wUpdDt
                                _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdByCName
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        TaskSheetTypeResult = new ObservableCollection<GetTaskSheetTypeLstResult>(_lst); ;

                        __UcPagerVM.RecordCount = TaskSheetTypeResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (TaskSheetTypeResult != null)
                            TaskSheetTypeResult.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void DelData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new EditTaskSheetTypeMessage() { bData = pRecord, bActionType = ActionType.DELETE, wDepartmentCode = ((GetTaskSheetTypeLstResult)pRecord).wDepartmentCode, wCode = ((GetTaskSheetTypeLstResult)pRecord).wCode, pActionType = 'D' });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pParam.bActionType == ActionType.DELETE) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                }
                //DeleteTaskSheetType(pParam);
            } else {
                CreatePageTaskSheetTypeDtl(pParam);
            }
        }

        private void CreatePageTaskSheetTypeDtl(ModelBase pParam) {
            CreatePage(typeof(TaskSheetTypeDtlView).Module.Name, typeof(TaskSheetTypeDtlView).FullName, ViewModelCode.CRM_TASKSHEETTYPEDTL, pParam, pParam.bActionType);
        }

        private async void DeleteTaskSheetType(ModelBase pParam) {
            if (pParam is EditTaskSheetTypeMessage) {
                GetTaskSheetTypeLstResult _TaskSheetTypeResult = pParam.bData as GetTaskSheetTypeLstResult;
                SetTaskSheetTypeRt _rt = new SetTaskSheetTypeRt() { bIp = LoginInfo.wCurrentIp };
                _rt.pLst = new SetTaskSheetTypeResult[] { new SetTaskSheetTypeResult { wDepartmentCode = _TaskSheetTypeResult.wDepartmentCode, wCode = _TaskSheetTypeResult.wCode } };
                SetTaskSheetTypeRp _rtn = await _repository.SetTaskSheetTypeAsync(_rt, ActionType.DELETE);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
                LoadData();
            }
        }

        #endregion

        #region DataBinding
        #endregion

        #region UC
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    LoadDepartmentLst();
                    LoadTaskSheetTypeLst();
                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wDepartment,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = DepartmentLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });
                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList2,
                          pSeq = 2,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemListName = Lang.wTaskSheetTypeParentCode,
                          pUcList_ItemList = TaskSheetTypeLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox

                      });
                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemListName = Lang.wStatus,
                        pUcList_ItemList = StatusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox

                    });

                }
                return __spvm;
            }
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

                    break;
            }
        }

        #endregion
    }
}
