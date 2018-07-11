using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class InterestRateLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<InterestRateLstViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.INTERESTRATELST;
            TitleName = Lang.txtInterestRateLst;
            //@@ModuleTitle = this.TitleName;

            base.Set_ViewModel();
        }

        private ObservableCollection<GetInterestRateListResult> _InterestRateResult;
        public ObservableCollection<GetInterestRateListResult> InterestRateResult { get { return _InterestRateResult; } set { Set(() => InterestRateResult, ref _InterestRateResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date
                        ,
                        pSeq = 1,
                        pVisibility = true
                        ,
                        pParentPanel = ParentPanel.NormalPanel
                        ,
                        pDateIsShowYear = true
                    });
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

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditInterestRateMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageInterestRateDtl(_param);
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.UcDateVM.Reset();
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
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetInterestRateListResult>(pListView);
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
                GetInterestRateRt _rt = new GetInterestRateRt() { pYear = _spvm.UcDateVM.wYear, pLineGrp = LoginInfo.wLineGrp, bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize, bSort = _UcPagerVM.SortParam };
                GetInterestRateLstRp _u = await _repository.GetInterestRateLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        InterestRateResult = new ObservableCollection<GetInterestRateListResult>(_u.mLst);
                        _UcPagerVM.RecordCount = InterestRateResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (InterestRateResult != null)
                            InterestRateResult.Clear();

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
            Check_ActionCodeProcess("EDIT", new EditInterestRateMessage() { RowId = ((GetInterestRateListResult)pRecord).RowId, pActionType = 'U', bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageInterestRateDtl(pParam);
        }

        private void CreatePageInterestRateDtl(ModelBase pParam) {

            CreatePage(typeof(InterestRateDtlView).Module.Name, typeof(InterestRateDtlView).FullName, "INTERESTRATEDTL", pParam, pParam.bActionType);

        }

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
        #endregion


    }
}
