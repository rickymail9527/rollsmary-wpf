using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel {
    public class BuyChipDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BuyChipDtlViewModel>(TypeKey);
        }

        #region private properties
        private RollingRepository _repository = new RollingRepository();
        private GetCounterBalDtlResult _pRecord = null;
        #endregion private properties

        public BuyChipDtlViewModel() {

        }

        #region getters and setters
        private ObservableCollection<GetCounterBalDtlResult> _CounterBalDtlResultList;
        public ObservableCollection<GetCounterBalDtlResult> CounterBalDtlResultList {
            get { return _CounterBalDtlResultList; }
            set { Set(() => CounterBalDtlResultList, ref _CounterBalDtlResultList, value); }
        }

        private ObservableCollection<GetCounterBalDtlResult> _EasyBetCounterBalDtlResultList;
        public ObservableCollection<GetCounterBalDtlResult> EasyBetCounterBalDtlResultList {
            get { return _EasyBetCounterBalDtlResultList; }
            set {
                Set(() => EasyBetCounterBalDtlResultList, ref _EasyBetCounterBalDtlResultList, value);
            }
        }


        private GetCounterBalDtlResult _CounterBalDtlResult;
        public GetCounterBalDtlResult CounterBalDtlResult {
            get { return _CounterBalDtlResult; }
            set { Set(() => CounterBalDtlResult, ref _CounterBalDtlResult, value); }
        }

        private GetCounterBalDtlRt _CounterBalDtlRt;
        public GetCounterBalDtlRt CounterBalDtlRt {
            get { return _CounterBalDtlRt; }
            set { Set(() => CounterBalDtlRt, ref _CounterBalDtlRt, value); }
        }

        private bool _CheckCurrCode;
        public bool CheckCurrCode {
            get { return _CheckCurrCode; }
            set { Set(() => CheckCurrCode, ref _CheckCurrCode, value); }
        }

        private bool _btnSaveIsEnable;
        public bool btnSaveIsEnable {
            get { return _btnSaveIsEnable; }
            set { Set(() => btnSaveIsEnable, ref _btnSaveIsEnable, value); }
        }

        private bool _btnDelIsEnable;
        public bool btnDelIsEnable {
            get { return _btnDelIsEnable; }
            set { Set(() => btnDelIsEnable, ref _btnDelIsEnable, value); }
        }

        private decimal _wAmount;
        public decimal wAmount {
            get { return _wAmount; }
            set { Set(() => wAmount, ref _wAmount, value); }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set { Set(() => wRemark, ref _wRemark, value); }
        }

        private bool _IsShowTypeBPlay = false;
        public bool IsShowTypeBPlay {
            get { return _IsShowTypeBPlay; }
            set {
                Set(() => IsShowTypeBPlay, ref _IsShowTypeBPlay, value);
            }
        }

        private bool _IsShowEasyBetDetail = false;
        public bool IsShowEasyBetDetail {
            get { return _IsShowEasyBetDetail; }
            set {
                Set(() => IsShowEasyBetDetail, ref _IsShowEasyBetDetail, value);
            }
        }

        #endregion getters and setters

        #region Commands
        private ICommand _DeleteCommand;
        public ICommand DeleteCommand {
            get {
                if (_DeleteCommand == null) {
                    _DeleteCommand = new RelayCommand<object>((param) => DeleteData(param));
                }
                return _DeleteCommand;
            }
        }

        private ICommand _ShowEasyBetDetailCommand;
        public ICommand ShowEasyBetDetailCommand {
            get {
                if (_ShowEasyBetDetailCommand == null) {
                    _ShowEasyBetDetailCommand = new RelayCommand(() => OnShowEasyBetDetail());
                }
                return _ShowEasyBetDetailCommand;
            }
        }

        #endregion Commands

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BUYCHIPDTL;
            //@@ModuleTitle = Lang.txtBuyChip;
            this.TitleName = Lang.txtBuyChip;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);//Menu上的刪除按鈕要不可用
            LoadData();
            base.Preload();
        }
        public override bool Before_SaveCommand() {
            if (wAmount == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //DeleteData();
            base.Run_DelCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType Operation = (ActionType)Utils.ParseEnum<ActionType>(pActionType);
            switch (Operation) {
                case ActionType.DELETE:
                    DeleteRecord();
                    break;
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCounterBalDtlResult>(pListView);
        //}

        #endregion public functions

        #region private functions
        private async void LoadData() {
            IsBusy = true;
            IsShowTypeBPlay = false;
            try {
                CounterBalDtlRt = new GetCounterBalDtlRt();
                if (ParamIn is EditCounterBalMessage || ParamIn.bData is EditCounterBalMessage) {
                    EditCounterBalMessage _data = (ParamIn is EditCounterBalMessage) ? (ParamIn as EditCounterBalMessage) : (ParamIn.bData as EditCounterBalMessage);
                    //初始化CheckCurrCode
                    CheckCurrCode = _data.pCheckCurrCode;
                    if (_data.pFatherType.Equals("CounterBalResult")) {
                        //Fileter   CounterBalResult
                        CounterBalDtlRt.wTranNo = _data.rTranNo;
                        CounterBalDtlRt.wItemCode = "BUYCHIP";
                        //if (CheckCurrCode)
                        CounterBalDtlRt.wChipCode = LoginInfo.wCurrCode;
                        this.TitleName = Lang.txtBuyChip;

                    } else if (_data.pFatherType.Equals("CounterBalAuditResult")) {
                        //Fileter   CounterBalResult
                        CounterBalDtlRt.wTranNo = _data.RowId.ToString();
                        CounterBalDtlRt.wItemCode = "BALTOBE";
                        this.TitleName = Lang.txtBalanceToBe;
                    } else if (_data.pFatherType.Equals("CounterBalV2Result")) {
                        //Fileter   CounterBalV2Result
                        CounterBalDtlRt.wTranNo = _data.rTranNo;
                        if (_data.bType == "B") {
                            // IsShowTypeBPlay = true; // 2018-08-13  好E投詳情 不用顯示 連同b櫃的 都hidden 
                        }
                        CounterBalDtlRt.wItemCode = "BUYCHIP";
                        if (CheckCurrCode)
                            CounterBalDtlRt.wChipCode = _data.pChipCode;
                        this.TitleName = Lang.txtBuyChip;
                    }
                    GetCounterBalDtlRp _a = await _repository.GetCounterBalDtl(CounterBalDtlRt);
                    if (_a.msg == "OK" && _a.wRecordCount > 0) {
                        CounterBalDtlResultList = new ObservableCollection<GetCounterBalDtlResult>(_a.wLst);
                    } else {
                        if (CounterBalDtlResultList != null) {
                            CounterBalDtlResultList.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }


        private async void SaveData() {
            long _offlineTranRID = 0; // RollsMary 3.5 Offline
            int _offlineTranMaxSeq = 0; // RollsMary 3.5 Offline				

            CounterBalDtlResult = new GetCounterBalDtlResult() {
                RowID = 0,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                wTranNo = CounterBalDtlRt.wTranNo,
                wCurrCode = null,
                wAmount = wAmount * Utils.AmtBase(),
                wRemark = (wRemark != null) ? wRemark.Trim() : string.Empty,
                wItemCode = CounterBalDtlRt.wItemCode,

                wChipCode = CounterBalDtlRt.wChipCode,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
            };
            SetCounterBalDtlRt _rt = new SetCounterBalDtlRt { pData = CounterBalDtlResult, bActionType = 'I', bMainCompNo = LoginInfo.wCompMainNo, bIsOffline = LoginInfo.wIsOffline };
            SetCountbalDtlRp _a = await _repository.SetCounterBalDtl(_rt);
            if (_a.msg == "OK") {
                _rt.pData.RowID = _a.wData;
                if (CounterBalDtlResultList != null)
                    CounterBalDtlResultList.Add(_rt.pData);
                else {
                    CounterBalDtlResultList = new ObservableCollection<GetCounterBalDtlResult>();
                }
                Messenger.Default.Send<MessengerAction>(MessengerAction.COUNTER_REFRESH);
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.COUNTERBAL, OFFLINE_TRAN_METHOD.SETCOUNTERBALDTL, string.Empty, _rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq, pParamObjUpdate: _a.wOfflineParamUpdateXML, pOfflineRIDMappingXML: _a.wOfflineRIDMappingXML);
                //Set OfflineTran Completed
                BaseSetOfflineTranCompleted((long)_offlineTranRID);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _a);
            }
        }

        private void DeleteData(object pRecord) {
            _pRecord = pRecord as GetCounterBalDtlResult;
            if (_pRecord != null) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_MsgAskConfirmDel, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    ActionType _at = ActionType.DELETE;
                    Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = ActionType.DELETE });
                }
            }

        }

        private async void DeleteRecord() {
            long _offlineTranRID = 0; // RollsMary 3.5 Offline
            int _offlineTranMaxSeq = 0; // RollsMary 3.5 Offline				

            if (_pRecord is GetCounterBalDtlResult) {
                SetCounterBalDtlRt _rt = new SetCounterBalDtlRt { pData = _pRecord, bActionType = 'D', bMainCompNo = LoginInfo.wCompMainNo };
                SetCountbalDtlRp _a = await _repository.SetCounterBalDtl(_rt);
                if (_a.msg == "OK") {
                    if (CounterBalDtlResultList != null) {
                        CounterBalDtlResultList.Remove(_rt.pData);
                    }
                    Messenger.Default.Send<MessengerAction>(MessengerAction.COUNTER_REFRESH);
                    BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.COUNTERBAL, OFFLINE_TRAN_METHOD.SETCOUNTERBALDTL, string.Empty, _rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq, pOfflineRIDMappingXML: _a.wOfflineRIDMappingXML);
                    //Set OfflineTran Completed
                    BaseSetOfflineTranCompleted((long)_offlineTranRID);
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _a);
                }
            }
        }

        private async void OnShowEasyBetDetail() {
            IsShowEasyBetDetail = true;
            IsBusy2 = true;
            try {
                GetCounterBalDtlRt _rt = new GetCounterBalDtlRt() {
                    wTranNo = CounterBalDtlRt.wTranNo,
                    wItemCode = "EB_ROLLING",
                    wChipCode = CounterBalDtlRt.wChipCode
                };

                GetCounterBalDtlRp _a = await _repository.GetCounterBalDtl(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    EasyBetCounterBalDtlResultList = new ObservableCollection<GetCounterBalDtlResult>(_a.wLst);
                } else {
                    if (EasyBetCounterBalDtlResultList != null) {
                        EasyBetCounterBalDtlResultList.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy2 = false;
            }
        }

        #endregion private functions
    }
}
