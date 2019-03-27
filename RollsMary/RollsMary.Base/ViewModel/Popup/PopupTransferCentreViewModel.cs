using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupTransferCentreViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTransferCentreViewModel>(TypeKey);
        }

        #region private properties
        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        /// <summary>
        /// Initializes a new instance of the PopupTransferCentreViewModel class.
        /// </summary>
        public PopupTransferCentreViewModel() {
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.TRANSFERCENTRE;
            ModuleTitle = Lang.txtTransferCentre;
        }

        public override void Preload() {
            if (IsPopup) {

                if (((TransferCentreModel)ParamIn).pTM.wFuncCd == "TELEBETEXCHANGE" || ((TransferCentreModel)ParamIn).pTM.wFuncCd == "SCMV3ACTIONEXTGRPCONFIRM") {
                    //Special handle Telebet Exchange not Try run in TransferCentre
                    IsFlowTransferCentre = "Y";
                }

                TransferResult = new ObservableCollection<SetTransferCentreResult>(((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'N').ToList());
                VisShowInternalTran = ((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'Y' && q.wTransferTranType != "CHECK").Any() ? Visibility.Visible : Visibility.Collapsed;

                Set_CommandEnable(CommandLst.SaveCommand, true, true);
            }
            base.Preload();
        }

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private string __IsFlowTransferCentre = "N";
        public string IsFlowTransferCentre { get { return __IsFlowTransferCentre; } set { Set(() => IsFlowTransferCentre, ref __IsFlowTransferCentre, value); } }

        private ObservableCollection<SetTransferCentreResult> _TransferResult;

        public ObservableCollection<SetTransferCentreResult> TransferResult {
            get { return _TransferResult == null ? _TransferResult : new ObservableCollection<SetTransferCentreResult>(_TransferResult.Where(q => q.wTransferTranType != "CHECK").ToList()); }
            set { Set(() => TransferResult, ref _TransferResult, value); }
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

            //OP#24155, [UI] 新增客戶關閉下線暫存提示 及 提取贏錢提示
            if (TransferResult != null && TransferResult.Count > 0) {
                string[] _tranTypeLst = { "CR", "FCR", "FFCR", "FYCR", "SCR", "CCR", "YCR", "OCR", "GCR" };
                if (TransferResult.Where(s => _tranTypeLst.Contains(s.wTranType) && s.wStoreType == "WIN").Any()) {
                    string _agentCodeIn = TransferResult.Where(s => _tranTypeLst.Contains(s.wTranType) && s.wStoreType == "WIN").Select(w => w.wTranAgentCodeIn).FirstOrDefault();
                    if (!string.IsNullOrEmpty(_agentCodeIn)) {
                        bool _isAgentAllowWithdrawWin = CheckAgentIsAllowWithdrawWin(_agentCodeIn);
                        if (_isAgentAllowWithdrawWin == false) {
                            return false;
                        }
                    }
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
                    case "TELEBETWALLETCASHOUT":
                    case "SCMV3ACTIONEXTGRPCONFIRM":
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

        /// <summary>
        /// OP#24155, [UI] 新增客戶關閉下線暫存提示 及 提取贏錢提示
        /// </summary>
        /// <param name="pAgentCodeIn"></param>
        private bool CheckAgentIsAllowWithdrawWin(string pAgentCodeIn) {
            bool _isAllowWithdrawWin = true;
            try {
                GetAgentProfileOthers_ByAgentCodeInRt _rt = new GetAgentProfileOthers_ByAgentCodeInRt() { pAgentCodeIn = pAgentCodeIn };
                GetAgentProfileOthers_ByAgentCodeInRp _u = __repository.GetAgentProfileOthers_ByAgentCodeIn(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAgentProfileOthers_ByAgentCodeInResult _agentProfileOthersResult = _u.wLst.FirstOrDefault();
                        if (_agentProfileOthersResult.AllowWithdrawWin == "N") {
                            if (MessageBox.Show(Lang.global_msgInfoAskUpLvlNotAllowWithdrawWin, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                            } else {
                                _isAllowWithdrawWin = false;
                            }
                        }
                    }
                } else {
                    _isAllowWithdrawWin = false;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                _isAllowWithdrawWin = false;
                ShowMessage(DialogType.Error, ex.Message);
            }
            return _isAllowWithdrawWin;
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<SetTransferCentreResult>(pListView);
        //}

    }
}