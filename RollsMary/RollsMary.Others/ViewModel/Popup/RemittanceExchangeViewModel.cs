using GalaSoft.MvvmLight.Command;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SUNERP_EX;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;

namespace RollsMary.Others.ViewModel.Popup {
    public class RemittanceExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemittanceExchangeViewModel>(TypeKey);
        }

        private IOthersRepository __repository;

        public RemittanceExchangeViewModel(IOthersRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.SUNERP_REMITTANCE_EXCHANGE_CONFIRM;
            ModuleTitle = Lang.typeRemittanceTran_EXLst_Core;
            TitleName = Lang.typeRemittanceTran_EXLst_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            SetRemittanceExchangeRp _u = __repository.SetRemittanceExchange(
                new SetRemittanceExchangeRt() {
                    bMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                    pCompNo = Share.Global.LoginInfo.wCompNo,
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pData = ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)ParamIn).bData).SubList.ToArray(), 
                    pUpdBy = ((EditRemittanceTranMessage)ParamIn).pUpdBy,
                    pAuthBy = 0,
                    pTryRun = 'Y',
                    pIsCancel = 'N',
                    pIsReserved = 'N'
                });

            if (_u.ErrCode == 0) {
                TransferResult_org = new ObservableCollection<SetRemittanceExchangeResult>(_u.wLst);
                IsShowInternalTran = true;
                VisShowInternalTran = TransferResult.Where(q => q.wIsInternalTran == 'Y').Any() ? Visibility.Visible : Visibility.Collapsed;
            } else {
                ShowMessage(DialogType.Error, _u.msg, 6, true);

                Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.Loaded, (ThreadStart)delegate () { Run_CloseCommand(false); });

            }

            base.Preload();
        }

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private ObservableCollection<SetRemittanceExchangeResult> _TransferResult_org;
        public ObservableCollection<SetRemittanceExchangeResult> TransferResult_org {
            get { return _TransferResult_org; }
            set { Set(() => TransferResult_org, ref _TransferResult_org, value); }
        }

        private ObservableCollection<SetRemittanceExchangeResult> _TransferResult;
        public ObservableCollection<SetRemittanceExchangeResult> TransferResult {
            get { return _TransferResult; }
            set { Set(() => TransferResult, ref _TransferResult, value); }
        }

        private bool _IsShowInternalTran;

        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                if (value) {
                    //Show
                    TransferResult = TransferResult_org;
                } else {
                    //Hide
                    TransferResult = new ObservableCollection<SetRemittanceExchangeResult>(TransferResult_org.Where(q => q.wIsInternalTran == 'N').ToList());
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
                    //HideColumns = "11,12";
                    HideColumns = "9,10";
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
            __PageAgentCodeIn = ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)ParamIn).bData).FmAgentCodeIn;
            //Set_FunctionEvent("TranTypeRecStatus", ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)ParamIn).bData).TranTypeRecStatus, typeof(string));

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                IsBusy1 = true;

                SetRemittanceExchangeRp _u = __repository.SetRemittanceExchange(
                new SetRemittanceExchangeRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pCompNo = LoginInfo.wCompNo,
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pData = ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)ParamIn).bData).SubList.ToArray(),
                    pUpdBy = UpdateUserRid ?? 0,
                    pAuthBy = UpdateAuthRid ?? 0,
                    pTryRun = 'N',
                    pIsCancel = 'N'
                });

                if (_u.ErrCode == 0) {
                    Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
                string _wGUID = "";
                if (_u.wLst.Count() > 0) {
                    _wGUID = _u.wLst.FirstOrDefault().wGuid;
                }
                List<SetTransferCentreSMSModel> _SetTransferCentreSMSModel = _u.wLst.Select(s => s.CastWithPropertyNames<Share.Models.SetTransferCentreSMSModel>()).ToList();
                if (SysInfo.GetLoginInfoSysParam("IS_USE_SMS_CENTRE", "") == "Y")
                    SendSMSCentre(_wGUID, _SetTransferCentreSMSModel);

                base.Run_SaveCommand();
            } finally {
                IsBusy1 = false;
            }

        }




    }

}