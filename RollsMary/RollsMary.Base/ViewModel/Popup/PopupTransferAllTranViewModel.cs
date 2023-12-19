using RollsMary.Base.BaseService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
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
    public class PopupTransferAllTranViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTransferAllTranViewModel>(TypeKey);
        }

        private bool __CanVoid = false;
        private string __RollBackType = "CENTRE";

        /// <summary>
        /// Initializes a new instance of the PopupTransferAllTranViewModel class.
        /// </summary>
        public PopupTransferAllTranViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.TRANSFERALLTRAN;
            ModuleTitle = Lang.txtTransferCentre;
            base.Set_ViewModel();
        }

        public override void Preload() {
            __TransferResultAll = (ObservableCollection<GetTransferAllTranResult>)ParamIn.bData;

            __RollBackType = ParamIn.bType;

            __CanVoid = __TransferResultAll.Where(q => (q.wCanVoid == 'Y' || new string[] { "REMITTANCE", "TELEBET", "CRMTRANSFER" }.Contains(__RollBackType))
            && q.wMainCompNo == LoginInfo.wCompNo && q.wShiftDate == LoginInfo.wInputDate && q.wShift == LoginInfo.wInputShift.First()).Any();
            //2023-08-28 Osborn fix
            var hasVoidUser = SysInfo.mSysTable.Any(q => 
                q.wItemCode == "CAN_VOID_USERSID" && 
                q.wValue.Split(new char[] { ',' }).Contains(LoginInfo.wUserId));
            if (hasVoidUser && __TransferResultAll.Where(q => (q.wCanVoid == 'Y' || new string[] { "REMITTANCE", "TELEBET", "CRMTRANSFER" }.Contains(__RollBackType)) 
            && q.wMainCompNo == LoginInfo.wCompNo).Any()) {
                __CanVoid = true;
            }

            if (ParamIn.bFunctionCd == "PITREQUESTLST" && string.IsNullOrEmpty(ParamIn.bGuid)) {
                __CanVoid = false;
            }
            Set_CommandEnable(CommandLst.DelCommand, __CanVoid);

            RaisePropertyChanged("IsReadOnly");
            RaisePropertyChanged("wMainCompNoCName");
            RaisePropertyChanged("wUpdByCName");
            RaisePropertyChanged("wAuthByCName");
            RaisePropertyChanged("wUpdDt");
            RaisePropertyChanged("wRollBackUpdByCName");
            RaisePropertyChanged("wRollBackAuthByCName");
            RaisePropertyChanged("wRollBackDateTime");
            RaisePropertyChanged("IsShowRollBackData");

            wRollBackRemark = __TransferResultAll.Select(s => s.wRollBackRemark).FirstOrDefault();

            TransferResult = new ObservableCollection<GetTransferAllTranResult>(__TransferResultAll.Where(q => q.wIsInternal == "N").ToList());
            VisShowInternalTran = __TransferResultAll.Where(q => q.wIsInternal == "Y").Any() ? Visibility.Visible : Visibility.Collapsed;

            base.Preload();
        }

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private ObservableCollection<GetTransferAllTranResult> __TransferResultAll;

        private ObservableCollection<GetTransferAllTranResult> __TransferResult;
        public ObservableCollection<GetTransferAllTranResult> TransferResult {
            get { return __TransferResult; }
            set { Set(() => TransferResult, ref __TransferResult, value); }
        }

        private bool _IsShowInternalTran;
        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                if (value) {
                    //Show
                    TransferResult = __TransferResultAll;
                } else {
                    //Hide
                    TransferResult = new ObservableCollection<GetTransferAllTranResult>(__TransferResultAll.Where(q => q.wIsInternal == "N").ToList());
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
                    HideColumns = "12,13";
                    //Hide for counter
                    //HideColumns = "13,14"; 
                }
            }
        }

        // 可以VOID 或者 VOID 左 先出
        public bool IsShowRollBackData {
            get {
                return __TransferResultAll == null ? false : __CanVoid || !string.IsNullOrEmpty(__TransferResultAll.Select(s => s.wRollBackUpdByCName).FirstOrDefault());
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private Visibility _VisShowInternalTran = Visibility.Visible;
        public Visibility VisShowInternalTran { get { return _VisShowInternalTran; } set { Set(() => VisShowInternalTran, ref _VisShowInternalTran, value); } }


        #region Binding

        public bool IsReadOnly { get { return __TransferResultAll == null ? false : !__CanVoid; } }

        public string wMainCompNoCName { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wMainCompNoCName).FirstOrDefault(); } }
        public string wUpdByCName { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wUpdByCName).FirstOrDefault(); } }
        public string wAuthByCName { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wAuthByCName).FirstOrDefault(); } }
        public string wUpdDt { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wUpdDt).FirstOrDefault().ToString(); } }

        public string wRollBackUpdByCName { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wRollBackUpdByCName).FirstOrDefault(); } }
        public string wRollBackAuthByCName { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wRollBackAuthByCName).FirstOrDefault(); } }
        public string wRollBackDateTime { get { return __TransferResultAll == null ? "" : __TransferResultAll.Select(s => s.wRollBackUpdDt).FirstOrDefault().ToString(); } }

        private string __wRollBackRemark = "";
        public string wRollBackRemark { get { return __wRollBackRemark; } set { Set(() => wRollBackRemark, ref __wRollBackRemark, value); } }

        #endregion

        #region Function
        public override void Run_DelCommand() {

            switch (ParamIn.bFunctionCd) {
                case "CASHTRANSFERDTL":
                case "CASHTRANSFERLST":
                    (ParamIn.bData as ObservableCollection<GetTransferAllTranResult>).ToList().ForEach(obj => obj.wRollBackRemark = wRollBackRemark);
                    Run_CloseCommand(true);
                    break;
                default:
                    SetTransferCentreRollBackRp _rp = Set_TransferCentreRollBack(new SetTransferCentreRollBackRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pType = __RollBackType,
                        pRemark = wRollBackRemark,
                        pRollBackGUID = ParamIn.bGuid,
                        pTryRun = 'N',
                        pIsTransfer = 'Y',
                        pUpdBy = UpdateUserRid ?? 0,
                        pAuthBy = UpdateAuthRid ?? 0,
                    });

                    if (_rp.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                        List<SetTransferCentreSMSModel> _SetTransferCentreSMSModel = _rp.wRollBackLst.Select(s => s.CastWithPropertyNames<Share.Models.SetTransferCentreSMSModel>()).ToList();
                        SendSMSCentre(ParamIn.bGuid, _SetTransferCentreSMSModel);
                        PopupClose(true);
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                    break;
            }

            base.Run_DelCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetTransferAllTranResult>(pListView);
        //}

        #endregion
    }
}
