using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class CompWinLossTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompWinLossTranLstViewModel>(TypeKey);
        }

        private PlaceRepository _repository = new PlaceRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPWINLOSSTRANLST;
            base.TitleName = Lang.typeCOMPWINLOSSTRANLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetCompWinLossTranResult> _CompWinLossTranLstResult;
        public ObservableCollection<GetCompWinLossTranResult> CompWinLossTranLstResult { get { return _CompWinLossTranLstResult; } set { Set(() => CompWinLossTranLstResult, ref _CompWinLossTranLstResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.Company,
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pCompIsShowAllLocation = false,
                    //    pCompIsShowCurrCode = false
                    //});
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 2,
                        pVisibility = true,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.UcDateTimePeriodVM.wFmDateTime = LoginInfo.wInputDate;
                    _spvm.UcDateTimePeriodVM.wToDateTime = ((DateTime)LoginInfo.wInputDate).AddDays(7).AddSeconds(-1);
                }
                return _spvm;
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

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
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

        public override void Run_AddCommand() {
            //CreatePopup(typeof(CompWinLossTranDtlView), "", new ModelBase { bData = _spvm }, true, ActionType.INSERT);
            CreatePage(typeof(CompWinLossTranDtlView).Module.Name, typeof(CompWinLossTranDtlView).FullName, ViewModelCode.COMPWINLOSSTRANDTL, new ModelBase { bData = new GetCompWinLossTranResult() }, ActionType.INSERT);

            base.Run_AddCommand();
        }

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
                GetCompWinLossTranRp _u = await _repository.GetCompWinLossTranAsync(new GetCompWinLossTranRt() {
                    //pCompNo = _spvm.UcCompanyVM.wCompNo,
                    //pLocation = _spvm.UcCompanyVM.wLocation,
                    pCompNo = 0,
                    pLocation = "",
                    pFromDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                });

                if (_u.wRecordCount > 0) {
                    CompWinLossTranLstResult = new ObservableCollection<GetCompWinLossTranResult>(_u.wLst);
                    _UcPagerVM.RecordCount = CompWinLossTranLstResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (CompWinLossTranLstResult != null)
                        CompWinLossTranLstResult.Clear();
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }


        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetCompWinLossTranResult)pRecord).RowID ?? 0, bData = (GetCompWinLossTranResult)pRecord, bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePage(typeof(CompWinLossTranDtlView).Module.Name, typeof(CompWinLossTranDtlView).FullName, ViewModelCode.COMPWINLOSSTRANDTL, pParam, pParam.bActionType);
        }

        #endregion


    }
}