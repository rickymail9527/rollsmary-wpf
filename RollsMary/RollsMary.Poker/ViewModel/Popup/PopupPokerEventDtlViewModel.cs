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
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PopupPokerEventDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm


            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerEventDtlViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PopupPokerEventDtlViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {



            FunctionCd = ViewModelCode.POKEREVENTDTL;
            SetDtlTitleName(Lang.txtEditPokerEvent);
            ModuleTitle = Lang.txtEditPokerEvent;
            this.TitleName = Lang.txtEditPokerEvent;
            base.Set_ViewModel();
        }
        public override void Preload() {
            LoadTableLst();
            if (ParamIn != null && ParamIn.bType == "AddToNewEvent") {
                IsChangeDate = true;
                GetPokerBetLimitSetByRowIDRt _rt = new GetPokerBetLimitSetByRowIDRt() { pPokerBetLimitRID = ParamIn.bRowID };
                GetPokerBetLimitSetByRowIDRp _rp = _repository.GetPokerBetLimitSetByRowID(_rt);
                GetPokerBetLimitSetByRowIDResult _rtn = _rp.wLst.FirstOrDefault();
                PokerTranData = new GetPokerTranLstResult() {
                    PokaiAppRID = "",
                    GameType = "public",
                    CompetitionRID = "",
                    CageCodeIn = _rtn.CageCodeIn,
                    TableRID = 0,
                    CurrCode = _rtn.CurrCode,
                    PokerDate = DateTime.UtcNow.AddHours(8),
                    StartDT = DateTime.UtcNow.AddHours(8),
                    EndDT = null,
                    BigBlind = _rtn.BigBlind,
                    SmallBlind = _rtn.SmallBlind,
                    MinCapital = _rtn.MinCapital,
                    EntryFee = 0,
                    RecStage = "PENDING",
                    MinPlayer = 0,
                    MaxPlayer = 0,
                    PrivacyJoin = "",
                    PrivacyView = "",
                    CrtTimestamp = DateTime.UtcNow.AddHours(8),
                    UpdDT = DateTime.UtcNow.AddHours(8)
                };
                if (ParamIn.bData != null) {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>(ParamIn.bData as List<GetPokerTranAgentLstWithProvisionalbyFilterResult>);
                }


            }

            if (ParamIn != null && ParamIn.bType == "AddToExistedEvent") {
                IsChangeDate = true;
                PokerTranData = new GetPokerTranLstResult() {
                };
                if (ParamIn.bData != null) {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>(ParamIn.bData as List<GetPokerTranAgentLstWithProvisionalbyFilterResult>);
                }


            }

            if (ParamIn != null && ParamIn.bType == "ChangeDate") {
                IsChangeDate = false;
                UcCompanyVM.wIsEnabled = false;
                UcLocationVM.wIsEnabled = false;
                UcDateVM_Out.wIsEnabled = false;
                UcDateVM_Out.wDate = null;
                if (ParamIn.bData != null) {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>(ParamIn.bData as List<GetPokerTranAgentLstWithProvisionalbyFilterResult>);
                }


            }
            base.Preload();
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn == null) {
                pRtn = new ModelBase();
            }

            if (pFunctionCd == ViewModelCode.POPUPPOKERTRAN) {

                if (pRtn != null) {
                    if (pRtn.bData != null) {
                        PokerTranData = pRtn.bData as GetPokerTranLstResult;
                        UcCompanyVM.SelectedCompany.wCompNo = PokerTranData.CompNo;
                        UcLocationVM.SelectedLocation.wLocation = PokerTranData.Location;
                        UcDateVM_In.wDate = PokerTranData.StartDT;
                        UcDateVM_In.wTime = PokerTranData.StartDT;
                        UcDateVM_Out.wDate = PokerTranData.EndDT;
                        UcDateVM_Out.wTime = PokerTranData.EndDT;
                    }
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }



        #region private
        //  private List<Option> RoomLst = new List<Option>();
        private List<Option> TableLst = new List<Option>();



        private DataList<GetPokerTranLstResult> _PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return _PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref _PokerTranLst, value);
            }
        }

        private GetPokerTranLstResult __PokerTranData = new GetPokerTranLstResult();
        public GetPokerTranLstResult PokerTranData {
            get {
                if (__PokerTranData == null) {
                    __PokerTranData = new GetPokerTranLstResult();
                }

                return __PokerTranData;
            }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);
            }
        }

        private DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> _PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>();
        public DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> PokerPlayerList {
            get { return _PokerPlayerList; }
            set {
                Set(() => PokerPlayerList, ref _PokerPlayerList, value);
            }
        }

        private DataList<Option> __GameLst = new DataList<Option>();
        public DataList<Option> GameLst {
            get {
                return __GameLst;
            }
            set {
                Set(() => GameLst, ref __GameLst, value);
            }
        }

        private bool __IsChangeDate = false;
        public bool IsChangeDate {
            get {
                return __IsChangeDate;
            }
            set {
                Set(() => IsChangeDate, ref __IsChangeDate, value);
            }
        }


        #endregion

        #region uc
        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();

                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.PropertyChanged += UcCompany_PropertyChanged;
                    //_UcCompanyVM.IsShowAllCompany = true;

                    _UcCompanyVM.IsShowComp = true;

                    _UcCompanyVM.VisCompText = System.Windows.Visibility.Collapsed;
                }
                return _UcCompanyVM;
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
                    _UcLocationVM.IsShowDropDownComp = false;
                    _UcLocationVM.wLocationText = "";

                    _UcLocationVM.VisCompText = System.Windows.Visibility.Collapsed;
                    _UcLocationVM.PropertyChanged += _UcLocationVM_PropertyChanged;

                }
                return _UcLocationVM;
            }
        }

        private void _UcLocationVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            _UcCompanyVM.SelectedLocation = _UcLocationVM.SelectedLocation;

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

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }


        private ICommand _GetPokerTranCommand;
        public ICommand GetPokerTranCommand {
            get {
                if (_GetPokerTranCommand == null) {
                    _GetPokerTranCommand = new RelayCommand<object>((param) => GetPokerTran());
                }
                return _GetPokerTranCommand;
            }
        }






        private void GetPokerTran() {
            ModelBase _param = new ModelBase() { bCompNo = UcCompanyVM.SelectedCompany.wCompNo, bFunctionCd = ViewModelCode.POPUPPOKERTRAN };
            CreatePopup(typeof(PopupPokerTranView).Module.Name, typeof(PopupPokerTranView).FullName, _param.bFunctionCd, _param);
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

        public override void Run_SearchCommand() {
            LoadData(true);

            base.Run_SearchCommand();
        }






        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {

                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }

        private async void LoadTableLst() {
            List<Option> _opLst = new List<Option>();
            try {
                GetTableRt _rt = new GetTableRt() {
                    pCompNo = UcCompanyVM.SelectedCompany.wCompNo,
                    pCageCodeIn = UcCompanyVM.SelectedCompany.wCageCodeIn,
                    pPageSize = 9999,
                    bPageNum = 1
                };

                GetTableRp _rp = await _repository.GetTableAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      KeyID = o.RowID,
                                      Title = "(Room " + o.wRoomCName + ") " + o.wTableCName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = null, Title = Lang.All });
                    }
                    GameLst.Clear();
                    GameLst = new DataList<Option>(_opLst.ToList());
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
                if (ParamIn.bType == "AddToExistedEvent") {
                    SetProcessPokerAddCapitalRequestRp PokeraddCapitalRp = new SetProcessPokerAddCapitalRequestRp();
                    SetProcessPokerAddCapitalRequestRt pRt = new SetProcessPokerAddCapitalRequestRt();
                    List<PokerAddCapitalItem> Item = new List<PokerAddCapitalItem>();

                    foreach (GetPokerTranAgentLstWithProvisionalbyFilterResult item in PokerPlayerList) {

                        Item.Add(new PokerAddCapitalItem {
                            RowID = 0,
                            PokerTranRID = PokerTranData.PokerTranRID,
                            PokaiAppRID = "",
                            AgentCodeIn = item.AgentCodeIn,
                            PokerAgentRollRID = 0,
                            RecStage = "ACTIVE",
                            CapitalType = "FUND_IN",
                            CapitalAmt = 0,
                            CapitalMAmt = 0,
                            CapitalCashAmt = 0,
                            ChipAmt = 0,
                            CompCommRate = 0,
                            AgentCommRate = 0,
                            UpdBy = base.UpdateUserRid ?? 0,
                            UUID = "",
                            HasIVR = "",
                            IVRPWD = "",
                        });
                    }

                    pRt.MainCompNo = LoginInfo.wCompNo;
                    pRt.PokerAddCapitalList = Item.ToArray();

                    PokeraddCapitalRp = await _repository.SetProcessPokerAddCapitalRequestAsync(pRt);


                    if (PokeraddCapitalRp.msg == "OK") {
                        SetPokerProvisionalAgentRt _rt = new SetPokerProvisionalAgentRt();
                        SetPokerProvisionalAgentRp _rp = new SetPokerProvisionalAgentRp();
                        List<GetPokerProvisionalAgentResult> _tmpAgentLst = new List<GetPokerProvisionalAgentResult>();
                        foreach (GetPokerTranAgentLstWithProvisionalbyFilterResult item in PokerPlayerList) {
                            _tmpAgentLst.Add(new GetPokerProvisionalAgentResult {
                                RowID = item.PokerProvisionalAgentRID,
                                UpdBy = base.UpdateUserRid ?? 0,
                                UpdDT = DateTime.UtcNow.AddHours(8),
                                RecordState = "D"
                            });
                        }
                        _rt.pLst = _tmpAgentLst.ToArray();

                        _rp = await _repository.SetPokerProvisionalAgentAsync(_rt);
                        if (_rp.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgCautionHeader + " - " + PokeraddCapitalRp.msg);
                    }
                } else if (ParamIn.bType == "AddToNewEvent") {

                    SetProcessPokerTranRp __rp = new SetProcessPokerTranRp();
                    SetProcessPokerTranRt _pRt = new SetProcessPokerTranRt();


                    List<SetProcessPokerTranPokerItem> __PokerTranItem = new List<SetProcessPokerTranPokerItem>();
                    List<SetProcessPokerTranPlayerItem> __PokerPlayerItem = new List<SetProcessPokerTranPlayerItem>();

                    List<GetPokerTranAgentCapitalLstResult> __TempPokerTranAgentCapitalLst = new List<GetPokerTranAgentCapitalLstResult>();

                    if (PokerTranData != null) {
                        __PokerTranItem.Add(new SetProcessPokerTranPokerItem {
                            PokerTranRID = PokerTranData.PokerTranRID,
                            PokaiAppRID = "",
                            GameType = "public",
                            CompetitionRID = PokerTranData.CompetitionRID,
                            CageCodeIn = PokerTranData.CageCodeIn,
                            TableRID = PokerTranData.TableRID,
                            CurrCode = PokerTranData.CurrCode,
                            PokerDate = UcDateVM_In.wDate,
                            StartDT = UcDateVM_In.wDateTime,
                            EndDT = UcDateVM_Out.wDateTime,
                            BigBlind = PokerTranData.BigBlind,
                            SmallBlind = PokerTranData.SmallBlind,
                            MinCapital = PokerTranData.MinCapital,
                            EntryFee = PokerTranData.EntryFee,
                            RecStatus = "A",
                            RecStage = "PENDING",
                            MinPlayer = PokerTranData.MinPlayer,
                            MaxPlayer = PokerTranData.MaxPlayer,
                            PrivacyJoin = PokerTranData.PrivacyJoin,
                            PrivacyView = PokerTranData.PrivacyView,
                            CrtTimestamp = PokerTranData.CrtTimestamp,
                            UpdDT = PokerTranData.UpdDT
                        }
                       );
                        if (PokerPlayerList != null && PokerPlayerList.Count() > 0) {
                            foreach (GetPokerTranAgentLstWithProvisionalbyFilterResult item in PokerPlayerList) {
                                __PokerPlayerItem.Add(new SetProcessPokerTranPlayerItem {
                                    PokerTranRID = 0,
                                    AgentCodeIn = item.AgentCodeIn,
                                    StartDT = null,
                                    EndDT = null,
                                    RecStatus = "A",
                                    RecStage = "PENDING",
                                    IsOwner = "N",
                                    CrtTimestamp = DateTime.UtcNow.AddHours(8),
                                    UpdDT = DateTime.UtcNow.AddHours(8)
                                });
                            }
                        }

                        _pRt.PokerTranPokerItemLst = __PokerTranItem.ToArray();
                        _pRt.PokerTranPlayerItemLst = __PokerPlayerItem.ToArray();
                        _pRt.pCompNo = LoginInfo.wCompNo;

                        __rp = await _repository.SetProcessPokerTranAsync(_pRt);
                        if (__rp.msg == "OK") {
                            SetPokerProvisionalAgentRt _rt2 = new SetPokerProvisionalAgentRt();
                            SetPokerProvisionalAgentRp _rp2 = new SetPokerProvisionalAgentRp();
                            List<GetPokerProvisionalAgentResult> _tmpAgentLst = new List<GetPokerProvisionalAgentResult>();
                            foreach (GetPokerTranAgentLstWithProvisionalbyFilterResult item in PokerPlayerList) {
                                _tmpAgentLst.Add(new GetPokerProvisionalAgentResult {
                                    RowID = item.PokerProvisionalAgentRID,
                                    UpdBy = base.UpdateUserRid ?? 0,
                                    UpdDT = DateTime.UtcNow.AddHours(8),
                                    RecordState = "D"
                                });
                            }
                            _rt2.pLst = _tmpAgentLst.ToArray();

                            _rp2 = await _repository.SetPokerProvisionalAgentAsync(_rt2);
                            if (_rp2.msg == "OK") {
                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                base.Run_CloseCommand(true);
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError);
                        }
                    }
                } else {

                    SetPokerProvisionalAgentRt _rt = new SetPokerProvisionalAgentRt();
                    SetPokerProvisionalAgentRp _rp = new SetPokerProvisionalAgentRp();
                    List<GetPokerProvisionalAgentResult> _tmpAgentLst = new List<GetPokerProvisionalAgentResult>();
                    foreach (GetPokerTranAgentLstWithProvisionalbyFilterResult item in PokerPlayerList) {
                        _tmpAgentLst.Add(new GetPokerProvisionalAgentResult {
                            RowID = item.PokerProvisionalAgentRID,
                            AgentCodeIn = item.AgentCodeIn,
                            PokerBetLimitRID = item.PokerBetLimitRID,
                            ProvisionalDate = UcDateVM_In.wDate ?? DateTime.UtcNow.AddHours(8),
                            UpdBy = base.UpdateUserRid ?? 0,
                            UpdDT = DateTime.UtcNow.AddHours(8),
                            RecordState = "U"
                        });
                    }
                    _rt.pLst = _tmpAgentLst.ToArray();

                    _rp = await _repository.SetPokerProvisionalAgentAsync(_rt);
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand(true);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError);
                    }



                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


            Run_CloseCommand(PopupResultType.Success);
        }




        #endregion

        #region Data Binding


        #endregion


    }

}
