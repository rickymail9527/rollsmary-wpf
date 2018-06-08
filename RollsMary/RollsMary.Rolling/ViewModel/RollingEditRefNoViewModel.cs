using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel {
    public class RollingEditRefNoViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingEditRefNoViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLINGEDITREFNO;
            this.TitleName = Lang.typeCOUNTERROLLING_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            RollingTranModel _paramIn = (RollingTranModel)ParamIn;
            wAgentCodeIn = _paramIn.wAgentCodeIn;
            wAgentCode = _paramIn.wAgentCode;
            wCardCode = _paramIn.wCardCode;
            wTranNo = _paramIn.wTranNo;
            wAgentCardCodeDisplay = _paramIn.wAgentCardCodeDisplay;
            wOperateRefNo = _paramIn.wOperateRefNo;
            wForeignRefNo = _paramIn.wForeignRefNo;
            wBPlayRefNo = _paramIn.wBPlayRefNo;

            wTableCheckOutAmt = _paramIn.wTableCheckOutAmt;
            wTips = _paramIn.wTips;
            wWinLoss = _paramIn.wWinLoss;
            wRollingKey = _paramIn.wRollingKey;

            wCanEditTableCheckOut = _paramIn.wCanEditTableCheckOut;

            if (LoginInfo.wIsOffline && _paramIn.wIsOfflineData == 'N')
                Set_CommandEnable(CommandLst.SaveCommand, false);

            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Data Binding
        private string _wAgentCodeIn;
        private string _wTranNo;
        private string _wAgentCardCodeDisplay;
        private string __wAgentCode;
        private string __wCardCode;
        private string _wOperateRefNo;
        private string _wForeignRefNo;
        private string _wBPlayRefNo;
        private string _wRollTranStatus;
        private decimal _wTableCheckOutAmt;
        private decimal _wTips;
        private decimal _wWinLoss;
        private decimal _wRollingKey;
        private bool _wCanEditTableCheckOut = true;

        private ICommand __PopupForeignItemCommand;
        public ICommand PopupForeignItemCommand {
            get {
                if (__PopupForeignItemCommand == null) {
                    __PopupForeignItemCommand = new RelayCommand(() => PopupForeignItem());
                }
                return __PopupForeignItemCommand;
            }
        }

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
            }
        }

        public string wAgentCardCodeDisplay {
            get { return _wAgentCardCodeDisplay; }
            set {
                Set(() => wAgentCardCodeDisplay, ref _wAgentCardCodeDisplay, value);
            }
        }

        public string wAgentCode {
            get { return __wAgentCode; }
            set {
                Set(() => wAgentCode, ref __wAgentCode, value);
            }
        }

        public string wCardCode {
            get { return __wCardCode; }
            set {
                Set(() => wCardCode, ref __wCardCode, value);
            }
        }

        public string wOperateRefNo {
            get { return _wOperateRefNo; }
            set {
                Set(() => wOperateRefNo, ref _wOperateRefNo, value);
            }
        }

        public string wForeignRefNo {
            get { return _wForeignRefNo; }
            set {
                Set(() => wForeignRefNo, ref _wForeignRefNo, value);
            }
        }

        public string wBPlayRefNo {
            get { return _wBPlayRefNo; }
            set {
                Set(() => wBPlayRefNo, ref _wBPlayRefNo, value);
            }
        }

        public string wRollTranStatus {
            get { return _wRollTranStatus; }
            set {
                Set(() => wRollTranStatus, ref _wRollTranStatus, value);
            }
        }

        public decimal wTableCheckOutAmt {
            get { return _wTableCheckOutAmt; }
            set {
                Set(() => wTableCheckOutAmt, ref _wTableCheckOutAmt, value);
                wWinLoss = wTableCheckOutAmt - wRollingKey + wTips;
            }
        }
        public decimal wTips {
            get { return _wTips; }
            set {
                Set(() => wTips, ref _wTips, value);
                wWinLoss = wTableCheckOutAmt - wRollingKey + wTips;
            }
        }
        public decimal wWinLoss {
            get { return _wWinLoss; }
            set {
                Set(() => wWinLoss, ref _wWinLoss, value);
            }
        }
        public decimal wRollingKey {
            get { return _wRollingKey; }
            set {
                Set(() => wRollingKey, ref _wRollingKey, value);
                wWinLoss = wTableCheckOutAmt - wRollingKey + wTips;
            }
        }

        public bool wCanEditTableCheckOut {
            get { return _wCanEditTableCheckOut; }
            set { Set(() => wCanEditTableCheckOut, ref _wCanEditTableCheckOut, value); }
        }
        #endregion

        #region Function
        private void PopupForeignItem() {
            string pRtnToken = "FOREIGNITEMVIEW";
            Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    if (m.pResultModel != null) {
                        wForeignRefNo = ((RollsMary.Share.Models.ModelBase)m.pResultModel).bData.ToString();
                    }

                }
            });
            if (!string.IsNullOrEmpty(wAgentCodeIn)) {
                CreatePopup(typeof(ForeignItemView), pRtnToken, new ModelBase() { bData = wAgentCodeIn }, true);
            }
        }
        private async void SaveData() {
            IsBusy = true;

            try {
                UpdateRollTranDtlOperateRt rt = new UpdateRollTranDtlOperateRt() {
                    pMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                    pCompNo = Share.Global.LoginInfo.wCompNo,
                    pRollTranTranNo = wTranNo,
                    pCardCode = wCardCode,
                    pBPlayRefNo = wBPlayRefNo,
                    pForeignRefNo = wForeignRefNo,
                    pOperateRefNo = wOperateRefNo,
                    pTableCheckOut = wTableCheckOutAmt,
                    pTips = wTips,
                    pWinLoss = wWinLoss,
                    pUpdBy = base.UpdateUserRid ?? 0,
                    pSkipChecking = "N"
                };
                string _rtn = await _repository.UpdateRollTranDtlOperate(rt);
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                }

            } finally {

                IsBusy = false;
            }
        }
        #endregion



    }

}