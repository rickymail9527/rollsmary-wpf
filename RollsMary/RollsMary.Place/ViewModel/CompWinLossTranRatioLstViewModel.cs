using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class CompWinLossTranRatioLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompWinLossTranRatioLstViewModel>(TypeKey);
        }

        private PlaceRepository _repository = new PlaceRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPWINLOSSRATIOLST;
            base.TitleName = Lang.txtCompWinLossTranRatioLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _spvm.UcList1VM.PropertyChanged += _CompWinLossTranRatioTypeLst_PropertyChanged;
            _spvm.UcCompanyVM.IsShowLocation = false;
            _spvm.UcCompanyVM.IsShowComp = false;
            _spvm.UcCompanyVM.IsShowAllCompany = true;
            _spvm.UcCompanyVM.IsShowCage = false;
            _spvm.UcCompanyVM.wLocation = "";
            _spvm.UcCompanyVM.wCompNo = 0;

            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        private ObservableCollection<GetCompWinLossTranRatioResult> _CompWinLossTranRationResult;
        public ObservableCollection<GetCompWinLossTranRatioResult> CompWinLossTranRatioResult { get { return _CompWinLossTranRationResult; } set { Set(() => CompWinLossTranRatioResult, ref _CompWinLossTranRationResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pText_Text = Lang.wType, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.CompWinLossTranRatioTypeLst.OptionsAll, pUcList_ItemListName = Lang.wType });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 2, pText_Text = Lang.wCode, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowCurrCode = false, pIsCompanyAll = true });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pText_Text = Lang.wYearMth, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true });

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

        private List<Option> _LocationGrpCompLst;
        public List<Option> LocationGrpCompLst {
            get {
                if (_LocationGrpCompLst == null) {
                    _LocationGrpCompLst = new List<Option>();

                    _LocationGrpCompLst.AddRange(Share.Global.OptionLst.CompanyLst.Options);
                    _LocationGrpCompLst.AddRange(Share.Global.OptionLst.LocationGrpLst.Options);
                }

                return _LocationGrpCompLst;
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetCompWinLossTranRatioResult(), bActionType = ActionType.INSERT };
            CreatePageUsrDtl(_param);
            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCompanyResult>(pListView);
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

        private async void LoadData() {
            IsBusy = true;
            try {
                GetCompWinLossTranRatioRt _rt = new GetCompWinLossTranRatioRt() {
                    pType = _spvm.UcList1VM.Key,
                    pCode = _spvm.UcList1VM.Key == "LOCATIONGRP" ? _spvm.UcCompanyVM.wLocation : _spvm.UcList1VM.Key == "COMP" ? _spvm.UcCompanyVM.wCompNo.ToString() : "",
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetCompWinLossTranRatioRp _u = await _repository.GetCompWinLossTranRatioAsync(_rt);
                //_ucCustomerLstVM.wAgentCodeIn = _ucAgentVM.wAgentCodeIn;
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CompWinLossTranRatioResult = new ObservableCollection<GetCompWinLossTranRatioResult>(_u.wLst);
                        _UcPagerVM.RecordCount = CompWinLossTranRatioResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CompWinLossTranRatioResult != null)
                            CompWinLossTranRatioResult.Clear();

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
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT });
        }

        private void CreatePageUsrDtl(ModelBase pParam) {
            CreatePage(typeof(CompWinLossTranRatioDtlView).Module.Name, typeof(CompWinLossTranRatioDtlView).FullName, ViewModelCode.COMPWINLOSSRATIODTL, pParam, pParam.bActionType);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePage(typeof(CompWinLossTranRatioDtlView).Module.Name, typeof(CompWinLossTranRatioDtlView).FullName, ViewModelCode.COMPWINLOSSRATIODTL, pParam, pParam.bActionType);

            // Popup View
            //CreatePopup(typeof(CompanyDtlView), "COMPANYDTL_RTN", pParam,true);
        }

        void _UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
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

        private void _CompWinLossTranRatioTypeLst_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (_spvm.UcList1VM.Key == "LOCATIONGRP") {
                        _spvm.UcCompanyVM.IsShowLocation = true;
                        _spvm.UcCompanyVM.IsShowComp = false;
                        _spvm.UcCompanyVM.IsShowAllCompany = true;
                        _spvm.UcCompanyVM.IsShowCage = false;
                        _spvm.UcCompanyVM.wLocation = "";
                        _spvm.UcCompanyVM.wCompNo = 0;
                    } else if (_spvm.UcList1VM.Key == "COMP") {
                        _spvm.UcCompanyVM.IsShowLocation = false;
                        _spvm.UcCompanyVM.IsShowComp = true;
                        _spvm.UcCompanyVM.IsShowAllCompany = true;
                        _spvm.UcCompanyVM.IsShowCage = false;
                        _spvm.UcCompanyVM.wLocation = "";
                        _spvm.UcCompanyVM.wCompNo = 0;
                    } else {
                        _spvm.UcCompanyVM.IsShowLocation = false;
                        _spvm.UcCompanyVM.IsShowComp = false;
                        _spvm.UcCompanyVM.IsShowAllCompany = true;
                        _spvm.UcCompanyVM.IsShowCage = false;
                        _spvm.UcCompanyVM.wLocation = "";
                        _spvm.UcCompanyVM.wCompNo = 0;
                    }
                    break;
            }
        }

        private void Reset() {
            _spvm.UcList1VM.SelectedValue = "";
            _spvm.UcDateVM.wYearMth = "";
            _spvm.UcCompanyVM.wLocation = "";
            _spvm.UcCompanyVM.wCompNo = 0;
        }
        #endregion


    }
}