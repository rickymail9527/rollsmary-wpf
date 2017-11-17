using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using CRM.Share.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Share.ViewModel.UserControls {

    /// <summary>
    /// CRM > ucTaskSheetLstViewModel
    /// </summary>
    public class UcTaskSheetLstViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTaskSheetLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private IShareRepository __repository;

        public UcTaskSheetLstViewModel(IShareRepository pRepository) {
            __repository = pRepository;
            //if (TaskSheetLstRt != null) {
            //    LoadData();
            //}
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_UCTASKSHEETLST;
            base.TitleName = Lang.typeCRM_UCTASKSHEETLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);

            base.Preload();
        }

        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                TaskSheetLstRt.bPageSize = UcPagerVM.PageSize;
                TaskSheetLstRt.bPageNum = UcPagerVM.PageNum;
                TaskSheetLstRt.bMainCompNo = 0;
                TaskSheetLstRt.pStatus = 'A';
                TaskSheetLstRt.bLangCd = LoginInfo.wUsrSysLang;
                GetTaskSheetLst_Base_ShareRp _u = await __repository.GetTaskSheetLst_BaseAsync(TaskSheetLstRt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        _u.wLst.ToList().ForEach(fe => fe.wTaskSheetStatusName = SysInfo.mCRMDBLookup.Where(v => v.wType == "TASKSHEET_STATUS" && v.wCode == fe.wTaskSheetStatus).Select(s => s.wTitle).FirstOrDefault() ?? "");

                        GetTaskSheetLst_BaseResult[] _lst = _u.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|RowID_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.RowID).ToArray();
                            } else if (_sort.IndexOf("|RowID|") == 0) {
                                _lst = _lst.OrderBy(s => s.RowID).ToArray();
                            } else if (_sort.IndexOf("|wCompNo_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wCompNo).ToArray();
                            } else if (_sort.IndexOf("|wCompNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCompNo).ToArray();
                            } else if (_sort.IndexOf("|wDeptCd_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wDeptCd).ToArray();
                            } else if (_sort.IndexOf("|wDeptCd|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDeptCd).ToArray();
                            } else if (_sort.IndexOf("|wDate_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wDate).ToArray();
                            } else if (_sort.IndexOf("|wDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDate).ToArray();
                            } else if (_sort.IndexOf("|wTaskType_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wTaskType).ToArray();
                            } else if (_sort.IndexOf("|wTaskType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wTaskType).ToArray();
                            } else if (_sort.IndexOf("|wSubTaskType_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wSubTaskType).ToArray();
                            } else if (_sort.IndexOf("|wSubTaskType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSubTaskType).ToArray();
                            } else if (_sort.IndexOf("|wContent_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wContent).ToArray();
                            } else if (_sort.IndexOf("|wContent|") == 0) {
                                _lst = _lst.OrderBy(s => s.wContent).ToArray();
                            } else if (_sort.IndexOf("|wIsInhouse_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wIsInhouse).ToArray();
                            } else if (_sort.IndexOf("|wIsInhouse|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIsInhouse).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }

                        TaskSheetLst = new ObservableCollection<GetTaskSheetLst_BaseResult>(_lst);
                        __UcPagerVM.RecordCount = TaskSheetLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (TaskSheetLst != null)
                            TaskSheetLst.Clear();

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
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

        #endregion Function

        #region Data Binding

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;

        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get {
                if (__taskSheetLstRt == null) {
                    __taskSheetLstRt = new GetTaskSheetLst_Base_ShareRt();
                    __taskSheetLstRt.PropertyChanged += __taskSheetLstRt_PropertyChanged;
                }
                return __taskSheetLstRt;
            }
        }

        private void __taskSheetLstRt_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "pRelatedRid":
                case "pRelatedType":
                    if (__taskSheetLstRt.pRelatedRid > 0 && !string.IsNullOrWhiteSpace(__taskSheetLstRt.pRelatedType))
                        LoadData();
                    break;
            }
        }

        private ObservableCollection<GetTaskSheetLst_BaseResult> __taskSheetLst;

        public ObservableCollection<GetTaskSheetLst_BaseResult> TaskSheetLst {
            get {
                return __taskSheetLst;
            }
            set {
                Set(() => TaskSheetLst, ref __taskSheetLst, value);
            }
        }

        #endregion Data Binding

        #region Commands

        private ICommand __addTaskSheetCmd;

        public ICommand AddTaskSheetCmd {
            get {
                if (__addTaskSheetCmd == null) {
                    __addTaskSheetCmd = new RelayCommand(() => AddTaskSheetCommand());
                }
                return __addTaskSheetCmd;
            }
        }

        private void AddTaskSheetCommand() {
            ModelBase _param = new TaskSheetModel() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd, bRowID = TaskSheetLstRt.pRelatedRid, pRelatedType = TaskSheetLstRt.pRelatedType, pRelateAgentCodeIn = TaskSheetLstRt.pRelateAgentCodeIn };
            CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.CRM_TASKSHEETDTL, _param, true, ActionType.INSERT);
            LoadData();
        }

        private void EditTaskSheetCommand(object pRecord) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = ((GetTaskSheetLst_BaseResult)pRecord).RowID };
            CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.CRM_TASKSHEETDTL, _param, true, ActionType.UPDATE);
            LoadData();
        }

        private ICommand __editTaskSheetCmd;

        public ICommand EditTaskSheetCmd {
            get {
                if (__editTaskSheetCmd == null) {
                    return __editTaskSheetCmd = new RelayCommand<object>((param) => EditTaskSheetCommand(param));
                }
                return __editTaskSheetCmd;
            }
            set {
                Set(() => EditTaskSheetCmd, ref __editTaskSheetCmd, value);
                RaisePropertyChanged("EditTaskSheetCmd");
            }
        }

        //private ICommand __deleteTaskSheetCmd;
        //public ICommand DeleteTaskSheetCmd {
        //    get {
        //        return __deleteTaskSheetCmd;
        //    }
        //    set {
        //        Set(() => DeleteTaskSheetCmd, ref __deleteTaskSheetCmd, value);
        //        RaisePropertyChanged("DeleteTaskSheetCmd");
        //    }
        //}

        #endregion Commands

        #region UcPagerVM

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        #endregion UcPagerVM
    }
}