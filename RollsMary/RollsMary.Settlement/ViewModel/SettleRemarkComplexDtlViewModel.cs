using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Settlement.ViewModel {
    public class SettleRemarkComplexDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcAgentCodeVM != null) {
                _UcAgentCodeVM.Cleanup();
            }
            if (UcCustomerVM != null) {
                __UcCustomerVM.Cleanup();
            }
            if (UcCompanyVM != null) {
                _UcCompanyVM.Cleanup();
            }
            if (UcStoreCardVM != null) {
                _UcStoreCardVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleRemarkComplexDtlViewModel>(TypeKey);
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

        private string __agentCodeIn;
        private string __guid;
        private string __yearMth;
        private string __transferGuid;

        public SettleRemarkComplexDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEREMARKCOMPLEXDTL;
            //@@ModuleTitle = Lang.global_PopUpSettleRemark;
            TitleName = Lang.typeSettleRemarkComplexDtl_Core;
            base.Set_ViewModel();
        }


        #region getter and setter

        private GetSettleTranComplexLstResult __SettleTranResult;
        public GetSettleTranComplexLstResult SettleTranResult {
            get { return __SettleTranResult; }
            set {
                Set(() => SettleTranResult, ref __SettleTranResult, value);
            }
        }
        private ObservableCollection<GetSettleTranExpenseResult> __SettleTranExpenseResult;
        public ObservableCollection<GetSettleTranExpenseResult> SettleTranExpenseResult {
            get { return __SettleTranExpenseResult; }
            set {
                Set(() => SettleTranExpenseResult, ref __SettleTranExpenseResult, value);
            }
        }

        private GetSettleTranResult __NonComplexSettleTranResult;
        public GetSettleTranResult NonComplexSettleTranResult {
            get { return __NonComplexSettleTranResult; }
            set {
                Set(() => NonComplexSettleTranResult, ref __NonComplexSettleTranResult, value);
            }
        }

        private GetSettleTranMthForOpenTranRequestResult __SettleTranForOpenTranRequestResult;
        public GetSettleTranMthForOpenTranRequestResult SettleTranForOpenTranRequestResult {
            get { return __SettleTranForOpenTranRequestResult; }
            set {
                Set(() => SettleTranForOpenTranRequestResult, ref __SettleTranForOpenTranRequestResult, value);
            }
        }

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
                    __UcCustomerVM = new UcCustomerViewModel();
                }
                return __UcCustomerVM;
            }
        }

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd) { wIsEnabled = false };
                }
                return _UcAgentCodeVM;
            }
        }

        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.wIsEnabled = false;
                    _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return _UcCompanyVM;
            }
        }

        private UcAgentViewModel _UcStoreCardVM;
        public UcAgentViewModel UcStoreCardVM {
            get {
                //Load when using control
                if (_UcStoreCardVM == null) {
                    _UcStoreCardVM = new UcAgentViewModel(this.FunctionCd);
                    _UcStoreCardVM.wIsEnabled = false;
                    _UcStoreCardVM.IsShowAgentRemark = false;

                }
                return _UcStoreCardVM;
            }
        }

        private bool __IsStoreSettle;
        public bool IsStoreSettle {
            get { return __IsStoreSettle; }
            set {
                if (__IsStoreSettle != value) {
                    Set(() => IsStoreSettle, ref __IsStoreSettle, value);

                    UcStoreCardVM.wIsEnabled = value;

                    if (!value)
                        UcStoreCardVM.wAgentCodeIn = __agentCodeIn;
                }
            }
        }

        private bool __IsCurExpSettle;
        public bool IsCurExpSettle {
            get { return __IsCurExpSettle; }
            set {
                if (__IsCurExpSettle != value) {
                    Set(() => IsCurExpSettle, ref __IsCurExpSettle, value);

                    //   UcStoreCardVM.wIsEnabled = value;
                }
            }
        }

        private bool __IsAllowSettleCurExp;
        public bool IsAllowSettleCurExp {
            get { return __IsAllowSettleCurExp; }
            set {
                if (__IsAllowSettleCurExp != value) {
                    Set(() => IsAllowSettleCurExp, ref __IsAllowSettleCurExp, value);

                    //   UcStoreCardVM.wIsEnabled = value;
                }
            }
        }

        private Visibility __IsStoreVisibility = Visibility.Visible;
        public Visibility IsStoreVisibility {
            get { return __IsStoreVisibility; }
            set {
                if (__IsStoreVisibility != value) {
                    Set(() => IsStoreVisibility, ref __IsStoreVisibility, value);
                }
            }
        }
        private Visibility __IsSettleCurExpVisibility = Visibility.Visible;
        public Visibility IsSettleCurExpVisibility {
            get { return __IsSettleCurExpVisibility; }
            set {
                if (__IsSettleCurExpVisibility != value) {
                    Set(() => IsSettleCurExpVisibility, ref __IsSettleCurExpVisibility, value);
                }
            }
        }


        private string _wStoreType = "L";

        public string wStoreType {
            get { return _wStoreType; }
            set {
                Set(() => wStoreType, ref _wStoreType, value);

                UcCompanyVM.wIsEnabled = _wStoreType == "O";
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

        private Action<string, PopupResultType, ModelBase> __actionAfterOnChild_Closed;
        public Action<string, PopupResultType, ModelBase> ActionAfterOnChild_Closed {
            get { return __actionAfterOnChild_Closed; }
            set { Set(() => ActionAfterOnChild_Closed, ref __actionAfterOnChild_Closed, value); }
        }
        #endregion getter and setter

        private ObservableCollection<GetSettleTranMgmDtlResult> __SettleData;
        public ObservableCollection<GetSettleTranMgmDtlResult> SettleData { get { return __SettleData; } set { Set(() => SettleData, ref __SettleData, value); } }

        #region ICommand

        #endregion

        #region public function
        public override void Preload() {
            base.Preload();
            var m = ParamIn as SettleRemarkComplexModel;
            if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANCOMPLEXLST) {
                //TitleName = Lang.global_PopUpSettleRemark;
                __isSettleTranInstantCancelRemark = false;

                SettleTranResult = ParamIn.bData as GetSettleTranComplexLstResult;
                __Commission = m.Commission;
                __IOUExpireAmount = m.IOUExpireAmount;
                __isCentralLogin = m.IsCentralLogin;
            } else if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANLST) {
                __isSettleTranInstantCancelRemark = false;

                NonComplexSettleTranResult = ParamIn.bData as GetSettleTranResult;
                __Commission = m.Commission;
                __IOUExpireAmount = m.IOUExpireAmount;
                __isCentralLogin = m.IsCentralLogin;
            } else if (ParamIn.bFunctionCd == ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST) {
                __isSettleTranInstantCancelRemark = false;

                SettleTranForOpenTranRequestResult = ParamIn.bData as GetSettleTranMthForOpenTranRequestResult;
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
                IsStoreVisibility = Visibility.Collapsed;
                //SaveAndPrintContent = Lang.global_btnConfirmCancelPayoff;
            } else if (ParamIn.bActionType == ActionType.EDIT) {
                CancelRemarkVisibility = Visibility.Collapsed;

                Remark = m.Remark == null ? "" : m.Remark;

                UcCustomerVM.wGroup = "ST";
                UcCustomerVM.wAgentCodeIn = m.AgentCodeIn;
                UcCustomerVM.wCustCName = m.RecByCName == null ? "" : m.RecByCName;
                IsStoreVisibility = Visibility.Visible;
                //UcCustomerVM.wCustomerRID = 1000094272;//SettleTranResult.wCustomerRid;
                //spCustSearch.Visibility = Visibility.Visible;
                //spCustomerPhoto.Visibility = Visibility.Visible;
            }

            if (__IOUExpireAmount >= 100000) {
                OverdueVisibility = Visibility.Visible;
                IOUExpireAmountText = String.Format(Lang.global_msgWarnHasOverdueAmt, (__IOUExpireAmount / 10000).ToString(ConstantString.STR_AMT_FORMAT)) + Lang.txtHKD;
            }

            mSysTableModel rs = SysInfo.mSysTable.Where(q => q.wItemCode == "IS_ENABLE_MTHPAID_SETTLE_EXP").FirstOrDefault();

            //if (ParamIn.bFunctionCd == ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST) {
            //    UcAgentCodeVM.IsShowAgentRemark = false;
            //}

            if (rs != null && rs.wValue == "Y") {
                IsSettleCurExpVisibility = Visibility.Visible;
                LoadSettleTranExpense();

            } else
                IsSettleCurExpVisibility = Visibility.Collapsed;

            __agentCodeIn = m.AgentCodeIn;
            __yearMth = m.YearMth;
            __guid = m.Guid;
            __transferGuid = GenGuid("STP");

            this.GetSettleTranMgmDtl();
            this.DefaultInstantCard();

            IsAllowSettleCurExp = true;

            if (LoginInfo.wLineGrp == "") {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            } else {
                Set_CommandEnable(CommandLst.PreviewCommand, false);
            }
        }
        private async void LoadSettleTranExpense() {
            var m = ParamIn as SettleRemarkComplexModel;
            GetSettleTranExpenseRt _rt = new GetSettleTranExpenseRt() {
                pYearMth = LoginInfo.wYearMth,
                pAgentCodeIn = m.AgentCodeIn,
                pLineGrp = LoginInfo.wLineGrp
            };
            GetSettleTranExpenseRp rp = await _repository.GetSettleTranExpense(_rt);
            if (rp.wLst != null && rp.wLst.Count() > 0) {
                SettleTranExpenseResult = new ObservableCollection<GetSettleTranExpenseResult>(rp.wLst);
                if (SettleTranExpenseResult.FirstOrDefault().wIsAllowSettleExp == "N") {
                    IsAllowSettleCurExp = false;
                }
            } else {
                IsAllowSettleCurExp = false;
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
            if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANCOMPLEXLST) {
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
            } else if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANLST) {
                ParamOut = new SettleRemarkMessage() {
                    SkipIVRAuthByUserRID = base.UpdateAuthRid ?? 0, //TODO: SkipIVRAuthByUserRID
                    AuthByUserRID = base.UpdateAuthRid ?? 0,
                    UpdByUserRid = base.UpdateUserRid ?? 0,
                    Remark = __remark,
                    CancelRemark = __cancelRemark,
                    RecByCName = __recByCName,
                    CustomerRid = __customerRid,
                    bData = NonComplexSettleTranResult,
                    bActionType = ParamIn.bActionType
                };
            }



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
                        //_dataForCustomer.wCompNo = SettleTranResult.wCompNo;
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

        public override void Run_PreviewCommand() {
            Call_Preview();
            base.Run_PreviewCommand();
        }

        private async void GetSettleTranMgmDtl() {
            GetSettleTranMgmDtlRp _u = await _repository.GetSettleTranMgmDtlAsync(new GetSettleTranMgmDtlRt() { pYearMth = __yearMth, pAgentCodeIn = __agentCodeIn, pGuid = __guid });

            if (_u.wRecordCount > 0) {
                SettleData = new ObservableCollection<GetSettleTranMgmDtlResult>(_u.wLst);
                UcAgentCodeVM.wAgentCodeIn = _u.wLst.FirstOrDefault().wAgentCodeIn;
            } else {
                SettleData = new ObservableCollection<GetSettleTranMgmDtlResult>();
                UcAgentCodeVM.wAgentCodeIn = null;
            }
        }

        private async void DefaultInstantCard() {
            if (LoginInfo.wLineGrp != "")
                return;

            //GetInstantCardRp _u = await _repository.GetDefaultInstantCardByAgentCodeInAsync(new GetInstantCardRt() { pAgentCodeIn = __agentCodeIn });

            //if (!string.IsNullOrEmpty(_u.wAgentCodeIn))
            //    UcStoreCardVM.wAgentCodeIn = _u.wAgentCodeIn;

            if (!string.IsNullOrEmpty(__agentCodeIn))
                UcStoreCardVM.wAgentCodeIn = __agentCodeIn;
        }

        private void Call_Preview() {
            SettleComplexPreviewModel _spcm = new SettleComplexPreviewModel();

            if (PageActionType == ActionType.EDIT) {
                List<GetSettleTranMgmDtlResult> _tmpLst = new List<GetSettleTranMgmDtlResult>();
                if (LoginInfo.wLineGrp == "") {
                    UcCompanyModel _compData = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == UcCompanyVM.wCompNo).FirstOrDefault();

                    foreach (GetSettleTranMgmDtlResult _result in SettleData) {
                        _tmpLst.Add(new GetSettleTranMgmDtlResult() {
                            wAgentCodeIn = __IsStoreSettle ? UcStoreCardVM.wAgentCodeIn : _result.wAgentCodeIn,
                            wOrgAgentCodeIn = _result.wAgentCodeIn,
                            wLocationGrp = _result.wLocationGrp,
                            wCompNo = _result.wCompNo ?? 0,
                            wCageCodeIn = _result.wCageCodeIn,
                            wCurrCode = _result.wCurrCode,
                            wAmount = _result.wAmount ?? 0,
                            wRewards = _result.wRewards ?? 0,
                            wToLocationGrp = wStoreType == "L" ? _result.wToLocationGrp : _compData.wCurrCodeAvailable.Contains(_result.wCurrCode) ? _compData.wLocationGrp : _result.wToLocationGrp,
                            wToCompNo = wStoreType == "L" ? _result.wToCompNo : _compData.wCurrCodeAvailable.Contains(_result.wCurrCode) ? _compData.wCompNo : _result.wToCompNo,
                            wToCageCodeIn = wStoreType == "L" ? _result.wToCageCodeIn : _compData.wCurrCodeAvailable.Contains(_result.wCurrCode) ? _compData.wCageCodeIn : _result.wToCageCodeIn,
                            wToCurrCode = _result.wCurrCode,
                            wRateType = "" // no use now
                        });
                    }
                }

                _spcm.SettleTranMgmLst = _tmpLst;
                _spcm.Remark = Remark;
                _spcm.LineGrp = LoginInfo.wLineGrp;
                _spcm.Guid = __guid;
                _spcm.TryRun = 'Y';
                _spcm.StoreCard = __yearMth.Substring(2, 2) + "-" + __yearMth.Substring(4, 2);
                _spcm.SettleMth = __yearMth;
                _spcm.Depositor = string.IsNullOrEmpty(UcCustomerVM.wCustCName) ? UcAgentCodeVM.wAgentCName : UcCustomerVM.wCustCName;
                _spcm.CustomerRid = UcCustomerVM.wCustomerRID ?? 0;
                _spcm.IsSettleCurExp = IsCurExpSettle ? "Y" : "N";
                _spcm.TransferGuid = __transferGuid;


                if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANCOMPLEXLST) {
                    _spcm.CentralUpdBy = SettleTranResult.wCentralUpdBy;
                } else if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANLST) {
                    _spcm.CentralUpdBy = NonComplexSettleTranResult.wCentralUpdBy;
                } else if (ParamIn.bFunctionCd == ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST) {
                    _spcm.CentralUpdBy = SettleTranForOpenTranRequestResult.wCentralUpdBy;
                }


                _spcm.bAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;

                CreatePopup(typeof(View.SettleTranComplexPreviewView), "", _spcm, true, ActionType.EDIT);
            } else if (PageActionType == ActionType.DELETE) {
                string _settleTranRID = SettleData.FirstOrDefault().wRollBackRID;
                _spcm.Type = "SETTLE";
                _spcm.Remark = CancelRemark;
                _spcm.RollBackGUID = _settleTranRID;
                _spcm.TryRun = 'Y';
                _spcm.LineGrp = LoginInfo.wLineGrp;
                _spcm.bAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;

                CreatePopup(typeof(View.SettleTranComplexPreviewView), "", _spcm, true, ActionType.DELETE);
            }
        }
        #endregion

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANCOMPLEXLST) {
                ParamOut = new SettleRemarkComplexModel() {
                    AgentCodeIn = __agentCodeIn,
                    Guid = __guid,
                    bData = SettleTranResult,
                    bActionType = ParamIn.bActionType,
                    UpdByUserRid = (pRtn == null ? 0 : pRtn.bRowID)
                };

            } else if (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANLST) {
                ParamOut = new SettleRemarkComplexModel() {
                    AgentCodeIn = __agentCodeIn,
                    Guid = __guid,
                    bData = NonComplexSettleTranResult,
                    bActionType = ParamIn.bActionType,
                    UpdByUserRid = (pRtn == null ? 0 : pRtn.bRowID)
                };
            } else if (ParamIn.bFunctionCd == ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST) {
                ParamOut = new SettleRemarkComplexModel() {
                    AgentCodeIn = __agentCodeIn,
                    Guid = __guid,
                    bData = SettleTranForOpenTranRequestResult,
                    bActionType = ParamIn.bActionType,
                    UpdByUserRid = (pRtn == null ? 0 : pRtn.bRowID)
                };
            }


            if (ParamIn.bFunctionCd != ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST && pRtnType == PopupResultType.Success) {
                Run_CloseCommand(PopupResultType.Success);
            } else if (ParamIn.bFunctionCd == ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST && ActionAfterOnChild_Closed != null) {
                ActionAfterOnChild_Closed.Invoke(pFunctionCd, pRtnType, ParamOut);
            }
        }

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
