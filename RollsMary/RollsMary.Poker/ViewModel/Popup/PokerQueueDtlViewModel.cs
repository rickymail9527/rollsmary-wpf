using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerQueueDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm


            base.Cleanup();
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerDtlViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerQueueDtlViewModel(IPokerRepository pRepository) {

            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERQUEUEDTL;
            this.TitleName = Lang.typePOKERQUEUEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        pPokerReserveRid = ParamIn.bRowID;
                        LoadData(true);
                        break;
                    case ActionType.INSERT:
                        IsEditMode = true;
                        PokerReserveData.ReservedCount = 1;
                        PokerReserveData.RecStage = "WAITING";
                        wPokerGameType = "open_area";
                        if (ParamIn.bData != null) {
                            DataList<GetPokerReserveLstResult> __obj = ParamIn.bData as DataList<GetPokerReserveLstResult>;
                            PokerReserveDataLst = __obj;
                        }
                        break;
                }
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, true);
                base.Preload();
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }







        #region private
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.VisAgentCodeText = Visibility.Collapsed;
                    _UcAgentCodeVM.IsShowAgentRemark = false;

                }
                return _UcAgentCodeVM;
            }
        }

        private long _pPokerReserveRid;
        public long pPokerReserveRid {


            get { return _pPokerReserveRid; }
            set {
                Set(() => pPokerReserveRid, ref _pPokerReserveRid, value);
            }
        }


        private GetPokerReserveLstResult __PokerReserveData = new GetPokerReserveLstResult();
        public GetPokerReserveLstResult PokerReserveData {
            get { return __PokerReserveData; }
            set {
                Set(() => PokerReserveData, ref __PokerReserveData, value);

            }
        }

        private DataList<GetPokerReserveLstResult> __PokerReserveDataLst = new DataList<GetPokerReserveLstResult>();
        public DataList<GetPokerReserveLstResult> PokerReserveDataLst {
            get {
                if (__PokerReserveDataLst == null) {
                    __PokerReserveDataLst = new DataList<GetPokerReserveLstResult>();
                }
                return __PokerReserveDataLst;
            }
            set {
                Set(() => PokerReserveDataLst, ref __PokerReserveDataLst, value);

            }
        }

        private bool _IsEditMode;
        public bool IsEditMode {


            get { return _IsEditMode; }
            set {
                Set(() => IsEditMode, ref _IsEditMode, value);
            }
        }

        private DataList<Option> __GameLst = new DataList<Option>();
        public DataList<Option> GameLst {
            get {
                return __GameLst;
            }
            set { Set(() => GameLst, ref __GameLst, value); }
        }

        private string __wPokerGameType;
        public string wPokerGameType {
            get {

                return __wPokerGameType;
            }
            set {
                Set(() => wPokerGameType, ref __wPokerGameType, value);
                if (wPokerGameType == "open_area") {
                    LoadPokerTranLst("open_area");
                } else {
                    LoadPokerTranLst("public");
                }
                RaisePropertyChanged("IsSetToActive");
                RaisePropertyChanged("PokerTranRID");
            }
        }

        private long? __PokerTranRID = 0;
        public long? PokerTranRID {
            get {
                return __PokerTranRID;
            }
            set {
                Set(() => PokerTranRID, ref __PokerTranRID, value);
            }
        }

        private bool __IsSetToActive;
        public bool IsSetToActive {
            get {
                return __IsSetToActive = wPokerGameType != "open_area" ? true : false;
            }
            set {
                Set(() => IsSetToActive, ref __IsSetToActive, value);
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
                    _UcCompanyVM.IsShowComp = true;
                    _UcCompanyVM.IsCompanyAll = true;
                    UcCompanyVM.SelectedCompany.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyVM.VisCompText = System.Windows.Visibility.Collapsed;
                }
                return _UcCompanyVM;
            }
        }


        #endregion


        #region Command


        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn) || string.IsNullOrEmpty(PokerReserveData.RecStage) || string.IsNullOrEmpty(wPokerGameType)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            if (PokerReserveData.ReservedCount <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_QuantityCanNotBeZero);
                return false;
            }

            //if (PokerReserveDataLst != null && ParamIn.bActionType == ActionType.INSERT && PokerReserveDataLst.Where(x => x.AgentCodeIn == UcAgentCodeVM.wAgentCodeIn && x.GameType == wPokerGameType).Any()) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
            //    return false;
            //}
            if (PokerTranRID == 0) {
                ShowMessage(DialogType.Caution, Lang.txtPokerTranRefNoCanNotBeNull);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            Save_Data();


            base.Run_SaveCommand();
        }

        private async void Save_Data() {
            try {
                IsBusy = true;

                SetPokerReserveRt pRt = new SetPokerReserveRt();
                SetPokerReserveRp _rtn = new SetPokerReserveRp();
                List<PokerReserveItem> Item = new List<PokerReserveItem>();

                Item.Add(new PokerReserveItem {
                    PokerReserveRID = PokerReserveData.PokerReserveRID,
                    GameType = wPokerGameType,
                    PokerAgentRollRID = PokerReserveData.PokerAgentRollRID,
                    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    CompNo = _UcCompanyVM.wCompNo,
                    CageCodeIn = _UcCompanyVM.wCageCodeIn,
                    PokerTranRID = (long)PokerTranRID,
                    PokerDate = UcDateVM_PokerDate.wDate,
                    ReservedDT = UcDateVM_ReservedDT.wDateTime,
                    ReservedCount = PokerReserveData.ReservedCount,
                    RecStage = PokerReserveData.RecStage,
                    CrtTimestamp = ParamIn.bActionType == ActionType.EDIT ? PokerReserveData.CrtTimestamp : DateTime.UtcNow.AddHours(8),
                    CrtBy = ParamIn.bActionType == ActionType.EDIT ? PokerReserveData.CrtBy : base.UpdateUserRid,
                    UpdBy = base.UpdateUserRid ?? 0,
                    RecordState = ParamIn.bActionType == ActionType.EDIT ? "U" : "I"
                });
                pRt.pLst = Item.ToArray();

                _rtn = await _repository.SetPokerReserveAsync(pRt);

                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rtn.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }


        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        private async void LoadData(bool search = false) {
            try {
                IsBusy = true;
                if (ParamIn.bActionType == ActionType.EDIT) {
                    IsEditMode = false;
                } else {
                    IsEditMode = true;
                }
                _UcAgentCodeVM.wIsEnabled = IsEditMode;
                _UcCompanyVM.wIsEnabled = IsEditMode;
                UcDateVM_PokerDate.wIsEnabled = IsEditMode;
                UcDateVM_ReservedDT.wIsEnabled = IsEditMode;
                //var _Task_GetPokerReserveLst = Task.Run(() => _repository.GetPokerReserveLstAsync(new GetPokerReserveLstRt { pPokerTranRID = 0, pAgentCodeIn = "", pCompNo = 0, pGameType = "" }));
                //await Task.WhenAll(_Task_GetPokerReserveLst);

                GetPokerReserveLstRp _rtn = new GetPokerReserveLstRp();
                _rtn = await _repository.GetPokerReserveLstAsync(new GetPokerReserveLstRt { pPokerTranRID = 0, pAgentCodeIn = "", pCompNo = 0, pGameType = "" });

                if (_rtn.wRecordCount > 0) {
                    PokerReserveData = _rtn.wLst.Where(x => x.PokerReserveRID == pPokerReserveRid).ToList().FirstOrDefault();
                    PokerTranRID = PokerReserveData.PokerTranRID;
                    wPokerGameType = PokerReserveData.GameType;
                    UcAgentCodeVM.wAgentCodeIn = PokerReserveData.AgentCodeIn;
                    UcDateVM_PokerDate.wDate = PokerReserveData.PokerDate;
                    UcDateVM_ReservedDT.wDate = PokerReserveData.ReservedDT;
                    UcDateVM_ReservedDT.wTime = PokerReserveData.ReservedDT;
                    _UcCompanyVM.wCompNo = PokerReserveData.CompNo;
                }

                //   Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadPokerTranLst(string GameType) {
            // List<Option> _opLst = new List<Option>();
            try {
                GetPokerTranLstRt _rt = new GetPokerTranLstRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = 0,
                    pCurrCode = "",
                    pRecStage = "",
                    pTableCodeIn = ""
                };
                GetPokerTranLstRp _rp = await _repository.GetPokerTranLstAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        DataList<Option> tmpGameLst = new DataList<Option>();
                        tmpGameLst.Add(new Option { KeyID = 0, Title = "" });
                        foreach (GetPokerTranLstResult item in _rp.wLst.Where(x => ((x.RecStage == "PENDING" || x.RecStage == "OPEN") && x.CompNo == _UcCompanyVM.wCompNo) && x.GameType == GameType).ToList()) {
                            tmpGameLst.Add(new Option { KeyID = item.PokerTranRID, Title = "(" + item.StartDT.ToShortDateString() + ")" + "-" + item.RefNo + "-" + item.TableCName });
                        }
                        GameLst.Clear();
                        GameLst = tmpGameLst;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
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

        private UcDateViewModel __UcDateVM_PokerDate = null;
        public UcDateViewModel UcDateVM_PokerDate {
            get {
                if (__UcDateVM_PokerDate == null) {
                    __UcDateVM_PokerDate = new UcDateViewModel();
                    __UcDateVM_PokerDate.IsShowDate = true;
                    __UcDateVM_PokerDate.IsShowTime = false;
                    __UcDateVM_PokerDate.IsShowYear = false;
                    __UcDateVM_PokerDate.IsShowYearMth = false;
                    __UcDateVM_PokerDate.IsShowDateText = false;
                    __UcDateVM_PokerDate.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_PokerDate;
            }
        }



        private UcDateViewModel __UcDateVM_ReservedDT = null;
        public UcDateViewModel UcDateVM_ReservedDT {
            get {
                if (__UcDateVM_ReservedDT == null) {
                    __UcDateVM_ReservedDT = new UcDateViewModel();
                    __UcDateVM_ReservedDT.IsShowDate = true;
                    __UcDateVM_ReservedDT.IsShowTime = true;
                    __UcDateVM_ReservedDT.IsShowYear = false;
                    __UcDateVM_ReservedDT.IsShowYearMth = false;
                    __UcDateVM_ReservedDT.IsShowDateText = false;
                    __UcDateVM_ReservedDT.wDate = DateTime.UtcNow.AddHours(8);
                    __UcDateVM_ReservedDT.wTime = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_ReservedDT;
            }
        }







        #endregion


    }

}
