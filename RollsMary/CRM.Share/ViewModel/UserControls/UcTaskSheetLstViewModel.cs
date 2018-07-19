using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using CRM.Share.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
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

        #region PUBLIC PROPERTIES
        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel() { PageNum = 1 };
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get {
                if (__taskSheetLstRt == null) {
                    __taskSheetLstRt = new GetTaskSheetLst_Base_ShareRt() { bIp = LoginInfo.wCurrentIp };
                    __taskSheetLstRt.PropertyChanged += __taskSheetLstRt_PropertyChanged;
                }
                return __taskSheetLstRt;
            }
        }

        private ObservableCollection<GetTaskSheetLst_BaseResult> __taskSheetLst;
        public ObservableCollection<GetTaskSheetLst_BaseResult> TaskSheetLst {
            get { return __taskSheetLst; }
            set { Set(() => TaskSheetLst, ref __taskSheetLst, value); }
        }

        #endregion PUBLIC PROPERTIES

        #region CONTRUCTOR
        public UcTaskSheetLstViewModel() {
            __repository = new ShareRepository();
        }
        #endregion

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRM_UCTASKSHEETLST;
            base.TitleName = Lang.typeCRM_UCTASKSHEETLST_Core;
        }

        #region Commands

        private ICommand __addTaskSheetCmd;
        public ICommand AddTaskSheetCmd {
            get { return __addTaskSheetCmd ?? (__addTaskSheetCmd = new RelayCommand(() => AddTaskSheetCommand())); }
        }

        private void AddTaskSheetCommand() {
            if (this.TaskSheetLstRt.pRelatedRid <= 0) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            } else {
                ModelBase _param = new TaskSheetModel() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd, bRowID = TaskSheetLstRt.pRelatedRid, pRelatedType = TaskSheetLstRt.pRelatedType, pRelateAgentCodeIn = TaskSheetLstRt.pRelateAgentCodeIn };
                CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.CRM_TASKSHEETDTL, _param, true, ActionType.INSERT);
                LoadData();
            }
        }

        private ICommand __editTaskSheetCmd;
        public ICommand EditTaskSheetCmd {
            get { return __editTaskSheetCmd ?? (__editTaskSheetCmd = new RelayCommand<object>((param) => EditTaskSheetCommand(param))); }
        }

        private void EditTaskSheetCommand(object pRecord) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = ((GetTaskSheetLst_BaseResult)pRecord).RowID };
            CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.CRM_TASKSHEETDTL, _param, true, ActionType.UPDATE);
            LoadData();
        }
        #endregion Commands

        #region Function
        private void _UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        private void __taskSheetLstRt_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "pRelatedRid":
                case "pRelatedType":
                    if (TaskSheetLstRt.pRelatedRid > 0 && !string.IsNullOrWhiteSpace(TaskSheetLstRt.pRelatedType))
                        LoadData();
                    break;
            }
        }

        private async void LoadData() {
            if (TaskSheetLstRt.pRelatedRid > 0) {
                try {
                    TaskSheetLstRt.bPageSize = UcPagerVM.PageSize;
                    TaskSheetLstRt.bPageNum = UcPagerVM.PageNum;
                    TaskSheetLstRt.bMainCompNo = 0;
                    TaskSheetLstRt.pStatus = 'A';
                    TaskSheetLstRt.bLangCd = LoginInfo.wUsrSysLang;

                    var _rp = await Task.Factory.StartNew(() => __repository.GetTaskSheetLst_Base(TaskSheetLstRt));
                    if (_rp.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            GetTaskSheetLst_BaseResult[] _lst = _rp.wLst;

                            _lst.Foreach(fe => fe.wTaskSheetStatusName = SysInfo.mCRMDBLookup.Where(v => v.wType == "TASKSHEET_STATUS" && v.wCode == fe.wTaskSheetStatus).Select(s => s.wTitle).FirstOrDefault() ?? "");

                            string _sort = __UcPagerVM.SortParam ?? "";
                            if (!string.IsNullOrWhiteSpace(_sort)) {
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
                            __UcPagerVM.RecordCount = TaskSheetLst.FirstOrDefault()?.wRecordCount ?? 0;
                        } else {
                            __UcPagerVM.RecordCount = 0;
                            TaskSheetLst?.Clear();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                }
            }
        }
        #endregion Function
    }
}