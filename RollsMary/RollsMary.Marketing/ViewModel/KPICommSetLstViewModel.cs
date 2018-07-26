using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class KPICommSetLstViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<KPICommSetLstViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.KPICOMMSETLST;
            base.TitleName = Lang.typeKPICOMMSETLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            LoadData();
            base.Preload();
        }

        private ObservableCollection<GetKPICommSetResult> _DataSet_KPICommSet;
        public ObservableCollection<GetKPICommSetResult> DataSet_KPICommSet { get { return _DataSet_KPICommSet; } set { Set(() => DataSet_KPICommSet, ref _DataSet_KPICommSet, value); } }



        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcDepartment, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    // _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TeamRoleLst.RoleTargetOptionsAll, pUcList_ItemListName = Lang.wRole, pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.MDTeamLst.OptionsAll, pUcList_ItemListName = Lang.txtGroup });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        //private bool _IsEnableAdd {
        //    get {
        //        return !string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) &&
        //            !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedItem.Key) &&
        //            !string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth) &&
        //            _spvm.UcDepartmentVM.wDepartmentRid != 0;
        //    }
        //}

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            //Run_Base_Command(CommandLst.SearchCommand);
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            LoadData(true);
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            GetKPICommSetResult _r = new GetKPICommSetResult();
            _r.wYear = _spvm.UcDateVM.wYear;
            _r.wMonth = _spvm.UcDateVM.wMonth;



            DateTime curYearMonth = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1, 0, 0, 0);
            DateTime filterYearMth = new DateTime(int.Parse(_spvm.UcDateVM.wYear), int.Parse(_spvm.UcDateVM.wMonth), 1, 0, 0, 0);


            if (DateTime.Compare(curYearMonth, filterYearMth) < 0 || DateTime.Compare(curYearMonth, filterYearMth) == 0) {
                if (DataSet_KPICommSet.Where(a => a.wYear == _spvm.UcDateVM.wYear && a.wMonth == _spvm.UcDateVM.wMonth).Count() == 0) {
                    ModelBase _param = new ModelBase() { bData = _r, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.KPICOMMSETDTL };
                    CreatePage(typeof(KPICommSetDtlView).Module.Name, typeof(KPICommSetDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
                } else {
                    ShowMessage(DialogType.Error, MsgLang.err_MonthlyRecord_Exist);
                }
            } else {
                ShowMessage(DialogType.Error, MsgLang.err_PreviousYearMth);
            }
            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRoleTargetLst_ByHeaderResult>(pListView);
        //}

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

        private async void LoadData(bool pIsSearch = false) {
            IsBusy = true;
            try {
                GetKPICommSetRt _rt = new GetKPICommSetRt();

                if (pIsSearch) {
                    _rt = new GetKPICommSetRt() {
                        pRowID = 0,
                        pYear = string.IsNullOrEmpty(_spvm.UcDateVM.wYear) ? null : _spvm.UcDateVM.wYear,
                        pMth = string.IsNullOrEmpty(_spvm.UcDateVM.wMonth) ? null : _spvm.UcDateVM.wMonth,
                        pDeptRID = 0, //SP will configure the MD department
                        pGroup = string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) ? null : _spvm.UcList2VM.SelectedItem.Key,
                        pAddRecord = "N"
                    };
                } else {
                    _rt = new GetKPICommSetRt() {
                        pRowID = 0,
                        pYear = null,
                        pMth = null,
                        pDeptRID = 0,
                        pGroup = null,
                        pAddRecord = "N"
                    };
                }


                GetKPICommSetRp _u = await _repository.GetKPICommSetAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        _u.wLst = _u.wLst.GroupBy(a => new { a.wYear, a.wMonth, a.wDeptRid, a.wGroupID }).Select(
                            g => new GetKPICommSetResult() {
                                wYear = g.Key.wYear,
                                wMonth = g.Key.wMonth,
                                wDeptRid = g.Key.wDeptRid,
                                wGroupID = g.Key.wGroupID,
                                wUpdByCName = g.Select(a => a.wUpdByCName).FirstOrDefault(),
                                wUpdDt = g.Select(a => a.wUpdDt).FirstOrDefault(),
                                wDeptCName = g.Select(a => a.wDeptCName).FirstOrDefault(),
                            }
                            ).ToArray();
                        DataSet_KPICommSet = new ObservableCollection<GetKPICommSetResult>(_u.wLst);
                        _UcPagerVM.RecordCount = DataSet_KPICommSet.Count();
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        //DataSet_KPICommSet = new ObservableCollection<GetKPICommSetResult>();
                        _UcPagerVM.RecordCount = 0;
                        if (DataSet_KPICommSet != null)
                            DataSet_KPICommSet.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private void EditData(object pRecord) {
            var _r = ((GetKPICommSetResult)pRecord);
            ModelBase _param = new ModelBase() { bData = _r, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.KPICOMMSETDTL };
            CreatePage(typeof(KPICommSetDtlView).Module.Name, typeof(KPICommSetDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }

        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    CreatePage(typeof(RoleTargetDtlView).Module.Name, typeof(RoleTargetDtlView).FullName, ViewModelCode.ROLETARGETDTL, pParam, pParam.bActionType);
        //}

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void SetInitSearchPanel() {
            //_spvm.UcDepartmentVM.PropertyChanged += UcDepartmentVM_PropertyChanged;
            //_spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
            //_spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            //_spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

            // 部門, 小組, 組員
            //_spvm.UcDepartmentVM.wDepartmentRid = 0;
            //_spvm.UcDepartmentVM.IsShowTeamMember = false;
            //_spvm.UcDepartmentVM.IsShowDepartment = true;
            //_spvm.UcDepartmentVM.IsShowTeam = false;

            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
            //_spvm.VisSearchPanel = System.Windows.Visibility.Visible;
            //_spvm.VisShortSearchPanel = System.Windows.Visibility.Visible;
        }

        //private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wYearMth":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcDepartmentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wDepartmentRid":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}
        #endregion

    }
}