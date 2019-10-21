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
                    _UcAgentCodeVM.isUseCardCode = true;
                    _UcAgentCodeVM.VisAgentCodeText = Visibility.Collapsed;
                    _UcAgentCodeVM.IsShowAgentRemark = false;
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;

                }
                return _UcAgentCodeVM;
            }
        }


        private void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn" && ParamIn.bActionType == ActionType.INSERT) {
                UcAgentViewModel avm = sender as UcAgentViewModel;
                if (!string.IsNullOrEmpty(avm.wAgentCodeIn) && PokerReserveDataLst.Where(q => q.AgentCodeIn == avm.wAgentCodeIn).FirstOrDefault() != null) {
                    PokerReserveData.PokerNickName = PokerReserveDataLst.Where(q => q.AgentCodeIn == avm.wAgentCodeIn).FirstOrDefault().PokerNickName;

                } else {
                    PokerReserveData.PokerNickName = "";
                }
            }
        }

        private long _pPokerReserveRid;
        public long pPokerReserveRid {


            get { return _pPokerReserveRid; }
            set {
                Set(() => pPokerReserveRid, ref _pPokerReserveRid, value);
            }
        }

        private string _PokerDate;
        public string PokerDate {


            get { return _PokerDate; }
            set {
                Set(() => PokerDate, ref _PokerDate, value);
                if (wPokerGameType == "public") {
                    DataList<Option> tmpPokerRefNoLst = new DataList<Option>();
                    tmpPokerRefNoLst.Add(new Option { KeyID = 0, Title = "" });
                    if (!string.IsNullOrEmpty(PokerDate)) {
                        foreach (GetPokerTranLstResult item in PokerTranLst.Where(x => ((x.CageCodeIn == CageCodeIn)) && x.GameType == wPokerGameType && x.PokerDate == DateTime.Parse(PokerDate)).ToList()) {
                            tmpPokerRefNoLst.Add(new Option {
                                KeyID = item.PokerTranRID, Title = item.RefNo
                            });
                        }
                        PokerRefNoLst.Clear();
                        PokerRefNoLst = tmpPokerRefNoLst;
                    }
                }
            }
        }

        private string _PokerRefNo;
        public string PokerRefNo {


            get { return _PokerRefNo; }
            set {
                Set(() => PokerRefNo, ref _PokerRefNo, value);
            }
        }

        private string _CageCodeIn;
        public string CageCodeIn {


            get { return _CageCodeIn; }
            set {
                Set(() => CageCodeIn, ref _CageCodeIn, value);


                DataList<Option> tmpPokerDateLst = new DataList<Option>();
                tmpPokerDateLst.Add(new Option { Key = "", Title = "" });
                foreach (GetPokerTranLstResult item in PokerTranLst.Where(x => ((x.CageCodeIn == CageCodeIn)) && x.GameType == wPokerGameType).ToList()) {
                    tmpPokerDateLst.Add(new Option {
                        Key = item.PokerDate.ToShortDateString(), Title = item.PokerDate.ToShortDateString()
                    });
                }
                PokerDateLst.Clear();
                PokerDateLst = new DataList<Option>(tmpPokerDateLst.Distinct());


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

        private DataList<GetPokerTranLstResult> __PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return __PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref __PokerTranLst, value);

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
            set {
                Set(() => GameLst, ref __GameLst, value);
                DataList<Option> tmpPokerDateLst = new DataList<Option>();
                tmpPokerDateLst.Add(new Option { Key = "", Title = "" });
                foreach (GetPokerTranLstResult item in PokerTranLst.Where(x => ((x.CageCodeIn == PokerReserveData.CageCodeIn)) && x.GameType == PokerReserveData.GameType).ToList()) {
                    tmpPokerDateLst.Add(new Option {
                        Key = item.PokerDate.ToShortDateString(), Title = item.PokerDate.ToShortDateString()
                    });
                }
                PokerDateLst.Clear();
                PokerDateLst = new DataList<Option>(tmpPokerDateLst.Distinct());
            }
        }

        private DataList<Option> __PokerDateLst = new DataList<Option>();
        public DataList<Option> PokerDateLst {
            get {
                return __PokerDateLst;
            }
            set { Set(() => PokerDateLst, ref __PokerDateLst, value); }
        }

        private DataList<Option> __PokerRefNoLst = new DataList<Option>();
        public DataList<Option> PokerRefNoLst {
            get {
                return __PokerRefNoLst;
            }
            set { Set(() => PokerRefNoLst, ref __PokerRefNoLst, value); }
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
                    VisPublic = Visibility.Collapsed;
                } else {
                    LoadPokerTranLst("public");
                    VisPublic = Visibility.Visible;
                }
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PokerDate = "";
                    PokerTranRID = 0;
                }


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

        private Visibility _VisPublic;
        public Visibility VisPublic {


            get { return _VisPublic; }
            set {
                Set(() => VisPublic, ref _VisPublic, value);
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

            if (wPokerGameType == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            if (PokerDate == "") {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            //if (PokerDate == "") {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}

            //if (PokerReserveData.PokerNickName == "") {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}

            //if (wPokerGameType == "open_area") {
            //    PokerTranRID = PokerTranLst.Where(q => q.CageCodeIn == CageCodeIn && q.PokerDate == DateTime.Parse(PokerDate) && q.GameType == "open_area").FirstOrDefault().PokerTranRID;
            //}

            if (PokerReserveDataLst != null && ParamIn.bActionType == ActionType.INSERT && PokerReserveDataLst.Where(x => x.AgentCodeIn == UcAgentCodeVM.wAgentCodeIn && x.PokerTranRID == PokerTranRID).Any()) {
                ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                return false;
            }


            //if (PokerTranRID == 0) {
            //    ShowMessage(DialogType.Caution, Lang.txtPokerTranRefNoCanNotBeNull);
            //    return false;
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            Save_Data();


            base.Run_SaveCommand();
        }

        private async void Save_Data() {
            try {
                IsBusy = true;

                SetPokerReserveWithPokerNickNameRt pRt = new SetPokerReserveWithPokerNickNameRt();
                SetPokerReserveWithPokerNickNameRp _rtn = new SetPokerReserveWithPokerNickNameRp();
                List<PokerReserveItem> Item = new List<PokerReserveItem>();


                Item.Add(new PokerReserveItem {
                    PokerReserveRID = PokerReserveData.PokerReserveRID,
                    GameType = wPokerGameType,
                    PokerAgentRollRID = PokerReserveData.PokerAgentRollRID,
                    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    CompNo = _UcCompanyVM.wCompNo,
                    CageCodeIn = _UcCompanyVM.wCageCodeIn,
                    PokerTranRID = (long)PokerTranRID,
                    PokerDate = DateTime.Parse(PokerDate),
                    ReservedDT = UcDateVM_ReservedDT.wDateTime,
                    ReservedCount = PokerReserveData.ReservedCount,
                    RecStage = PokerReserveData.RecStage,
                    CrtTimestamp = ParamIn.bActionType == ActionType.EDIT ? PokerReserveData.CrtTimestamp : DateTime.UtcNow.AddHours(8),
                    CrtBy = ParamIn.bActionType == ActionType.EDIT ? PokerReserveData.CrtBy : base.UpdateUserRid,
                    UpdBy = base.UpdateUserRid ?? 0,
                    RecordState = ParamIn.bActionType == ActionType.EDIT ? "U" : "I",
                    IsInsertInvite = (PokerReserveData.RecStage == "INVITE" && ParamIn.bActionType == ActionType.INSERT) ? "Y" : "N"
                });
                pRt.pLst = Item.ToArray();
                pRt.PokerNickName = PokerReserveData.PokerNickName;
                pRt.PokerAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;

                _rtn = await _repository.SetPokerReserveWithPokerNickNameAsync(pRt);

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
                    wPokerGameType = PokerReserveData.GameType;
                    CageCodeIn = PokerReserveData.CageCodeIn;
                    UcAgentCodeVM.wAgentCodeIn = PokerReserveData.AgentCodeIn;

                    PokerDate = PokerReserveData.PokerDate.ToShortDateString();
                    PokerTranRID = PokerReserveData.PokerTranRID;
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

        private void LoadPokerTranLst(string GameType) {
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
                GetPokerTranLstRp _rp = _repository.GetPokerTranLst(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        PokerTranLst = new DataList<GetPokerTranLstResult>(_rp.wLst);
                        DataList<Option> tmpGameLst = new DataList<Option>();
                        tmpGameLst.Add(new Option { Key = "", Title = "" });
                        if (ParamIn.bActionType == ActionType.INSERT) {
                            foreach (GetPokerTranLstResult item in _rp.wLst.Where(x => (x.RecStage == "OPEN" || x.RecStage == "PENDING"))) {
                                tmpGameLst.Add(new Option { Key = item.CageCodeIn, Title = item.TableCName });
                            }
                        } else {
                            foreach (GetPokerTranLstResult item in _rp.wLst.ToList()) {
                                tmpGameLst.Add(new Option { Key = item.CageCodeIn, Title = item.TableCName });
                            }
                        }
                        GameLst.Clear();
                        GameLst = new DataList<Option>(tmpGameLst.GroupBy(a => new { a.Key, a.Title }).Select(
                            g => new Option() {
                                Key = g.Key.Key,
                                Title = g.Key.Title,
                            }
                            ).ToList());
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
