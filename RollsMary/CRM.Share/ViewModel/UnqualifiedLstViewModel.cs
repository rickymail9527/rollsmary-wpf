using CRM.Share.Service;
using CRM.Share.ShareService;
using CRM.Share.View;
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
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Share.ViewModel {

    public class UnqualifiedLstViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UnqualifiedLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties

        private IShareRepository _repository;

        #endregion private properties

        #region constructor

        public UnqualifiedLstViewModel(IShareRepository pRepository) {
            _repository = pRepository;
        }

        #endregion constructor

        #region option list

        private ObservableCollection<Option> _DepartmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this._DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref _DepartmentLst, value);
            }
        }

        private ObservableCollection<Option> _UnqualifiedTypeLst;

        public ObservableCollection<Option> UnqualifiedTypeLst {
            get { return this._UnqualifiedTypeLst; }
            set {
                Set(() => UnqualifiedTypeLst, ref _UnqualifiedTypeLst, value);
            }
        }

        private ObservableCollection<Option> _UnqualifiedReasonLst;

        public ObservableCollection<Option> UnqualifiedReasonLst {
            get { return this._UnqualifiedReasonLst; }
            set {
                Set(() => UnqualifiedReasonLst, ref _UnqualifiedReasonLst, value);
            }
        }

        private ObservableCollection<Option> _UnqualifiedStatusLst;

        public ObservableCollection<Option> UnqualifiedStatusLst {
            get { return this._UnqualifiedStatusLst; }
            set {
                Set(() => UnqualifiedStatusLst, ref _UnqualifiedStatusLst, value);
            }
        }

        #endregion option list

        #region UC

        private SearchPanelViewModel __spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadDepartment();
                    LoadUnqualifiedType();
                    LoadUnqualifiedReason();
                    LoadUnqualifiedStatus();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.txtCRMDept,
                          pVisibility = true,
                          pSeq = 1,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = DepartmentLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.DateTimePeriod,
                         pSeq = 2,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel,
                         pDatePeriod_txtDatePeriod = Lang.wDate,
                         pDatePeriod_IsShowDateShift = false,
                         pDatePeriod_IsShowTime = false
                     });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pUcList_ItemListName = Lang.global_txtTypeCode,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = UnqualifiedTypeLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pUcList_ItemListName = Lang.wReason,
                        pVisibility = true,
                        pSeq = 4,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = UnqualifiedReasonLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pUcList_ItemListName = Lang.wStatus,
                        pVisibility = true,
                        pSeq = 5,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = UnqualifiedStatusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                }
                return __spvm;
            }
        }

        private UcPagerViewModel __ucPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        #endregion UC

        #region Data

        private ObservableCollection<GetUnqualifiedLstResult> __UnqualifiedLstResultData = new ObservableCollection<GetUnqualifiedLstResult>();

        public ObservableCollection<GetUnqualifiedLstResult> UnqualifiedLstResultData {
            get { return __UnqualifiedLstResultData; }
            set { Set(() => UnqualifiedLstResultData, ref __UnqualifiedLstResultData, value); }
        }

        #endregion Data

        #region override functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_UNQUALIFIEDLST;
            ModuleTitle = "CRM_UNQUALIFIEDLST";
            TitleName = Lang.typeCRM_UNQUALIFIEDLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            //Default value
            __spvm.UcList1VM.SelectedValue = LoginInfo.wDept;
            __spvm.UcList4VM.SelectedValue = "ACTIVE";

            //Load option list
            LoadDepartment();
            LoadUnqualifiedType();
            LoadUnqualifiedReason();
            LoadUnqualifiedStatus();

            Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();

            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __ucPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = UnqualifiedLstResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRM_UNQUALIFIEDLST };
            CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        private ICommand __editGrid;

        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        #endregion override functions

        #region load data

        private async void LoadData() {
            try {
                GetUnqualifiedLstRt _rt = new GetUnqualifiedLstRt() {
                    pDeptCd = __spvm.UcList1VM.SelectedValue,
                    pUnqualifiedType = __spvm.UcList2VM.SelectedValue,
                    pReason = __spvm.UcList3VM.SelectedValue,
                    pFromDate = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDate : null,
                    pUnqualifiedStatus = __spvm.UcList4VM.SelectedValue,
                    pToDate = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDate : null,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    bPageSize = UcPagerVM.PageSize,
                    bPageNum = UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp
                };
                GetUnqualifiedLstRp _u = await Task.Run(() => _repository.GetUnqualifiedLst(_rt));
                if (_u.msg == "OK") {
                    if (_u != null) {
                        UnqualifiedLstResultData = new ObservableCollection<GetUnqualifiedLstResult>(_u.wLst);
                        UcPagerVM.RecordCount = UnqualifiedLstResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 1;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (UnqualifiedLstResultData != null)
                            UnqualifiedLstResultData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDepartment() {
            IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>();
                DepartmentLst.Add(new Option { Title = string.Empty, Key = "" });
                foreach (Option _result in RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept)
                    DepartmentLst.Add(_result);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadUnqualifiedType() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _unqualifiedTypeLst = new ObservableCollection<Option>();
                _unqualifiedTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_TYPE").ToList())
                        _unqualifiedTypeLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                UnqualifiedTypeLst = _unqualifiedTypeLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadUnqualifiedReason() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _unqualifiedReasonLst = new ObservableCollection<Option>();
                _unqualifiedReasonLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_REASON").ToList())
                        _unqualifiedReasonLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                UnqualifiedReasonLst = _unqualifiedReasonLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadUnqualifiedStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _unqualifiedStatusLst = new ObservableCollection<Option>();
                _unqualifiedStatusLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_STATUS").ToList())
                        _unqualifiedStatusLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                UnqualifiedStatusLst = _unqualifiedStatusLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion load data

        #region Private function

        private void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

                    break;
            }
        }

        private void EditData(object pRecord) {
            GetUnqualifiedLstResult _rec = pRecord as GetUnqualifiedLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_UNQUALIFIEDLST, bRowID = (pRecord as GetUnqualifiedLstResult).RowID };
            CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion Private function
    }
}