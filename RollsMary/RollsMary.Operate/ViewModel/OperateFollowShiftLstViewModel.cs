using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運  ->  更期管理
    /// </summary>
    public class OperateFollowShiftLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateFollowShiftLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion
        private List<GetOperateLocationMappingResult> MappingLst;

        public OperateFollowShiftLstViewModel() {
            __repositoryDb = new OperateDbRepository();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATEFOLLOWSHIFTLST;
            TitleName = Lang.typeOPERATEFOLLOWSHIFTLST_Core;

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

        private ObservableCollection<GetOpFollowShiftLstResult> _FollowShiftLstResult;

        public ObservableCollection<GetOpFollowShiftLstResult> FollowShiftLstResult {
            get { return _FollowShiftLstResult; }
            set { Set(() => FollowShiftLstResult, ref _FollowShiftLstResult, value); }
        }

        private string _SelectedLocationGrp;
        public string SelectedLocationGrp {
            get { return _SelectedLocationGrp; }
            set {
                Set(() => SelectedLocationGrp, ref _SelectedLocationGrp, value);
                _UcPagerVM.PageNum = 1;
            }
        }

        private List<Option> _OperateShiftLst;
        public List<Option> OperateShiftLst {
            get {
                if (_OperateShiftLst == null) {
                    var lst = __repositoryDb.GetAllLookUpByTypeLst(new GetAllLookUpByTypeLstRt { pType = "OPERATESHIFT" });
                    _OperateShiftLst = lst.wLst.Select(s => new Option { Key = s.wCode, Title = s.wTitle }).ToList();
                    _OperateShiftLst.Insert(0, new Option { Key = "", Title = Lang.txtAll });
                }
                return _OperateShiftLst;
            }
        }

        private List<Option> _OperateLocationLst;
        public List<Option> OperateLocationLst {
            get {
                if (_OperateLocationLst == null) {
                    var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                        pTitleField = "",
                        pActiveField = 'Y',
                        pTypeField = "OPERATELOCATION",
                        bPageNumField = 1,
                        bPageSizeField = 99999
                    };
                    var _rp = __repositoryDb.OP_GetValue_GetOperateLoacationGrpLstNoWait(_rt);
                    if (_rp.msg == "OK") {
                        _OperateLocationLst = _rp.wLst.Select(s => new Option { KeyID = s.rowIDField, Key = s.wCodeField, Title = s.wTitleField }).ToList();
                        _OperateLocationLst.Insert(0, new Option { Key = "", Title = Lang.txtAll });
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
                return _OperateLocationLst;
            }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDate_DateText = Lang.wDate, pDateIsShowDate = true });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = OperateShiftLst, pUcList_ItemListName = Lang.wShift, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = OperateLocationLst, pUcList_ItemListName = Lang.txtLocation, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = new List<Option>() { new Option { Key = "", Title = Lang.txtAll } }, pUcList_ItemListName = Lang.txtSite, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

                }
                return _spvm;
            }
            set {
                _spvm = value;
            }
        }

        private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (_spvm.UcList2VM.Key == "") {
                    _spvm.UcList3VM.ItemList = new List<Option>() { new Option { Key = "", Title = Lang.txtAll } };
                    //_spvm.UcList3VM.RaisePropertyChanged("");
                    return;
                }

                if (MappingLst == null) {
                    var _rp = __repositoryDb.GetOperateLocationMapping(new GetOperateLocationMappingRt() { pLoacationGrpRid = null });
                    if (_rp.msg == "OK") {
                        MappingLst = _rp.wLst.ToList();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
                if (MappingLst != null) {
                    var map = MappingLst.Where(w => w.wLocationGrpRid == _spvm.UcList2VM.KeyID).Select(s => s.wPlaceCode).ToList();
                    if (map.Count > 0) {
                        var siteLst = SysInfo.mLookup.Where(w => w.wType == "OPERATESITE" && map.Contains(w.wCode)).ToList();
                        var lst = siteLst.Select(s => new Option { Key = s.wCode, Title = s.wTitle }).ToList();
                        lst.Insert(0, new Option { Key = "", Title = Lang.txtAll });
                        _spvm.UcList3VM.ItemList = lst;
                    }
                }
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

            CreatePage(typeof(OperateFollowShiftDtlView).Module.Name, typeof(OperateFollowShiftDtlView).FullName, MenuFunctionCd, new EditCustomerMessage() { RowId = -1, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd }, ActionType.INSERT);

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
                GetOpFollowShiftLstRt _rt = new GetOpFollowShiftLstRt() { };
                _rt.pDate = _spvm.UcDateVM.wDate;
                _rt.pDutyLocation = _spvm.UcList2VM.Key;
                _rt.pDutySiteCode = _spvm.UcList3VM.Key;
                _rt.pShift = string.IsNullOrWhiteSpace(_spvm.UcList1VM.Key) ? (int?)null : Convert.ToInt32(_spvm.UcList1VM.Key);

                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetOpFollowShiftLstRp _c = await __repositoryDb.GetOpFollowShiftLst(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        FollowShiftLstResult = new ObservableCollection<GetOpFollowShiftLstResult>(_c.wLst);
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
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetOpFollowShiftLstResult)pRecord).RowID, bActionType = ActionType.EDIT });
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePage(typeof(OperateFollowShiftDtlView).Module.Name, typeof(OperateFollowShiftDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);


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
