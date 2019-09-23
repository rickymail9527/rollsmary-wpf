using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// PokerQueueManagement
    /// </summary>
    public class PokerQueueLstManagementViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            if (_UcPagerVM != null) {

                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {

                UcUnderPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerCommRateSetViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerQueueLstManagementViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERQUEUELSTMANAGEMENT;
            SetDtlTitleName(Lang.typePOKERQUEUELSTMANAGEMENT_Core);
            ModuleTitle = Lang.typePOKERQUEUELSTMANAGEMENT_Core;
            this.TitleName = Lang.typePOKERQUEUELSTMANAGEMENT_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {


            LoadPokerTranLst();

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        #region private

        private void getPageList() {

            EReturnPokerReserveLst = new DataList<GetPokerReserveLstResult>(PokerReserveLst_Org.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            LoadData(true);
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private DataList<GetPokerReserveLstResult> _PokerReserveLst_Org = new DataList<GetPokerReserveLstResult>();
        public DataList<GetPokerReserveLstResult> PokerReserveLst_Org {
            get { return _PokerReserveLst_Org; }
            set {
                Set(() => PokerReserveLst_Org, ref _PokerReserveLst_Org, value);
            }
        }


        private DataList<GetPokerReserveLstResult> _EReturnPokerReserveLst = new DataList<GetPokerReserveLstResult>();
        public DataList<GetPokerReserveLstResult> EReturnPokerReserveLst {
            get { return _EReturnPokerReserveLst; }
            set {
                Set(() => EReturnPokerReserveLst, ref _EReturnPokerReserveLst, value);
            }
        }


        //private DataList<GetPokerReserveLstResult> _PokerReserveLst = new DataList<GetPokerReserveLstResult>();
        //public DataList<GetPokerReserveLstResult> PokerReserveLst {
        //    get { return _PokerReserveLst; }
        //    set {
        //        Set(() => PokerReserveLst, ref _PokerReserveLst, value);
        //    }
        //}

        private DataList<GetPokerReserveLstResult> _PokerReserveLst_Old = new DataList<GetPokerReserveLstResult>();
        public DataList<GetPokerReserveLstResult> PokerReserveLst_Old {
            get { return _PokerReserveLst_Old; }
            set {
                Set(() => PokerReserveLst_Old, ref _PokerReserveLst_Old, value);
            }
        }
        #endregion


        #region uc
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {

                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //pokerTran RefNo
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        //      pUcList_ItemList = Share.Global.OptionLst.Poker.AgentStageOptLst.Options_all,
                        pUcList_ItemListName = Lang.txtPokerActivityNo
                    });

                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    // 公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowLocation = true,
                        pCompIsShowCurrCode = false,
                    });

                    //遊戲類型
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerGameTypeOptLst.Options,
                        pUcList_ItemListName = Lang.txtPokerGameType
                    });

                    //賭局狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerGameStageOptLst.Options_all,

                        pUcList_ItemListName = Lang.wPokerGameStage
                    });

                    _spvm.UcList3VM.SelectedValue = "OPEN";

                    //Table Name
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.AgentStageOptLst.Options_all,
                        pUcList_ItemListName = Lang.wTableCName
                    });

                    //Poker Date
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDateIsShowDate = true
                    });
                    LoadTableLst();

                    if (_spvm != null) {
                        _spvm.UcCompanyVM.PropertyChanged += UcCompany_PropertyChanged;
                    }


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

        private UcPagerViewModel _UcUnderPagerVM;

        public UcPagerViewModel UcUnderPagerVM {
            get {
                if (_UcUnderPagerVM == null) {
                    _UcUnderPagerVM = new UcPagerViewModel();

                }
                return _UcUnderPagerVM;
            }
        }

        void UcCompany_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedCompany":
                    LoadTableLst();
                    break;

            }
        }
        #endregion


        #region Command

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

            _UcPagerVM.PageSize = 20;
            //       LoadPokerTranLst();
            LoadData(true);

            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PokerReserveLst_Org, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POKERQUEUEDTL };
            CreatePopup(typeof(PokerQueueDtlView), _param.bFunctionCd, _param, true);
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetPokerReserveLstResult GetPokerReserveLstData = pRecord as GetPokerReserveLstResult;
            ModelBase _param = new ModelBase() { bData = GetPokerReserveLstData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERQUEUEDTL, bRowID = GetPokerReserveLstData.PokerReserveRID };
            CreatePopup(typeof(PokerQueueDtlView), _param.bFunctionCd, _param, true);

        }

        #endregion

        #region Private Function
        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;
                GetPokerReserveLstRt rt = new GetPokerReserveLstRt();

                if (search) {
                    rt.pPokerTranRID = _spvm.UcList1VM.SelectedItem == null ? 0 : _spvm.UcList1VM.SelectedItem.KeyID;
                    rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? "" : _spvm.UcAgentCodeVM.wAgentCodeIn;
                    rt.pCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo;
                    rt.pCageCodeIn = _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn;
                    rt.pGameType = _spvm.UcList2VM.SelectedValue;
                    rt.pPokerTranRecStage = _spvm.UcList3VM.SelectedValue;
                    rt.pTableCodeIn = _spvm.UcList4VM.SelectedItem == null ? "" : _spvm.UcList4VM.SelectedItem.Key;
                    rt.pPokerDate = _spvm.UcDateVM.wDate;

                }

                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();

                GetPokerReserveLstRp _rtn = new GetPokerReserveLstRp();
                _rtn = await _repository.GetPokerReserveLstAsync(rt);
                if (_rtn.wRecordCount > 0) {
                    PokerReserveLst_Org = new DataList<GetPokerReserveLstResult>(_rtn.wLst);
                    //PokerReserveLst = new DataList<GetPokerReserveLstResult>(_rtn.wLst);
                    EReturnPokerReserveLst = new DataList<GetPokerReserveLstResult>(_rtn.wLst.Skip(pageNum * pageSize).Take(pageSize));
                    //  EReturnPokerReserveLst = new DataList<GetPokerReserveLstResult>(EReturnPokerReserveLst.GroupBy(p => new { p.CompCName }).Select(g => g.).ToList());

                    _UcPagerVM.RecordCount = _rtn.wLst.Count();


                    //var _Task_GetPokerReserveLst = Task.Run(() => _repository.GetPokerReserveLstAsync(rt));
                    //await Task.WhenAll(_Task_GetPokerReserveLst);
                    //if (_Task_GetPokerReserveLst.Result.wRecordCount > 0) {

                    //    PokerReserveLst_Org = new DataList<GetPokerReserveLstResult>(_Task_GetPokerReserveLst.Result.wLst);
                    //    PokerReserveLst = new DataList<GetPokerReserveLstResult>(_Task_GetPokerReserveLst.Result.wLst);
                    //    EReturnPokerReserveLst = new DataList<GetPokerReserveLstResult>(_Task_GetPokerReserveLst.Result.wLst.Skip(pageNum * pageSize).Take(pageSize));
                    //    _UcPagerVM.RecordCount = _Task_GetPokerReserveLst.Result.wLst.Count();
                } else {

                    PokerReserveLst_Org = new DataList<GetPokerReserveLstResult>();
                    //PokerReserveLst = new DataList<GetPokerReserveLstResult>();
                    EReturnPokerReserveLst = new DataList<GetPokerReserveLstResult>();

                    _UcPagerVM.RecordCount = 0;
                }

                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }

        private void LoadTableLst() {
            List<Option> _opLst = new List<Option>();
            try {
                GetTableRt _rt = new GetTableRt() {
                    pCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn,
                    pPageSize = 9999,
                    bPageNum = 1
                };
                GetTableRp _rp = _repository.GetTable(_rt);
                if (_rp.msg == "OK") {
                    _opLst.Add(new Option { KeyID = 0, Title = "" });
                    if (_rp.wRecordCount > 0) {
                        foreach (GetTableResult item in _rp.wLst.Where(q => q.wGameRid == 5 && q.wStatus == 'O')) {
                            _opLst.Add(new Option { Key = item.wTableCodeIn.ToString(), Title = item.wTableCName });
                        }

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
                _spvm.UcList4VM.ItemList = _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }
        }

        private async void LoadPokerTranLst() {
            List<Option> _opLst = new List<Option>();
            try {
                GetPokerTranLstRt _rt = new GetPokerTranLstRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = 0,
                    pCurrCode = "",
                    pRecStage = "OPEN",
                    pTableCodeIn = ""
                };
                GetPokerTranLstRp _rp = await _repository.GetPokerTranLstAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst.Add(new Option { KeyID = 0, Title = "" });
                        foreach (GetPokerTranLstResult item in _rp.wLst) {
                            _opLst.Add(new Option { KeyID = item.PokerTranRID, Title = item.RefNo });
                        }

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
                _spvm.UcList1VM.ItemList = _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
            } catch (Exception _ex) {
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        #region Data Binding
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {

                    } else {
                        getPageList();
                    }
                    break;
            }
        }

        void _UcUnderPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {

                    }
                    break;
            }
        }




        #endregion


    }

}
