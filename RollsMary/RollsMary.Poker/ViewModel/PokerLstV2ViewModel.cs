using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows.Input;
namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerLstV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();
            _UcCompanyVM.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerLstV2ViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerLstV2ViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
            SearchCommand = new RelayCommand(OnSearch);
        }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERLSTV2;
            SetDtlTitleName(Lang.typePOKERLST_Core);
            ModuleTitle = Lang.typePOKERLST_Core;
            this.TitleName = Lang.typePOKERLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            // Run_Base_Command(CommandLst.SearchCommand);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
            //LoadData(true);
        }


        #region private


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData(true);
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private DataList<GetPokerTranLstResult> _PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return _PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref _PokerTranLst, value);
            }
        }

        private DataList<GetPokerTranAgentLstResult> _allPokerTranPlayerList = new DataList<GetPokerTranAgentLstResult>();
        public DataList<GetPokerTranAgentLstResult> allPokerTranPlayerList {
            get { return _allPokerTranPlayerList; }
            set {
                Set(() => allPokerTranPlayerList, ref _allPokerTranPlayerList, value);
            }
        }

        private DataList<GetPokerTranAgentLstResult> _PokerTranPlayerListByFilter = new DataList<GetPokerTranAgentLstResult>();
        public DataList<GetPokerTranAgentLstResult> PokerTranPlayerListByFilter {
            get { return _PokerTranPlayerListByFilter; }
            set {
                Set(() => PokerTranPlayerListByFilter, ref _PokerTranPlayerListByFilter, value);
            }
        }



        private GetPokerTranAgentLstResult _SelectedPokerTranPlayerList = new GetPokerTranAgentLstResult();
        public GetPokerTranAgentLstResult SelectedPokerTranPlayerList {
            get { return _SelectedPokerTranPlayerList; }
            set {
                Set(() => SelectedPokerTranPlayerList, ref _SelectedPokerTranPlayerList, value);
            }
        }



        private DataList<GetPokerTranAgentLstbyFilterResult> _PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
        public DataList<GetPokerTranAgentLstbyFilterResult> PokerPlayerList {
            get { return _PokerPlayerList; }
            set {
                Set(() => PokerPlayerList, ref _PokerPlayerList, value);
            }
        }
        #endregion


        #region uc
        //Search Panel Binding
        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = UcCompanyVM.IsShowCurrCode = UcCompanyVM.IsShowLocation = false;
                    UcCompanyVM.IsShowDropDownComp = true;
                    UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateViewModel _UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowDate = true;
                }
                return _UcDateVM;
            }
        }

        #endregion


        #region Command
        public RelayCommand SearchCommand { get; private set; }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _AddNewPokerPlayerCommand;
        public ICommand AddNewPokerPlayerCommand {
            get {
                if (_AddNewPokerPlayerCommand == null) {
                    _AddNewPokerPlayerCommand = new RelayCommand<object>((param) => AddNewPokerPlayer());
                }
                return _AddNewPokerPlayerCommand;
            }
        }


        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => PopPage(param));
                }
                return _PopPageCommand;
            }
        }

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }

        private void AddNewPokerPlayer() {


            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POKERDTLV2 };
            Check_ActionCodeProcess("INSERT", _param, ViewModelCode.POKERDTLV2);


        }

        private void OnSearch() {

            ActionType _at = ActionType.SEARCH;

            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH") {
                PokerTranPlayerListByFilter = new DataList<GetPokerTranAgentLstResult>(allPokerTranPlayerList.Where(q => q.CompNo == UcCompanyVM.wCompNo).ToList());
            } else if (pActionType == "EDIT") {
                CreatePage(typeof(PokerDtlV2View).Module.Name, typeof(PokerDtlV2View).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            } else if (pActionType == "INSERT") {
                CreatePage(typeof(PokerDtlV2View).Module.Name, typeof(PokerDtlV2View).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            }

        }


        private void EditData(object pRecord) {
            GetPokerTranAgentLstResult GetPokerTranAgentData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() { bData = GetPokerTranAgentData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERDTLV2, bRowID = GetPokerTranAgentData.PokerTranRID ?? 0 };
            Check_ActionCodeProcess("EDIT", _param, ViewModelCode.POKERDTLV2);
        }

        private void PopPage(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetPokerTranAgentLstResult GetPokerTranAgentLstData = _pRecord as GetPokerTranAgentLstResult;
            switch (_pPage) {
                case "ViewPokerTranDtl":
                    ModelBase _param = new ModelBase() { bData = GetPokerTranAgentLstData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERDTL, bRowID = GetPokerTranAgentLstData.PokerTranRID ?? 0 };

                    CreatePage(typeof(PokerDtlView).Module.Name, typeof(PokerDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
                    break;

            }
        }


        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_SearchCommand() {
            LoadData(true);
            base.Run_SearchCommand();
        }

        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                GetPokerTranAgentLstRt AgentLstRt = new GetPokerTranAgentLstRt() { };
                AgentLstRt.pPokerTranRID = 0;

                GetPokerTranAgentLstRp GetPokerTranAgentLst = await _repository.GetPokerTranAgentLstAsync(AgentLstRt);
                if (GetPokerTranAgentLst.wRecordCount > 0) {
                    allPokerTranPlayerList = new DataList<GetPokerTranAgentLstResult>(GetPokerTranAgentLst.wLst);

                } else {
                    allPokerTranPlayerList = new DataList<GetPokerTranAgentLstResult>();
                }
                if (search) {
                    PokerTranPlayerListByFilter = new DataList<GetPokerTranAgentLstResult>(allPokerTranPlayerList.Where(q => q.CompNo == UcCompanyVM.wCompNo));
                }

                Set_CommandEnable(CommandLst.SaveCommand, true, false);
                Set_CommandEnable(CommandLst.SearchCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }


        #endregion

        #region Data Binding
        #endregion


    }

}
