using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class KPIReturnMCommisionSettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ReturnMCommisionSettingViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public KPIReturnMCommisionSettingViewModel(IMarketingRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.KPIRETURNMCOMMISSIONSETTING;
            ModuleTitle = Lang.typeKPIRETURNMCOMMISSIONSETTING_Core;
            TitleName = Lang.typeKPIRETURNMCOMMISSIONSETTING_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            //Run_Base_Command(CommandLst.SearchCommand);
            // _UcPagerVM.PageNum = 1;
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
            Load_Data();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBPlaySetResult>(pListView);
        //}

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 1,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TeamRoleLst.Options_KPI, pUcList_ItemListName = Lang.wRole, pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single });
                }
                return _spvm;
            }
        }

        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            Load_Data(true);
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (EReturnMCommSetData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            Save_Data();
            __AddedRecord = 0;
            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetKPIReturnMCommSetResult)param));
                }
                return __DelCommand;
            }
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

        #endregion

        #region Data Binding

        private DataList<GetKPIReturnMCommSetResult> __EReturnMCommSetData = null;

        public DataList<GetKPIReturnMCommSetResult> EReturnMCommSetData {
            get { return __EReturnMCommSetData; }
            set {
                Set(() => EReturnMCommSetData, ref __EReturnMCommSetData, value);
                //_UcPagerVM.PageNum = 1;
            }
        }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        public int __AddedRecord = 0;
        //#endregion

        //#region Function

        //_UcUnderPagerVM_PropertyChanged
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        //Run_Base_Command(CommandLst.SearchCommand);
                        Load_Data();
                    } else {
                        //Load_Data();
                    }
                    break;
            }
        }

        private async void Load_Data(bool search = false) {
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;


                __AddedRecord = 0;
                IsBusy = true;
                //bool _IsAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp(SearchPanelVM.UcCompanyVM.wCompNo);

                //HideColumns = _IsAllSelectRollModeComp ? "" : "3,5,6";
                GetKPIReturnMCommSetRt _rt = new GetKPIReturnMCommSetRt() { };
                if (search) {
                    _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                    _rt.pRole = _spvm.UcList1VM.SelectedItem.Key;

                } else {
                    _rt.pYearMth = "";
                    _rt.pRole = "";
                }



                GetKPIReturnMCommSetRp _u = await _repository.GetKPIReturnMCommSetAsync(_rt);

                if (_u.wRecordCount > 0) {
                    //DataList<GetEReturnMCommSetResult> tmp = new DataList<GetEReturnMCommSetResult>(_u.wLst);
                    //foreach(GetEReturnMCommSetResult t in tmp) {
                    //    t.DeleteVisibility = Visibility.Hidden;
                    //}
                    EReturnMCommSetData = new DataList<GetKPIReturnMCommSetResult>(_u.wLst.Skip(pageNum * pageSize).Take(pageSize));
                    //EReturnMCommSetData = EReturnMCommSetData.Skip(pageNum * pageSize).Take(pageSize); //paging

                    _UcPagerVM.RecordCount = _u.wLst.Count();

                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();


                } else {
                    EReturnMCommSetData = new DataList<GetKPIReturnMCommSetResult>();
                    _UcPagerVM.RecordCount = 0;
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {
            if (__AddedRecord == 0) {
                EReturnMCommSetData.Add(new GetKPIReturnMCommSetResult() {
                    DeleteVisibility = Visibility.Visible,
                    wYearMth = "",
                    wCommRate = 0,
                    wStatus = "A",
                    wUpdBy = 0,
                    wUpdDt = DateTime.Now,
                    wGroupID = "AGENT",
                    RecordState = "I",

                });
                __AddedRecord++;
            }
        }

        private void Del_Data(GetKPIReturnMCommSetResult pItem) {
            EReturnMCommSetData.Remove(pItem);
            __AddedRecord--;
        }

        private async void Save_Data() {
            try {
                __AddedRecord = 0;
                IsBusy = true;
                DataList<GetKPIReturnMCommSetResult> UpdateData = EReturnMCommSetData.GetChange();
                List<GetReturnMCommSetResult> _rtData = new List<GetReturnMCommSetResult>();

                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wYearMth = item.YearMth_Year + item.YearMth_Month;

                    GetReturnMCommSetResult data = new GetReturnMCommSetResult() {
                        RowID = item.RowID,
                        wYearMth = item.wYearMth,
                        wRole = item.wRole,
                        wCommRate = item.wCommRate,
                        wStatus = item.wStatus,
                        wUpdBy = item.wUpdBy,
                        wUpdDt = item.wUpdDt,
                        wGroupID = item.wGroupID,
                        wKPIType = "RollComm_MD",
                        RecordState = item.RecordState

                    };
                    _rtData.Add(data);
                }

                UpdateData.OrderBy(a => a.RecordState);

                SetEReturnMCommSetRt _rt = new SetEReturnMCommSetRt() {
                    pData = _rtData.ToArray(),
                    bMainCompNo = LoginInfo.wCompNo
                };

                SetEReturnMCommSetRp _u = _repository.SetEReturnMCommSet(_rt);

                if (_u.msg == "OK") {
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

    }
}
