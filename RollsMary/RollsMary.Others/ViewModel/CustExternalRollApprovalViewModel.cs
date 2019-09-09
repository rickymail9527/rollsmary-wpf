using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Threading;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace RollsMary.Others.ViewModel {

    public class CustExternalRollApprovalViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustExternalRollApprovalViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository __repository;
        private CustExtRollOption __CustExtRollOption;
        #endregion private properties

        #region Constructor
        public CustExternalRollApprovalViewModel(IOthersRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region Getters and setters
        private ICommand _RejectCommand;
        public ICommand RejectCommand {
            get {
                if (_RejectCommand == null) {
                    _RejectCommand = new RelayCommand<GetCustExternalRollDtlResult>((param) => OnRejectData(param));
                }
                return _RejectCommand;
            }
        }

        private ICommand _ApproveCommand;
        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand<GetCustExternalRollDtlResult>((param) => OnApproveData(param, "CustExtRoll"));
                }
                return _ApproveCommand;
            }
        }

        private ObservableCollection<GetCustExternalRollDtlResult> _GetCustExternalRollDtlResult;
        public ObservableCollection<GetCustExternalRollDtlResult> GetCustExternalRollDtlResult {
            get { return _GetCustExternalRollDtlResult; }
            set { Set(() => GetCustExternalRollDtlResult, ref _GetCustExternalRollDtlResult, value); }
        }

        private ObservableCollection<GetCustExternalRollLogResult> _GetCustExternalRollLogResult;
        public ObservableCollection<GetCustExternalRollLogResult> GetCustExternalRollLogResult {
            get { return _GetCustExternalRollLogResult; }
            set { Set(() => GetCustExternalRollLogResult, ref _GetCustExternalRollLogResult, value); }
        }

        public bool VisCounterDtl {
            get { return !IsFlow; }
        }

        private bool __IsBusy1;
        public bool IsBusy1 { get { return __IsBusy1; } set { Set(() => IsBusy1, ref __IsBusy1, value); } }

        #endregion

        #region Public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CUSTEXTERNALROLLAPPROVAL;
            ModuleTitle = Lang.typeCUSTEXTERNALROLLAPPROVAL_Core;
            TitleName = Lang.typeCUSTEXTERNALROLLAPPROVAL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            RaisePropertyChanged("VisCounterDtl");
            RegisterMessage();
            Set_CommandEnable(CommandLst.SearchCommand, false);

            LoadData();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            LoadData();
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            GetCustExternalRollDtlResult _result = new GetCustExternalRollDtlResult();
            _result = (GetCustExternalRollDtlResult)pParam.bData;

            if (__CustExtRollOption == CustExtRollOption.Reject) {
                SetProcessCustExternalRollRp _rtnCustExtRoll = __repository.SetProcessCustExternalRoll(
                                                                new SetProcessCustExternalRollRt {
                                                                    wLst = new SetProcessCustExternalRollModel[] {
                                                                                new SetProcessCustExternalRollModel {
                                                                                        wCompNo = LoginInfo.wCompNo,
                                                                                        wSysStage = '2',
                                                                                        wSysStatus = 'F',
                                                                                        wCustomerID = _result.wCustExternalCustID,
                                                                                        wCustomerRid = _result.wCustomerRid,
                                                                                        wCustExternalRollRid = _result.wCustExternalRollRid,
                                                                                        wCapitalAmt = _result.wAmount,
                                                                                        wCustExternalRollDtlRid = _result.RowID,
                                                                                        wRollTranRid = _result.wRollTranRid,
                                                                                        wUpdBy = base.UpdateUserRid ?? 0
                                                                                        }
                                                                    },
                                                                    bActionType = 'R',
                                                                    bMainCompNo = LoginInfo.wCompMainNo
                                                                });
                if (_rtnCustExtRoll.msg != "OK") {
                    ShowMessage(DialogType.Error, _rtnCustExtRoll.msg);
                }
                Run_ResetCommand();

            } else if (__CustExtRollOption == CustExtRollOption.BuyChip) {
                CreateFlowPopup(
                typeof(View.CustExternalRollApprovalView).Module.Name,
                typeof(View.CustExternalRollApprovalView).FullName,
                ViewModelCode.CUSTEXTERNALROLLAPPROVAL,
                new FlowModel() {
                    bFlowCd = pParam.bFlowCd,
                    pCustExternalRollRowID = _result.wCustExternalRollRid,
                    pCustExternalRollDtlRowID = _result.RowID,
                    bActionType = ActionType.NONE
                },
                new ModelBase() { }, ActionType.NONE);
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)
                LoadData();
        }
        #endregion

        #region Private function
        private void LoadData() {
            try {
                if (!IsFlow) {
                    LoadCustExternalRollDtlList();
                }
                LoadCustExternalRollLogList();
            } catch (Exception ex) {
                throw ex;
            }
        }

        private async void LoadCustExternalRollDtlList() {
            // Current request record.
            GetCustExternalRollDtlRt _rtTran = new GetCustExternalRollDtlRt();
            GetCustExternalRollDtlRp _tranRp = new GetCustExternalRollDtlRp();
            try {
                IsBusy = true;

                _rtTran.pCompNo = LoginInfo.wCompNo;
                _rtTran.pAgentCodeIn = "";
                _rtTran.pCustomerRid = 0;
                _rtTran.pCustExternalRollRid = 0;
                _rtTran.pType = "BUYCHIP";
                _rtTran.pStatus = 'O';
                _rtTran.pSysStatus = 'I';
                _rtTran.pLineGrp = LoginInfo.wLineGrp;//2017-05-17 R#30577 加上wLineGrp處理

                _tranRp = await __repository.GetCustExternalRollDtl(_rtTran);
                await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (_tranRp.wRecordCount > 0) {
                        GetCustExternalRollDtlResult = new ObservableCollection<GetCustExternalRollDtlResult>(_tranRp.wLst);
                    } else {
                        if (GetCustExternalRollDtlResult != null) {
                            GetCustExternalRollDtlResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                    }
                }
                );
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message + _tranRp.msg);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCustExternalRollLogList() {
            // Current request record.
            GetCustExternalRollLogRt _rtTran = new GetCustExternalRollLogRt();
            GetCustExternalRollLogRp _tranRp = new GetCustExternalRollLogRp();
            try {
                IsBusy1 = true;

                _rtTran.pCompNo = LoginInfo.wCompNo;
                _rtTran.pAgentCodeIn = "";
                _rtTran.pCustomerRid = 0;
                _rtTran.pCustExternalRollRid = 0;
                _rtTran.pStatus = 'O';
                _rtTran.pLineGrp = LoginInfo.wLineGrp;//2017-05-17 R#30577 加上wLineGrp處理

                _tranRp = await __repository.GetCustExternalRollLog(_rtTran);
                await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (_tranRp.wRecordCount > 0) {
                        GetCustExternalRollLogResult = new ObservableCollection<GetCustExternalRollLogResult>(_tranRp.wLst);
                    } else {
                        if (GetCustExternalRollLogResult != null) {
                            GetCustExternalRollLogResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                    }
                }
                );

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message + _tranRp.msg);
            } finally {
                IsBusy1 = false;
            }
        }

        private void OnRejectData(GetCustExternalRollDtlResult _Result) {
            __CustExtRollOption = CustExtRollOption.Reject;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.CUSTEXTERNALROLLAPPROVAL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnApproveData(GetCustExternalRollDtlResult _Result, string pFlowCd) {
            __CustExtRollOption = CustExtRollOption.BuyChip;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFlowCd = pFlowCd }, ViewModelCode.CUSTEXTERNALROLLAPPROVAL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void RegisterMessage() {
            Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Register<UpdateCustExtRollRequestMessage>(this, OnUpdateCustExtRollRequestMessage);
        }

        private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
            if (pMsg.Type == Share.Global.Constants.SignalRCode.CustExtRoll_OTHERS) {
                LoadData();
            }
        }

        private void OnUpdateCustExtRollRequestMessage(UpdateCustExtRollRequestMessage pMessage) {
            LoadData();
        }

        #endregion
    }
}
