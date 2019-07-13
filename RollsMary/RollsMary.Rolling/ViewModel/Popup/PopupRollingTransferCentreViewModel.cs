using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Rolling.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupRollingTransferCentreViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingTransferCentreViewModel>(TypeKey);
        }

        private bool __continueSave = true;
        private IRollingRepository __repository;
        /// <summary>
        /// Initializes a new instance of the PopupTransferCentreViewModel class.
        /// </summary>
        public PopupRollingTransferCentreViewModel(IRollingRepository pRepository) {
            __repository = pRepository;
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.TRANSFERCENTRE;
            ModuleTitle = Lang.txtTransferCentre;
        }

        public override void Preload() {
            if (IsPopup) {

                if (((TransferCentreModel)ParamIn).pTM.wFuncCd == "TELEBETEXCHANGE") {
                    //Special handle Telebet Exchange not Try run in TransferCentre
                    IsFlowTransferCentre = "Y";
                }

                TransferResult = new ObservableCollection<SetTransferCentreResult>(((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'N' && q.wTransferTranType != "ROLLING").ToList());
                if (((TransferCentreModel)ParamIn).TransferCentreResult.Any(q => q.wTransferTranType == "ROLLING")) {
                    KeyRollingTransferResult = new ObservableCollection<SetTransferCentreResult>(((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wTransferTranType == "ROLLING").ToList());
                    wTranAgentCode_Display = KeyRollingTransferResult.FirstOrDefault().wTranAgentCode_Display;
                    wCName = KeyRollingTransferResult.FirstOrDefault().wCName;
                    ShowRollingList = Visibility.Visible;


                    //取得轉碼總數
                    if (ParamIn.bData != null && ParamIn.bData is RollingCentreChipIModel) {
                        var _rt = __repository.GetRollingSummaryByTranNo(new GetRollingSummaryByTranNoRt {
                            pTranNo = ((RollingCentreChipIModel)ParamIn.bData).wRollTranNo,
                            pBatchGuid = ((RollingCentreChipIModel)ParamIn.bData).wBatchGuid
                        });
                        if (_rt.msg == "OK") {
                            _GetRollingSummaryByTranNoResult = _rt.mRollingSummary;
                        } else {
                            ShowMessage(DialogType.Error, _rt.msg);
                        }
                    }else if (ParamIn.bData != null && ParamIn.bData is RollingCentrePokerModel) {
                        var _rt = __repository.GetRollingSummaryByTranNo(new GetRollingSummaryByTranNoRt {
                            pTranNo = ((RollingCentrePokerModel)ParamIn.bData).wRollTranNo,
                            pBatchGuid = ((RollingCentrePokerModel)ParamIn.bData).wBatchGuid
                        });
                        if (_rt.msg == "OK") {
                            _GetRollingSummaryByTranNoResult = _rt.mRollingSummary;
                        } else {
                            ShowMessage(DialogType.Error, _rt.msg);
                        }
                    }

                }

                if (TransferResult.Any()) {
                    ShowTranferFow = Visibility.Visible;
                    ShowTickBox = Visibility.Visible;
                }

                VisShowInternalTran = ((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'Y' && q.wTransferTranType != "CHECK").Any() && TransferResult.Any() ? Visibility.Visible : Visibility.Collapsed;
                Set_CommandEnable(CommandLst.SaveCommand, true, true);
            }
            base.Preload();
        }

        private GetRollingSummaryByTranNoResult _GetRollingSummaryByTranNoResult;

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private Visibility __showRollingList = Visibility.Collapsed;
        public Visibility ShowRollingList { get { return __showRollingList; } set { Set(() => ShowRollingList, ref __showRollingList, value); } }

        private Visibility __showTranferFow = Visibility.Collapsed;
        public Visibility ShowTranferFow { get { return __showTranferFow; } set { Set(() => ShowTranferFow, ref __showTranferFow, value); } }

        private Visibility __showTickBox = Visibility.Collapsed;
        public Visibility ShowTickBox { get { return __showTickBox; } set { Set(() => ShowTickBox, ref __showTickBox, value); } }

        private string __IsFlowTransferCentre = "N";
        public string IsFlowTransferCentre { get { return __IsFlowTransferCentre; } set { Set(() => IsFlowTransferCentre, ref __IsFlowTransferCentre, value); } }

        private ObservableCollection<SetTransferCentreResult> _TransferResult;

        public ObservableCollection<SetTransferCentreResult> TransferResult {
            get { return _TransferResult; }
            set { Set(() => TransferResult, ref _TransferResult, value); }
        }

        private ObservableCollection<SetTransferCentreResult> _KeyRollingTransferResult;

        public ObservableCollection<SetTransferCentreResult> KeyRollingTransferResult {
            get { return _KeyRollingTransferResult == null ? _KeyRollingTransferResult : new ObservableCollection<SetTransferCentreResult>(_KeyRollingTransferResult.Where(q => q.wTransferTranType != "CHECK").ToList()); }
            set { Set(() => KeyRollingTransferResult, ref _KeyRollingTransferResult, value); }
        }
        private bool _IsShowInternalTran;

        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                if (value) {
                    //Show
                    TransferResult = ((TransferCentreModel)ParamIn).TransferCentreResult;
                } else {
                    //Hide
                    TransferResult = new ObservableCollection<SetTransferCentreResult>(((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'N').ToList());
                }
            }
        }

        private bool _IsShowRemark = true;

        public bool IsShowRemark {
            get { return _IsShowRemark; }
            set {
                Set(() => IsShowRemark, ref _IsShowRemark, value);
                if (value) {
                    //Show
                    HideColumns = "";
                } else {
                    //Hide
                    HideColumns = "11,12";
                    //Hide for Counter
                    //HideColumns = "12,13";
                }
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __wTranAgentCode_Display;
        public string wTranAgentCode_Display { get { return __wTranAgentCode_Display; } set { Set(() => wTranAgentCode_Display, ref __wTranAgentCode_Display, value); } }

        private string __wCName;
        public string wCName { get { return __wCName; } set { Set(() => wCName, ref __wCName, value); } }

        public System.Windows.Input.ICommand SubmitCommand {
            get {
                return Binding_RelayCommand(CommandLst.SaveCommand);
            }
        }

        protected RelayCommand _CancelCommand;

        public RelayCommand CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        private Visibility _VisShowInternalTran = Visibility.Visible;

        public Visibility VisShowInternalTran { get { return _VisShowInternalTran; } set { Set(() => VisShowInternalTran, ref _VisShowInternalTran, value); } }

        public override bool Before_SaveCommand() {
            //2019-03-30 一條龍 ,如果 離台泥碼(退碼數) > 轉碼數, 出一個負數提示
            int _base = 10000;

            if (KeyRollingTransferResult != null && _GetRollingSummaryByTranNoResult != null
                && ((KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wTranBal) < 0
                || (KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wCageDailyBal) < 0
                || (KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wCageMthBal) < 0)) {
                ShowDialogMessage(String.Format(Lang.global_msgNegativeAmtAfterRolling_DTL.Replace("\\r\\n", Environment.NewLine)
                    , ((decimal)(KeyRollingTransferResult.Sum(s => s.wRolling) / _base)).ToString(ConstantString.STR_AMT_FORMAT)
                    , (_GetRollingSummaryByTranNoResult.wTranBal / _base).ToString(ConstantString.STR_AMT_FORMAT)
                    , (_GetRollingSummaryByTranNoResult.wCageDailyBal / _base).ToString(ConstantString.STR_AMT_FORMAT)
                    , (_GetRollingSummaryByTranNoResult.wCageMthBal / _base).ToString(ConstantString.STR_AMT_FORMAT)
                    )

                    , DialogType.WarningConfirm);
                if (!__continueSave) {
                    __continueSave = true;
                    return false;
                }
            }

            Set_FunctionEvent("CRM_SKIP_IVR", ((TransferCentreModel)ParamIn).pTM.wCRMSkipIVR, typeof(string));

            Set_FunctionEvent("wFuncCd", ((TransferCentreModel)ParamIn).pTM.wFuncCd, typeof(string));

            //Group From to and AgentCodeIn to Check wAmountHKD
            var query = from q in TransferResult
                        where q.wTransferTranType == "FROM"
                        group q by new { q.wTranAgentCodeIn, q.wTransferType } into r
                        select new {
                            wKey = r.Key,
                            wTransferType = r.Key.wTransferType,
                            wAmountHKD = r.Sum(x => x.wAmountHKD)
                        };

            //提款記錄
            foreach (var item in query) {
                Set_FunctionEvent("wTransferType", item.wTransferType, typeof(string));
                Set_FunctionEvent("wAmountHKD", item.wAmountHKD, typeof(decimal));
                Set_FunctionEvent("wAmountHKD_IVR", item.wAmountHKD, typeof(decimal));
            }

            //必需要有一行記錄作檢查
            //存款記錄
            if (query.Count() == 0) {
                Set_FunctionEvent("wAmountHKD", 1, typeof(decimal));
                Set_FunctionEvent("wAmountHKD_IVR", 0, typeof(decimal));
            }

            if (TransferResult.Any()) {
                __PageAgentCodeIn = TransferResult.FirstOrDefault().wTranAgentCodeIn;
                __storeOut_Limit_Check = ((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wTransferTranType == "CHECK" && q.wTransferType == "STOREOUT_LIMIT").Any();
            }

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pFunctionCd == "Pop_Dialog_Message") {
                if (pRtnType == PopupResultType.Success) {
                    __continueSave = true;
                } else {
                    __continueSave = false;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void Run_SaveCommand() {
            try {
                IsBusy1 = true;

                TransferCentreModel pTCM = (TransferCentreModel)ParamIn;


                switch (((TransferCentreModel)ParamIn).pTM.wFuncCd) {
                    case "ROLLINGEDITREFNO":
                    case "COUNTERROLLING":
                    case "CAPITALTRANG_SETTLE":
                    case "TELEBETEXCHANGE":
                    case "TELEBETFUNDOUT":
                    case "CASHTRANSFERDTL":
                    case "TELEBETAGENTWALLETCASHOUT":
                    case "POPROLLINGCHIPI":
                    case "POPROLLINGPOKER":
                    case "POPROLLINGICR":
                    case "POPROLLINGEXCHANGE":
                    case "ROLLCENTERDTL":
                        pTCM.pTM.wAuthBy = UpdateAuthRid;
                        ParamOut = pTCM;
                        Run_CloseCommand(true);
                        break;
                    default:
                        Run_CloseCommand(Set_Transfer(ref pTCM, false));
                        break;
                }

                base.Run_SaveCommand();
            } finally {
                IsBusy1 = false;
            }

        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<SetTransferCentreResult>(pListView);
        //}

    }
}