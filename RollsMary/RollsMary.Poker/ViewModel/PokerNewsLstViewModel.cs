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
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerNewsLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {

                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {

                UcUnderPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerNewsLstViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerNewsLstViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERNEWSLST;
            SetDtlTitleName(Lang.typePOKERLST_Core);
            ModuleTitle = Lang.typePOKERLST_Core;
            this.TitleName = Lang.typePOKERLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        #region private

        private void getPageList() {

            PokerNewsLstByPageFilter = new DataList<GetPokerNewsResult>(PokerNewsLst_Org.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private DataList<GetPokerNewsResult> _PokerNewsLst_Org = new DataList<GetPokerNewsResult>();
        public DataList<GetPokerNewsResult> PokerNewsLst_Org {
            get { return _PokerNewsLst_Org; }
            set {
                Set(() => PokerNewsLst_Org, ref _PokerNewsLst_Org, value);
            }
        }


        private DataList<GetPokerNewsResult> _PokerNewsLstByPageFilter = new DataList<GetPokerNewsResult>();
        public DataList<GetPokerNewsResult> PokerNewsLstByPageFilter {
            get { return _PokerNewsLstByPageFilter; }
            set {
                Set(() => PokerNewsLstByPageFilter, ref _PokerNewsLstByPageFilter, value);
            }
        }

        private GetPokerNewsResult __PokerNewsData = new GetPokerNewsResult();
        public GetPokerNewsResult PokerNewsData {
            get { return __PokerNewsData; }
            set {
                Set(() => PokerNewsData, ref __PokerNewsData, value);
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


                    //消息日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.txtPokerNewsDT,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                    //消息狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerNewsStageOptLst.Options_all,
                        pUcList_ItemListName = Lang.txtStatus
                    });
                    _spvm.UcList1VM.SelectedValue = "A";

                    //消息權限
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerNewsRoleStageOptLst.Options_all,
                        pUcList_ItemListName = Lang.txtRole
                    });
                    _spvm.UcList2VM.SelectedValue = "PUBLIC";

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
        #endregion


        #region Command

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
            GetPokerNewsResult GetPokerNewsData = pRecord as GetPokerNewsResult;
            ModelBase _param = new ModelBase() { bData = GetPokerNewsData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERNEWSDTL };
            CreatePage(typeof(PokerNewsDtlView).Module.Name, typeof(PokerNewsDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }



        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POKERNEWSDTL };
            CreatePage(typeof(PokerNewsDtlView).Module.Name, typeof(PokerNewsDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            base.Run_AddCommand();
        }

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
            LoadData(true);

            base.Run_SearchCommand();
        }

        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;


                GetPokerNewsRt _rt = new GetPokerNewsRt() { };
                GetPokerNewsRp _rtn = new GetPokerNewsRp();

                if (search) {

                    _rt.pPokerNewsRID = 0;
                    _rt.pPokerTranRID = 0;
                }

                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();

                _rtn = await _repository.GetPokerNewsAsync(_rt);

                if (_rtn.msg == "OK") {
                    if (_rtn.wRecordCount > 0) {
                        PokerNewsLst_Org = new DataList<GetPokerNewsResult>(_rtn.wLst);
                        PokerNewsLstByPageFilter = new DataList<GetPokerNewsResult>(_rtn.wLst.Skip(pageNum * pageSize).Take(pageSize));
                        _UcPagerVM.RecordCount = _rtn.wLst.Count();
                    } else {
                        PokerNewsLst_Org = new DataList<GetPokerNewsResult>();
                        PokerNewsLstByPageFilter = new DataList<GetPokerNewsResult>();
                        _UcPagerVM.RecordCount = 0;

                    }

                    UcPagerVM.PageNum = 1;
                    Set_CommandEnable(CommandLst.SaveCommand, true, false);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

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
