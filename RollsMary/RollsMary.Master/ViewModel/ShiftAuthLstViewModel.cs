using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class ShiftAuthLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftAuthLstViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTAUTHLST;
            TitleName = Lang.typeSHIFTAUTHLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }

        private ObservableCollection<GetShiftAuthListResult> __ShiftAuthListResult;
        public ObservableCollection<GetShiftAuthListResult> ShiftAuthListResult { get { return __ShiftAuthListResult; } set { Set(() => ShiftAuthListResult, ref __ShiftAuthListResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 2,
                        pVisibility = true,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtDept,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.UcDateTimePeriodVM.wFmDateTime = LoginInfo.wInputDate;
                    _spvm.UcDateTimePeriodVM.wToDateTime = ((DateTime)LoginInfo.wInputDate).AddDays(7).AddSeconds(-1);
                    _spvm.UcList1VM.SelectedValue = LoginInfo.wDept;
                    _spvm.UcList1VM.wIsEnabled = false;
                }
                return _spvm;
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            _spvm.Reset();
            _spvm.UcDateTimePeriodVM.wFmDateTime = LoginInfo.wInputDate;
            _spvm.UcDateTimePeriodVM.wToDateTime = ((DateTime)LoginInfo.wInputDate).AddDays(7).AddSeconds(-1);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //Set_Transfer(new Share.Models.TransferModel(), true);
            _UcPagerVM.PageNum = 1;
            //LoadData();
            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            CreatePopup(typeof(ShiftAuthDtlView), "", new ModelBase { bData = _spvm }, true, ActionType.INSERT);
            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetShiftAuthListResult>(pListView);
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)
                //LoadData();
                Run_Base_Command(CommandLst.SearchCommand);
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

        #region Function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetShiftAuthLstRp _u = await _repository.GetShiftAuthLst(new GetShiftAuthLstRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pDept = _spvm.UcList1VM.SelectedValue,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn
                });

                if (_u.wRecordCount > 0) {
                    ShiftAuthListResult = new ObservableCollection<GetShiftAuthListResult>(_u.wLst);
                    _UcPagerVM.RecordCount = ShiftAuthListResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (ShiftAuthListResult != null)
                        ShiftAuthListResult.Clear();
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }
        private void EditData(object pRecord) {
            CreatePopup(typeof(ShiftAuthDtlView), "", new ModelBase() {
                bRowID = ((GetShiftAuthListResult)pRecord).RowID,
                bData = _spvm,
            }, true, ActionType.EDIT);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            //Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
            //    pLibraryName = typeof(CompanyDtl).Module.Name,
            //    pNamespace = typeof(CompanyDtl).FullName,
            //    pMenuFunctionCd = "COMPANYDTL",
            //    pParentTypeKey = TypeKey,
            //    pParam = pParam
            //});
            // Popup View
            //CreatePopup(typeof(CompanyDtl), "COMPANYDTL_RTN", pParam,true);
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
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
