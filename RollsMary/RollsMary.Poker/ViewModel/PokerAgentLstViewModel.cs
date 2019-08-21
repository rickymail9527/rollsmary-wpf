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
    public class PokerAgentLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerAgentLstViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerAgentLstViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERAGENTLST;
            SetDtlTitleName(Lang.typePOKERAGENTLST_Core);
            ModuleTitle = Lang.typePOKERAGENTLST_Core;
            this.TitleName = Lang.typePOKERAGENTLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        #region private

        private void getPageList() {

            PokerAgentLstByPageFilter = new DataList<GetPokerAgentResult>(PokerAgentLst_Org.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private DataList<GetPokerAgentResult> _PokerAgentLst_Org = new DataList<GetPokerAgentResult>();
        public DataList<GetPokerAgentResult> PokerAgentLst_Org {
            get { return _PokerAgentLst_Org; }
            set {
                Set(() => PokerAgentLst_Org, ref _PokerAgentLst_Org, value);
            }
        }


        private DataList<GetPokerAgentResult> _PokerAgentLstByPageFilter = new DataList<GetPokerAgentResult>();
        public DataList<GetPokerAgentResult> PokerAgentLstByPageFilter {
            get { return _PokerAgentLstByPageFilter; }
            set {
                Set(() => PokerAgentLstByPageFilter, ref _PokerAgentLstByPageFilter, value);
            }
        }

        private GetPokerAgentResult __PokerAgentData = new GetPokerAgentResult();
        public GetPokerAgentResult PokerAgentData {
            get { return __PokerAgentData; }
            set {
                Set(() => PokerAgentData, ref __PokerAgentData, value);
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


                    //AgentCodeIn
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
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
            GetPokerAgentResult GetPokerAgentData = pRecord as GetPokerAgentResult;
            ModelBase _param = new ModelBase() { bData = GetPokerAgentData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERAGENTDTL };
            CreatePage(typeof(PokerAgentDtlView).Module.Name, typeof(PokerAgentDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }



        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POKERAGENTDTL };
            CreatePage(typeof(PokerAgentDtlView).Module.Name, typeof(PokerAgentDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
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


                GetPokerAgentRt _rt = new GetPokerAgentRt() { };
                GetPokerAgentRp _rtn = new GetPokerAgentRp();

                if (search) {
                    _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                }

                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();

                _rtn = await _repository.GetPokerAgentAsync(_rt);

                if (_rtn.msg == "OK") {
                    if (_rtn.wRecordCount > 0) {
                        PokerAgentLst_Org = new DataList<GetPokerAgentResult>(_rtn.wLst);
                        PokerAgentLstByPageFilter = new DataList<GetPokerAgentResult>(_rtn.wLst.Skip(pageNum * pageSize).Take(pageSize));
                        _UcPagerVM.RecordCount = _rtn.wLst.Count();
                    } else {
                        PokerAgentLst_Org = new DataList<GetPokerAgentResult>();
                        PokerAgentLstByPageFilter = new DataList<GetPokerAgentResult>();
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
