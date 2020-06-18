using CRM.Master.MasterService;
using CRM.Master.Model;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class TaskSheetTypeLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetTypeLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetTaskSheetTypeLstResult> __taskSheetTypeLst;
        public ObservableCollection<GetTaskSheetTypeLstResult> TaskSheetTypeLst {
            get { return __taskSheetTypeLst; }
            set { Set(() => TaskSheetTypeLst, ref __taskSheetTypeLst, value); }
        }

        private ObservableCollection<Option> __taskSheetTypeOptionLst;
        public ObservableCollection<Option> TaskSheetTypeOptionLst {
            get { return __taskSheetTypeOptionLst; }
            set { Set(() => TaskSheetTypeOptionLst, ref __taskSheetTypeOptionLst, value); }
        }

        private ObservableCollection<Option> __deptLst;
        public ObservableCollection<Option> DeptLst {
            get { return __deptLst; }
            set { Set(() => DeptLst, ref __deptLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetTaskSheetTypeLstResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetTaskSheetTypeLstResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public TaskSheetTypeLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRM_TASKSHEETTYPELST;
            ModuleTitle = "TASKSHEETTYPELST";
            TitleName = Lang.typeCRM_TASKSHEETTYPELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new EditTaskSheetTypeMessage() {
                wDepartmentCode = string.Empty,
                wCode = string.Empty,
                bActionType = ActionType.INSERT,
                pActionType = 'I'
            };
            CreatePopup(typeof(TaskSheetTypeDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteTaskSheetType(pParam.bData as GetTaskSheetTypeLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region LOAD DATA
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _typeLst = null;
                ObservableCollection<Option> _deptLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _typeLst = this.LoadTaskSheetTypeLst(),
                        () => _deptLst = this.LoadDeptLst(),
                        () => _statusLst = LookupLst.Get("COMMON_STATUS"));
                });

                TaskSheetTypeOptionLst = _typeLst;
                DeptLst = _deptLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
                this.SearchPanelVM.UcList1VM.SelectedValue = LoginInfo.wDept;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDeptLst() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);

            return _lst;
        }

        private ObservableCollection<Option> LoadTaskSheetTypeLst() {
            var _rt = new GetTaskSheetTypeForOptionRt() {
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetTaskSheetTypeForOption(_rt);
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Where(item => item.wStatus == 'A' && string.IsNullOrWhiteSpace(item.wParentCode)).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageSize, UcPagerVM.PageNum));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    TaskSheetTypeLst = new ObservableCollection<GetTaskSheetTypeLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TaskSheetTypeLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetTaskSheetTypeLstRp LoadData(int pPageSize, int pPageNum) {
            var _rt = new GetTaskSheetTypeLstRt() {
                pDepartmentCode = SearchPanelVM.UcList1VM.Key.IsNull(string.Empty),
                pParentCode = SearchPanelVM.UcList2VM.Key.IsNull("L"),
                pStatus = SearchPanelVM.UcList3VM.Key.IsNull(" ")[0],
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetTaskSheetTypeLst(_rt);
        }

        private GetTaskSheetTypeLstResult[] LoadDataCallback(GetTaskSheetTypeLstRp _rp) {
            var _lst = default(GetTaskSheetTypeLstResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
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
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(GetTaskSheetTypeLstResult result) {
            var _param = new ModelBase() {
                bData = result,
                bActionType = ActionType.UPDATE
            };

            CreatePopup(typeof(TaskSheetTypeDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetTaskSheetTypeLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteTaskSheetType(GetTaskSheetTypeLstResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetTaskSheetTypeRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetTaskSheetTypeResult {
                        wDepartmentCode = result.wDepartmentCode,
                        wCode = result.wCode,
                        wStatus = 'T',
                        wUpdBy = pUpdBy
                    }
                };

                var _rp = await Task.Run(() => __repository.SetTaskSheetType(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, _rp.msg);
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                IsBusy = false;
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.wDepartment,
                    pVisibility = true,
                    pSeq = 1,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DeptLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wTaskSheetTypeParentCode,
                    pUcList_ItemList = TaskSheetTypeOptionLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox

                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList3,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wStatus,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox

                });

            return _spvm;
        }
        #endregion
    }
}
