using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {

                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {

                UcUnderPagerVM.Cleanup();
            }

            base.Cleanup();


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerDtlViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerDtlViewModel(IPokerRepository pRepository) {

            _repository = pRepository;
            PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERDTL;
            this.TitleName = Lang.typePOKERDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        pPokerTranRid = ParamIn.bRowID;
                        LoadData(true);
                        break;

                }
                base.Preload();
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn == null) {
                pRtn = new ModelBase();
            }



            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYEREND && pRtn.bFlowCd == ViewModelCode.POPUPPOKERPLAYEREND)
                LoadData();

            if (pFunctionCd == ViewModelCode.POKERDTL)
                LoadData();

            if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL)
                LoadData();

            if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCEBETTING)
                LoadData();

            if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCETRAN)
                LoadData();

            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYERDTL)
                LoadData();


            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYERADDCAPITAL)
                LoadData();

            if (pFunctionCd == ViewModelCode.POKERAMTTYPEVIEW)
                LoadData();

            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYEREND)
                LoadData();






            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }







        #region private

        private long pPokerTranRid;

        private long _pPokerInsTranRid;
        public long pPokerInsTranRid {


            get { return _pPokerInsTranRid; }
            set {
                Set(() => pPokerInsTranRid, ref _pPokerInsTranRid, value);
            }
        }


        private DataList<GetPokerTranAgentLstResult> _PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>();
        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst {
            get { return _PokerTranAgentLst; }
            set {
                Set(() => PokerTranAgentLst, ref _PokerTranAgentLst, value);
            }
        }


        //private DataList<GetPokerInsuranceTranResult> _PokerInsuranceTrantLst = new DataList<GetPokerInsuranceTranResult>();
        //public DataList<GetPokerInsuranceTranResult> PokerInsuranceTrantLst {
        //    get { return _PokerInsuranceTrantLst; }
        //    set {
        //        Set(() => PokerInsuranceTrantLst, ref _PokerInsuranceTrantLst, value);

        //    }
        //}

        private DataList<GetPokerSettlementTranResult> _PokerSettlementTranLst = new DataList<GetPokerSettlementTranResult>();
        public DataList<GetPokerSettlementTranResult> PokerSettlementTranLst {
            get { return _PokerSettlementTranLst; }
            set {
                Set(() => PokerSettlementTranLst, ref _PokerSettlementTranLst, value);

            }
        }



        //private async void GetInsRatio(long PokerInsRID) {

        //    try {

        //        PokerInsuranceRatioData = new DataList<GetPokerInsuranceRatioResult>(PokerInsuranceRatioLst.Where(w => w.PokerInsTranRID == PokerInsRID));

        //    } catch (System.Exception) {

        //    } finally {
        //        IsBusy = false;
        //    }
        //}



        private GetPokerTran_ByRowIDResult __orgPokerTranData = new GetPokerTran_ByRowIDResult();
        public GetPokerTran_ByRowIDResult orgPokerTranData {
            get { return __orgPokerTranData; }
            set {
                Set(() => orgPokerTranData, ref __orgPokerTranData, value);

            }
        }




        private GetPokerTran_ByRowIDResult __PokerTranData = new GetPokerTran_ByRowIDResult();
        public GetPokerTran_ByRowIDResult PokerTranData {
            get { return __PokerTranData; }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);

            }
        }

        //private GetPokerInsuranceTranResult __PokerInsuranceData = new GetPokerInsuranceTranResult();
        //public GetPokerInsuranceTranResult PokerInsuranceData {
        //    get { return __PokerInsuranceData; }
        //    set {
        //        Set(() => PokerInsuranceData, ref __PokerInsuranceData, value);

        //        if (PokerInsuranceData != null) {
        //            GetInsRatio(PokerInsuranceData.RowID);
        //        }

        //    }
        //}




        private DataList<GetPokerTranAgentLstResult> _PokerPlayerList = new DataList<GetPokerTranAgentLstResult>();
        public DataList<GetPokerTranAgentLstResult> PokerPlayerList {
            get { return _PokerPlayerList; }
            set {
                Set(() => PokerPlayerList, ref _PokerPlayerList, value);
            }
        }







        //private DataList<GetPokerInsuranceRatioResult> _PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>();
        //public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst {
        //    get { return _PokerInsuranceRatioLst; }
        //    set {
        //        Set(() => PokerInsuranceRatioLst, ref _PokerInsuranceRatioLst, value);
        //    }
        //}


        private DataList<GetPokerInsuranceRatioResult> _PokerInsuranceRatioData = new DataList<GetPokerInsuranceRatioResult>();
        public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioData {
            get { return _PokerInsuranceRatioData; }
            set {
                Set(() => PokerInsuranceRatioData, ref _PokerInsuranceRatioData, value);
            }
        }


        #endregion


        #region uc
        //Search Panel Binding




        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;

                    _UcCompanyVM.IsShowComp = true;

                    _UcCompanyVM.VisCompText = System.Windows.Visibility.Collapsed;
                }
                return _UcCompanyVM;
            }
        }
        private UcCompanyViewModel _UcLocationVM;

        public UcCompanyViewModel UcLocationVM {
            get {
                if (_UcLocationVM == null) {
                    _UcLocationVM = new UcCompanyViewModel();
                    _UcLocationVM.IsShowCage = false;
                    _UcLocationVM.IsShowLocation = true;
                    _UcLocationVM.IsShowComp = false;
                    _UcLocationVM.IsShowCurrCode = false;
                    _UcLocationVM.IsShowAllCompany = false;
                    //      _UcLocationVM.isshow
                    _UcLocationVM.wLocationText = "";

                    _UcLocationVM.VisCompText = System.Windows.Visibility.Collapsed;

                }
                return _UcLocationVM;
            }
        }




        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {

                _spvm = new SearchPanelViewModel(this.FunctionCd);


                return _spvm;

            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();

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


        private ICommand __Call_PokerAgentAddCapitalCommand;
        public ICommand Call_PokerAgentAddCapitalCommand {
            get {
                if (__Call_PokerAgentAddCapitalCommand == null) {
                    __Call_PokerAgentAddCapitalCommand = new RelayCommand<object>((param) => Call_PokerAgentAddCapital(param));
                }
                return __Call_PokerAgentAddCapitalCommand;
            }
        }

        public RelayCommand<object> PopPageCommand { get; private set; }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetPokerTranAgentLstResult GetPokerTranAgentLstData = _pRecord as GetPokerTranAgentLstResult;
            switch (_pPage) {
                case "PopChipAmtPage":
                    CreatePopup(typeof(View.Popup.PokerAmtTypeView), ViewModelCode.POKERAMTTYPEVIEW, new ModelBase() { bData = GetPokerTranAgentLstData, bType = "ChipAmtType" }, true);
                    break;
                case "PopTableChipAmtPage":
                    CreatePopup(typeof(View.Popup.PokerAmtTypeView), ViewModelCode.POKERAMTTYPEVIEW, new ModelBase() { bData = GetPokerTranAgentLstData, bType = "TableChipAmtType" }, true);
                    break;
            }
        }


        private void Call_PokerAgentAddCapital(object pRecord) {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }



        private ICommand __Call_PokerEndCommand
;
        public ICommand Call_PokerEndCommand {
            get {
                if (__Call_PokerEndCommand == null) {
                    __Call_PokerEndCommand = new RelayCommand<object>((param) => Call_PokerEnd(param));
                }
                return __Call_PokerEndCommand;
            }
        }


        private void Call_PokerEnd(object pRecord) {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bFlowCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, false);

        }
        /*     private void Call_PokerGameEnd() {

                 //   GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
                 ModelBase _param = new ModelBase() {
                     bData = PokerTranAgentLst,
                     bActionType = ActionType.EDIT,
                     bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,

                     //     bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                     bRowID = pPokerTranRid
                 };
                 CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, true);
                 }
             */

        private ICommand __Call_PokerGameEndCommand
;
        public ICommand Call_PokerGameEndCommand {
            get {
                if (__Call_PokerGameEndCommand == null) {
                    __Call_PokerGameEndCommand = new RelayCommand<object>((param) => Call_PokerGameEnd());
                }
                return __Call_PokerEndCommand;
            }
        }

        private ICommand __BigBlindChgCommand;
        public ICommand BigBlindChgCommand {
            get {
                if (__BigBlindChgCommand == null) {
                    __BigBlindChgCommand = new RelayCommand(() => UpdateMinCapital());
                }
                return __BigBlindChgCommand;
            }
        }



        private void Call_PokerGameEnd() {

            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bFlowCd = "POPUPPOKERGAMEEND",
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, true);

        }


        private ICommand __Call_PokerAddAgentCommand
;
        public ICommand Call_PokerAddAgentCommand {
            get {
                if (__Call_PokerAddAgentCommand == null) {
                    __Call_PokerAddAgentCommand = new RelayCommand<object>((param) => Call_PokerAddAgent());
                }
                return __Call_PokerAddAgentCommand;
            }
        }

        private void Call_PokerAddAgent() {

            /*
            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND, bRowID = pPokerTranRid
            };


            CreatePopup(typeof(), _param.bFunctionCd, _param, true);*/

        }


        private RelayCommand<object> __Call_PokerInsuranceAddCapitalCommand;

        public RelayCommand<object> Call_PokerInsuranceAddCapitalCommand {
            get {
                if (__Call_PokerInsuranceAddCapitalCommand == null) {
                    __Call_PokerInsuranceAddCapitalCommand = new RelayCommand<object>((param) => Call_PokerInsuranceAddCapital());
                }
                return __Call_PokerInsuranceAddCapitalCommand;
            }
        }



        /*
        private ICommand __Call_PokerInsuranceAddCapitalCommand
    ;
        public ICommand Call_PokerInsuranceAddCapitalCommand {
            get {
                if (__Call_PokerInsuranceAddCapitalCommand == null) {
                    __Call_PokerInsuranceAddCapitalCommand = new RelayCommand<object>((param) => Call_PokerInsuranceAddCapital());
                }
                return __Call_PokerInsuranceAddCapitalCommand;
            }
        }*/

        private void Call_PokerInsuranceAddCapital() {

            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL,
                bRowID = pPokerTranRid
            };
            CreatePopup(typeof(PopupPokerInsuranceAddCapitalView), _param.bFunctionCd, _param, true);

        }




        private ICommand __Call_PokerInsuranceBettingCommand;
        public ICommand Call_PokerInsuranceBettingCommand {
            get {
                if (__Call_PokerInsuranceBettingCommand == null) {
                    __Call_PokerInsuranceBettingCommand = new RelayCommand<object>((param) => Call_PokerInsuranceBetting());
                }
                return __Call_PokerInsuranceBettingCommand;
            }
        }

        private void Call_PokerInsuranceBetting() {


            ModelBase _param = new ModelBase() {
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEBETTING,
                bFlowCd = ViewModelCode.POPUPPOKERINSURANCEBETTING,
                bRowID = pPokerInsTranRid,
                bRowID2 = pPokerTranRid
            };


            CreatePopup(typeof(PopupPokerInsuranceBettingView), _param.bFunctionCd, _param, true);

        }

        private ICommand __Call_PokerInsuranceTranDtlCommand;
        public ICommand Call_PokerInsuranceTranDtlCommand {
            get {
                if (__Call_PokerInsuranceTranDtlCommand == null) {
                    __Call_PokerInsuranceTranDtlCommand = new RelayCommand<object>((param) => Call_PokerInsuranceTranDtl(param));
                }
                return __Call_PokerInsuranceTranDtlCommand;
            }
        }

        private void Call_PokerInsuranceTranDtl(object pRecord) {

            GetPokerInsuranceTranResult GetPokerTranData = pRecord as GetPokerInsuranceTranResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPPOPUPPOKERINSURANCEDTL,
                bRowID = pPokerTranRid,
                bRowID2 = GetPokerTranData.RowID
            };
            CreatePopup(typeof(PopupPokerInsuranceTranDetailView), _param.bFunctionCd, _param, true);

        }


        private void Call_PokerEditInsurance(object pRecord) {

            GetPokerInsuranceTranResult GetPokerTranData = pRecord as GetPokerInsuranceTranResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
                bRowID = pPokerTranRid,
                bRowID2 = GetPokerTranData.RowID
            };
            CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);

        }

        private ICommand __Call_PokerInsuranceSettlementCommand;
        public ICommand Call_PokerInsuranceSettlementCommand {
            get {
                if (__Call_PokerInsuranceSettlementCommand == null) {
                    __Call_PokerInsuranceSettlementCommand = new RelayCommand<object>((param) => Call_PokerInsuranceSettlement());
                }
                return __Call_PokerInsuranceSettlementCommand;
            }
        }

        private void Call_PokerInsuranceSettlement() {


            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid

            };


            CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);

        }



        private ICommand __Call_AddPokerPlayerCommand;
        public ICommand Call_AddPokerPlayerCommand {
            get {
                if (__Call_AddPokerPlayerCommand == null) {
                    __Call_AddPokerPlayerCommand = new RelayCommand<object>((param) => Call_AddPokerPlayer());
                }
                return __Call_AddPokerPlayerCommand;
            }
        }

        private void Call_AddPokerPlayer() {


            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYERDTL,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid,
                bAgentCodeIn = ""
            };


            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }

        private ICommand __Call_EditPokerPlayerCommand;
        public ICommand Call_EditPokerPlayerCommand {
            get {
                if (__Call_EditPokerPlayerCommand == null) {
                    __Call_EditPokerPlayerCommand = new RelayCommand<object>((param) => Call_EditPokerPlayer(param));
                }
                return __Call_EditPokerPlayerCommand;
            }
        }

        private void Call_EditPokerPlayer(Object pRecord) {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYERDTL,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }



        public override bool Before_SaveCommand() {
            if (PokerTranData.RecStage == "FINISHED" && orgPokerTranData.RecStage != "FINISHED") {

                //  Call_PokerGameEnd();
            }

            /*   if (EReturnAgentFollowSetData.GetChange().Count == 0) {
                   ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                   return false;
               }*/
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            Save_Data();


            base.Run_SaveCommand();
        }

        private void UpdateMinCapital() {
            PokerTranData.SmallBlind = PokerTranData.BigBlind / 2;
            PokerTranData.MinCapital = PokerTranData.BigBlind * 100;

        }


        private void Save_Data() {


            try {
                IsBusy = true;
                if (PokerTranData.RecStage == "FINISHED" && orgPokerTranData.RecStage != "FINISHED") {

                    SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
                    SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                    _rt.pPokerTranRID = ParamIn.bRowID;
                    _rt.pActionType = 'F';
                    _rt.pMainCompNo = LoginInfo.wCompNo;
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;


                    _rtn = _repository.SetProcessPokerSettlement(_rt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand(true);

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail);
                    }


                } else {
                    SetPokerTranRt pRt = new SetPokerTranRt();

                    List<setPokerTranItem> Item = new List<setPokerTranItem>();
                    Item.Add(new setPokerTranItem {
                        RowID = PokerTranData.PokerTranRID,
                        PokaiAppRID = PokerTranData.PokaiAppRID,
                        RefNo = PokerTranData.RefNo,
                        GameType = PokerTranData.GameType,
                        CompetitionRID = PokerTranData.CompetitionRID,
                        CageCodeIn = PokerTranData.CageCodeIn,
                        TableRID = PokerTranData.TableRID,
                        CurrCode = PokerTranData.CurrCode,
                        PokerDate = PokerTranData.PokerDate,
                        StartDT = PokerTranData.StartDT,
                        EndDT = PokerTranData.EndDT,
                        BigBlind = PokerTranData.BigBlind,
                        SmallBlind = PokerTranData.SmallBlind,
                        MinCapital = PokerTranData.MinCapital,
                        CompNo = PokerTranData.CompNo,
                        EntryFee = PokerTranData.EntryFee,
                        RecStatus = 'A',
                        RecStage = PokerTranData.RecStage,
                        MinPlayer = PokerTranData.MinPlayer,
                        MaxPlayer = PokerTranData.MaxPlayer,
                        PrivacyJoin = PokerTranData.PrivacyJoin,
                        PrivacyView = PokerTranData.PrivacyView,
                        CrtTimestamp = PokerTranData.CrtTimestamp,
                        UpdDT = PokerTranData.UpdDT,
                        UpdBy = base.UpdateUserRid ?? 0,
                        Remark = PokerTranData.Remark,
                        RecordState = 'U'
                    });

                    pRt.pCompNo = LoginInfo.wCompNo;
                    pRt.pLst = Item.ToArray();

                    _repository.SetPokerTranAsync(pRt);
                }

                Run_CloseCommand(PopupResultType.Success);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void EditData(object pRecord) {
            //   GetPokerTranLstResult GetPokerTranLstData = pRecord as GetPokerTranLstResult;
            //    ModelBase _param = new ModelBase() { bData = GetPokerTranLstData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERDTL, bRowID = GetPokerTranLstData.PokerTranRID };

            //   CreatePage(typeof(PokerDtlView).Module.Name, typeof(PokerDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }



        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }

            LoadData(true);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            // SearchStr = _spvm.GetSearchStr();


            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //  SearchStr_Org = _spvm.GetSearchStr();
            LoadData(true);

            //    _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        private async void LoadData(bool search = false) {
            try {
                IsBusy = true;

                //var _Task_GetPokerInsuranceTran = Task.Run(() => _repository.GetPokerInsuranceTran(new GetPokerInsuranceTranRt { pPokerTranRID = pPokerTranRid }));
                var _Task_GetPokerTranAgentLst = Task.Run(() => _repository.GetPokerTranAgentLstAsync(new GetPokerTranAgentLstRt { pPokerTranRID = pPokerTranRid }));
                var _Task_GetPokerTran_ByRowID = Task.Run(() => _repository.GetPokerTran_ByRowIDAsync(new GetPokerTran_ByRowIDRt { pPokerTranRID = pPokerTranRid }));
                var _Task_GetPokerTranorg_ByRowID = Task.Run(() => _repository.GetPokerTran_ByRowIDAsync(new GetPokerTran_ByRowIDRt { pPokerTranRID = pPokerTranRid }));
                var _Task_GetPokerSettlementTran = Task.Run(() => _repository.GetPokerSettlementTranAsync(new GetPokerSettlementTranRt { pPokerTranRID = pPokerTranRid }));

                // var _Task_GetPokerInsuranceRatio = Task.Run(() => _repository.GetPokerInsuranceRatio(new GetPokerInsuranceRatioRt { pPokerTranRID = pPokerTranRid, pStatus = "" }));
                // await Task.WhenAll(_Task_GetPokerInsuranceTran, _Task_GetPokerTranAgentLst, _Task_GetPokerInsuranceRatio, _Task_GetPokerTran_ByRowID, _Task_GetPokerSettlementTran, _Task_GetPokerTranorg_ByRowID);
                await Task.WhenAll(_Task_GetPokerTranAgentLst, _Task_GetPokerTran_ByRowID, _Task_GetPokerSettlementTran, _Task_GetPokerTranorg_ByRowID);


                if (search = true) {

                    orgPokerTranData = _Task_GetPokerTranorg_ByRowID.Result.wLst.FirstOrDefault();

                }
                PokerTranData = _Task_GetPokerTran_ByRowID.Result.wLst.FirstOrDefault();


                UcDateVM_In.wDate = PokerTranData.StartDT;
                UcDateVM_In.wTime = PokerTranData.StartDT;

                UcDateVM_Out.wDate = PokerTranData.EndDT;
                UcDateVM_Out.wTime = PokerTranData.EndDT;
                PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_Task_GetPokerTranAgentLst.Result.wLst);
                //PokerInsuranceTrantLst = new DataList<GetPokerInsuranceTranResult>(_Task_GetPokerInsuranceTran.Result.wLst.OrderBy(w => w.SeqNo));





                if (_Task_GetPokerSettlementTran.Result.wLst != null) {

                    PokerSettlementTranLst = new DataList<GetPokerSettlementTranResult>(_Task_GetPokerSettlementTran.Result.wLst);
                } else {

                    PokerSettlementTranLst = new DataList<GetPokerSettlementTranResult>();
                }



                //if (_Task_GetPokerInsuranceRatio.Result.wLst.Count() > 0) {
                //    PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>(_Task_GetPokerInsuranceRatio.Result.wLst);
                //} else {

                //    PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>();
                //}

                //if (_PokerInsuranceTrantLst.Where(x => x.RecStatus == 'A').Count() > 0) {
                //    _pPokerInsTranRid = _PokerInsuranceTrantLst.Where(x => x.RecStatus == 'A').FirstOrDefault().RowID;

                //} else {
                //    _pPokerInsTranRid = 0;
                //}



                _UcCompanyVM.wCompNo = PokerTranData.CompNo;
                _UcLocationVM.wCompNo = PokerTranData.CompNo;

                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void SaveData() {
            try {
                IsBusy = true;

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
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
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



        private UcDateViewModel __UcDateVM_In = null;
        public UcDateViewModel UcDateVM_In {
            get {
                if (__UcDateVM_In == null) {
                    __UcDateVM_In = new UcDateViewModel();
                    __UcDateVM_In.IsShowDate = true;
                    __UcDateVM_In.IsShowTime = true;
                    __UcDateVM_In.IsShowYear = false;
                    __UcDateVM_In.IsShowYearMth = false;
                    __UcDateVM_In.IsShowDateText = false;
                    __UcDateVM_In.wDate = LoginInfo.wPlaceDate;
                }
                return __UcDateVM_In;
            }
        }



        private UcDateViewModel __UcDateVM_Out = null;
        public UcDateViewModel UcDateVM_Out {
            get {
                if (__UcDateVM_Out == null) {
                    __UcDateVM_Out = new UcDateViewModel();
                    __UcDateVM_Out.IsShowDate = true;
                    __UcDateVM_Out.IsShowTime = true;
                    __UcDateVM_Out.IsShowYear = false;
                    __UcDateVM_Out.IsShowYearMth = false;
                    __UcDateVM_Out.IsShowDateText = false;
                    __UcDateVM_Out.wDate = LoginInfo.wPlaceDate;
                }
                return __UcDateVM_Out;
            }
        }





        #endregion


    }

}
