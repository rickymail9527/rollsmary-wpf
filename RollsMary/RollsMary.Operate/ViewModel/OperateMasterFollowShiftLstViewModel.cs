using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    public class OperateMasterFollowShiftLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateMasterFollowShiftLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        public OperateMasterFollowShiftLstViewModel() {
            __repositoryDb = new OperateDbRepository();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATEMASTERFOLLOWSHIFTLST;
            TitleName = Lang.typeOPERATEMASTERFOLLOWSHIFTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Set_ViewModel();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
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

        private ObservableCollection<GetMOpFollowShiftLstResult> _FollowShiftLstResult;

        public ObservableCollection<GetMOpFollowShiftLstResult> FollowShiftLstResult {
            get { return _FollowShiftLstResult; }
            set { Set(() => FollowShiftLstResult, ref _FollowShiftLstResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.YesNoOptLst.Options_All, pUcList_ItemListName = "是否無限", pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll, pUcList_ItemListName = "狀態", pUcList_ShowType = UcListShowType.ComboBox });


                }
                return _spvm;
            }
            set {
                _spvm = value;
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

        //Command Function
        public override void Run_AddCommand() {

            CreatePage(typeof(OperateMasterFollowShiftDtlView).Module.Name, typeof(OperateMasterFollowShiftDtlView).FullName, MenuFunctionCd, new EditCustomerMessage() { RowId = -1, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd }, ActionType.INSERT);

            base.Run_AddCommand();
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
            try {
                IsBusy = true;
                GetMOpFollowShiftLstRt _rt = new GetMOpFollowShiftLstRt() { };
                _rt.pIsUnlimited = _spvm.UcList1VM.Key;
                _rt.pStatus = _spvm.UcList2VM.Key;

                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetMOpFollowShiftLstRp _c = await __repositoryDb.GetMOpFollowShiftLst(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        FollowShiftLstResult = new ObservableCollection<GetMOpFollowShiftLstResult>(_c.wLst);
                        _UcPagerVM.RecordCount = FollowShiftLstResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (FollowShiftLstResult != null) {
                            FollowShiftLstResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetMOpFollowShiftLstResult)pRecord).RowID, bActionType = ActionType.EDIT });
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePage(typeof(OperateMasterFollowShiftDtlView).Module.Name, typeof(OperateMasterFollowShiftDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);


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
