using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Settlement.ViewModel {
    public class SettleRemarkDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleRemarkDtlViewModel>(TypeKey);
        }

        private ISettlementRepository _repository;
        private bool __isSettleTranInstantCancelRemark = false;
        private decimal __IOUExpireAmount;
        private decimal __Commission;
        private bool __isCentralLogin = false;
        private string __remark;
        private string __cancelRemark;
        private string __recByCName;
        private long __customerRid = 0;

        public SettleRemarkDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEREMARKDTL;
            //@@ModuleTitle = Lang.global_PopUpSettleRemark;
            TitleName = Lang.global_PopUpSettleRemark;
            base.Set_ViewModel();
        }


        #region getter and setter

        private GetSettleTranResult __SettleTranResult;
        public GetSettleTranResult SettleTranResult {
            get { return __SettleTranResult; }
            set {
                Set(() => SettleTranResult, ref __SettleTranResult, value);
            }
        }

        //private string __RecByCName;
        //public string RecByCName {
        //    get { return __RecByCName; }
        //    set {
        //        Set(() => RecByCName, ref __RecByCName, value);
        //    }
        //}

        private string __Remark;
        public string Remark {
            get { return __Remark; }
            set {
                Set(() => Remark, ref __Remark, value);
            }
        }

        private string __CancelRemark;
        public string CancelRemark {
            get { return __CancelRemark; }
            set {
                Set(() => CancelRemark, ref __CancelRemark, value);
            }
        }

        private UcCustomerViewModel __UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                //Load when using control
                if (__UcCustomerVM == null) {
                    //__UcCustomerVM = new UcCustomerViewModel();
                    __UcCustomerVM = new UcCustomerViewModel() { ShowUpload = true, IsPopImage = true, IsDisplayImageRight = true };
                }
                return __UcCustomerVM;
            }
        }

        private Visibility __OverdueVisibility = Visibility.Collapsed;
        public Visibility OverdueVisibility { get { return __OverdueVisibility; } set { Set(() => OverdueVisibility, ref __OverdueVisibility, value); } }

        private Visibility __RecByCNameVisibility = Visibility.Visible;
        public Visibility RecByCNameVisibility { get { return __RecByCNameVisibility; } set { Set(() => RecByCNameVisibility, ref __RecByCNameVisibility, value); } }

        private Visibility __RemarkVisibility = Visibility.Visible;
        public Visibility RemarkVisibility { get { return __RemarkVisibility; } set { Set(() => RemarkVisibility, ref __RemarkVisibility, value); } }

        private Visibility __CancelRemarkVisibility = Visibility.Visible;
        public Visibility CancelRemarkVisibility { get { return __CancelRemarkVisibility; } set { Set(() => CancelRemarkVisibility, ref __CancelRemarkVisibility, value); } }

        private Visibility __CustSearchVisibility = Visibility.Visible;
        public Visibility CustSearchVisibility { get { return __CustSearchVisibility; } set { Set(() => CustSearchVisibility, ref __CustSearchVisibility, value); } }

        //private string __SaveAndPrintContent;
        //public string SaveAndPrintContent { get { return __SaveAndPrintContent; } set { Set(() => SaveAndPrintContent, ref __SaveAndPrintContent, value); } }
        private string __IOUExpireAmountText;
        public string IOUExpireAmountText { get { return __IOUExpireAmountText; } set { Set(() => IOUExpireAmountText, ref __IOUExpireAmountText, value); } }
        #endregion getter and setter

        #region ICommand
        //private ICommand __SelectionChangedCommand;
        //public ICommand RefNo_LostFocusCommand {
        //    get {
        //        if (__SelectionChangedCommand == null) {
        //            __SelectionChangedCommand = new RelayCommand<GetSettleLocationPeriodResult>((obj) => SelectionChanged(obj));
        //        }
        //        return __SelectionChangedCommand;
        //    }
        //}
        #endregion

        #region public function
        public override void Preload() {
            base.Preload();
            var m = ParamIn as SettleRemarkMessage;
            if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANLST) {
                TitleName = Lang.global_PopUpSettleRemark;
                __isSettleTranInstantCancelRemark = false;

                SettleTranResult = ParamIn.bData as GetSettleTranResult;
                __Commission = m.Commission;
                __IOUExpireAmount = m.IOUExpireAmount;
                __isCentralLogin = m.IsCentralLogin;
            } else {
                TitleName = Lang.global_PopUpSettleTranInstantRemark;
                __isSettleTranInstantCancelRemark = true;

            }

            if (ParamIn.bActionType == ActionType.DELETE) {
                RecByCNameVisibility = Visibility.Collapsed;
                RemarkVisibility = Visibility.Collapsed;

                CancelRemark = m.CancelRemark == null ? "" : m.CancelRemark;
                //SaveAndPrintContent = Lang.global_btnConfirmCancelPayoff;
                if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANINSTANTLST)
                    Set_CommandEnable(CommandLst.SaveCommand, false);
            } else if (ParamIn.bActionType == ActionType.EDIT) {
                CancelRemarkVisibility = Visibility.Collapsed;

                Remark = m.Remark == null ? "" : m.Remark;

                UcCustomerVM.wGroup = "ST";
                UcCustomerVM.wAgentCodeIn = m.AgentCodeIn;
                UcCustomerVM.wCustCName = m.RecByCName == null ? "" : m.RecByCName;
                //UcCustomerVM.wCustomerRID = 1000094272;//SettleTranResult.wCustomerRid;
                //spCustSearch.Visibility = Visibility.Visible;
                //spCustomerPhoto.Visibility = Visibility.Visible;
            }

            if (__IOUExpireAmount >= 100000) {
                OverdueVisibility = Visibility.Visible;
                IOUExpireAmountText = String.Format(Lang.global_msgWarnHasOverdueAmt, (__IOUExpireAmount / 10000).ToString(ConstantString.STR_AMT_FORMAT)) + Lang.txtHKD;
            }
        }

        public override bool Before_SavePrintCommand() {
            //RemarkCancel
            __remark = Remark == null ? "" : Remark.TrimEnd('\r', '\n');
            __cancelRemark = CancelRemark == null ? "" : CancelRemark.TrimEnd('\r', '\n');
            __recByCName = UcCustomerVM.wCustCName == null ? "" : UcCustomerVM.wCustCName.TrimEnd('\r', '\n');
            __customerRid = UcCustomerVM.wCustomerRID ?? 0;
            //__updByActionCode = ucActionCode.BindingSubmitCode;
            //__fxRateHKD = Convert.ToDecimal(numFxRateHKD.Value);


            bool _needAuth = true;

            // 取消出佣需二次授課的情況
            // - 非即出  - 佣金>0  - 非外線  - 非中央帳房(CHECK帳房經手人時已經做左)
            //if (__isSettleTranInstantCancelRemark) {
            //    //_needAuth = false;
            //    Check_ActionCodeProcess("UPDATEPRINT", new ModelBase(), this.FunctionCd);
            //    return true;
            //}

            if (LoginInfo.wLineGrp != "")
                _needAuth = false;
            if (__Commission <= 0 && ParamIn.bActionType != ActionType.DELETE)
                _needAuth = false;
            if (__isCentralLogin)
                _needAuth = false;

            if (_needAuth) {
                //Check_ActionCodeProcess("UPDATEPRINT", new ModelBase(), this.FunctionCd);
                return true;
            } else {
                Run_CloseCommand(PopupResultType.Cancel);
                return false;
            }

            //return base.Before_SavePrintCommand();
        }

        public async override void Run_SavePrintCommand() {
            ParamOut = new SettleRemarkMessage() {
                SkipIVRAuthByUserRID = base.UpdateAuthRid ?? 0, //TODO: SkipIVRAuthByUserRID
                AuthByUserRID = base.UpdateAuthRid ?? 0,
                UpdByUserRid = base.UpdateUserRid ?? 0,
                Remark = __remark,
                CancelRemark = __cancelRemark,
                RecByCName = __recByCName,
                CustomerRid = __customerRid,
                bData = SettleTranResult,
                bActionType = ParamIn.bActionType
            };

            if (ParamIn.bActionType == ActionType.EDIT) {
                if (RecByCNameVisibility == Visibility.Visible) {
                    if (__customerRid == 0) {
                        var m = (ParamIn as SettleRemarkMessage);
                        SetSettleInstantResult _dataForCustomer = new SetSettleInstantResult();
                        if (UcCustomerVM.wCustCName != null && UcCustomerVM.wCustCName.Trim() != "") {
                            _dataForCustomer.wCustomerCName = UcCustomerVM.wCustCName.Trim();
                        } else {
                            _dataForCustomer.wCustomerCName = m.AgentName;
                        }
                        _dataForCustomer.wUpdBy = m.UpdByUserRid;
                        _dataForCustomer.wAgentCodeIn = m.AgentCodeIn;
                        _dataForCustomer.wCompNo = SettleTranResult.wCompNo;
                        _dataForCustomer.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _dataForCustomer.wIDNo = UcCustomerVM.CustomerData == null ? "" : UcCustomerVM.CustomerData.wIDNo;
                        var _rtn = await _repository.UpdateCustomerForSettleTranInstant(new List<SetSettleInstantResult>() { _dataForCustomer });

                        if (_rtn.msg == "OK") {
                            UcCustomerVM.UcPhotoVM.SaveFile(_rtn.ReturnRowID.ToString(), base.UpdateUserRid ?? 0);
                            Run_CloseCommand(PopupResultType.Success);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + _rtn.msg);
                        }
                    } else {
                        UcCustomerVM.UcPhotoVM.SaveFile(__customerRid.ToString(), base.UpdateUserRid ?? 0);
                        Run_CloseCommand(PopupResultType.Success);
                    }
                }
            } else {
                Run_CloseCommand(PopupResultType.Success);
            }
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
        }
        #endregion

        #region private function
        //public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        //    //if (_obj.AuthByUserRID != null) __authByUserRID = _obj.AuthByUserRID;
        //    //    if (_obj.SkipIVRAuthByUserRID != null) __skipIVRAuthByUserRID = _obj.SkipIVRAuthByUserRID;
        //    //    if (!String.IsNullOrEmpty(_obj.Remark)) __remark = _obj.Remark;
        //    //    if (!String.IsNullOrEmpty(_obj.CancelRemark)) __cancelRemark = _obj.CancelRemark;
        //    //    if (!String.IsNullOrEmpty(_obj.RecByCName)) __recByCName = _obj.RecByCName;
        //    //    if (_obj.CustomerRid != null) __customerRid = _obj.CustomerRid;
        //}
        #endregion
    }
}
