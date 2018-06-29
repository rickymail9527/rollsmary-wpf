using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel.Popup {

    public class PopupPayCommOpenTranRequestViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__settleRemarkComplexDtlVM != null) {
                SettleRemarkComplexDtlVM.ActionAfterOnChild_Closed -= OnSettleRemarkComplexDtlChild_Closed;
                __settleRemarkComplexDtlVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPayCommOpenTranRequestViewModel>(TypeKey);
        }

        private bool __isCentralLogin = false;
        private ISettlementRepository __repository;

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { Set(() => AgentCodeIn, ref __agentCodeIn, value); }
        }

        private string __cageCodeIn;
        public string CageCodeIn {
            get { return __cageCodeIn; }
            set { Set(() => CageCodeIn, ref __cageCodeIn, value); }
        }

        private int? __compNo;
        public int? CompNo {
            get { return __compNo; }
            set { Set(() => CompNo, ref __compNo, value); }
        }

        private bool __isShowSettleRemarkComplexDtlVM = false;
        public bool IsShowSettleRemarkComplexDtlVM {
            get { return __isShowSettleRemarkComplexDtlVM; }
            set { Set(() => IsShowSettleRemarkComplexDtlVM, ref __isShowSettleRemarkComplexDtlVM, value); }
        }

        private List<GetSettleLocationPeriodResult> __PeriodLst;
        public List<GetSettleLocationPeriodResult> PeriodLst { get { return __PeriodLst; } set { Set(() => PeriodLst, ref __PeriodLst, value); } }

        private ICommand __printCommand;
        public ICommand PrintCommand {
            get {
                if (__printCommand == null) {
                    __printCommand = new RelayCommand<object>((param) => Print(param));
                }
                return __printCommand;
            }
        }

        private SettleRemarkComplexDtlViewModel __settleRemarkComplexDtlVM;
        public SettleRemarkComplexDtlViewModel SettleRemarkComplexDtlVM {
            get { return __settleRemarkComplexDtlVM; }
            set { Set(() => SettleRemarkComplexDtlVM, ref __settleRemarkComplexDtlVM, value); }
        }

        private DataList<GetSettleTranMthForOpenTranRequestResult> __settleTranMthForOpenTranRequestLst;
        public DataList<GetSettleTranMthForOpenTranRequestResult> SettleTranMthForOpenTranRequestLst {
            get { return __settleTranMthForOpenTranRequestLst; }
            set { Set(() => SettleTranMthForOpenTranRequestLst, ref __settleTranMthForOpenTranRequestLst, value); }
        }

        public PopupPayCommOpenTranRequestViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
        }

        private DateTime GetLastMthEndPeriod(string pLocationGrp = "ALL", string pSettleLineGrp = "") {
            string _itemCode = LoginInfo.wLineGrp == "" ? "MTHEND_READYPERIOD" : "MTHEND_READYPERIOD" + "_" + pSettleLineGrp;
            var _item = PeriodLst.Where(q => q.wLocationGrp == pLocationGrp && q.wItemCode == _itemCode).FirstOrDefault();
            if (_item == null) {
                return DateTime.MinValue;
            } else {
                return Convert.ToDateTime(_item.wYearMth.Insert(4, "-") + "-01");
            }
        }

        private async Task GetSettleTranForOpenTranRequest() {
            DateTime __lastMthEndPeriod = GetLastMthEndPeriod();
            string _yearMthFrom = __lastMthEndPeriod.AddMonths(__isCentralLogin ? -6 : -3).ToString(ConstantString.STR_DATE_YEARMTH);
            string _yearMthTo = LoginInfo.wInputDate.Value.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);

            IsBusy = true;
            try {
                GetSettleTranMthForOpenTranRequestRt _rt = new GetSettleTranMthForOpenTranRequestRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pYearMthFrom = _yearMthFrom,
                    pYearMthTo = _yearMthTo
                };
                GetSettleTranMthForOpenTranRequestRp _rp = await __repository.GetSettleTranMthForOpenTranRequest(_rt);

                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    SettleTranMthForOpenTranRequestLst = new DataList<GetSettleTranMthForOpenTranRequestResult>(_rp.wLst);
                } else {
                    if (SettleTranMthForOpenTranRequestLst != null) {
                        SettleTranMthForOpenTranRequestLst.Clear();
                    }
                    ShowMessage(DialogType.Caution, Lang.global_msgNoRecord);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async Task LoadPeriod() {
            var _rtn = await __repository.GetSettleLocationPeriod(LoginInfo.wLineGrp, "ALL");
            if (_rtn.msg == "OK") {
                PeriodLst = new List<GetSettleLocationPeriodResult>(_rtn.wLst);
            }
        }

        private async void LoadData() {
            await LoadPeriod();
            await GetSettleTranForOpenTranRequest();
        }

        private async void Print(object param) {
            IsBusy = true;
            try {
                if (param != null && param is GetSettleTranMthForOpenTranRequestResult) {
                    DateTime __lastMthEndPeriod = GetLastMthEndPeriod("ALL", (param as GetSettleTranMthForOpenTranRequestResult).wSettleLineGrp);
                    if (__isCentralLogin && (__lastMthEndPeriod) <= Convert.ToDateTime((param as GetSettleTranMthForOpenTranRequestResult).wYearMth.Insert(4, "-") + "-01").AddMonths(2))
                        __isCentralLogin = false;

                    var _rtn = await __repository.GetAgentSummary_IOUStatus((param as GetSettleTranMthForOpenTranRequestResult).wAgentCodeIn, "N");

                    if (_rtn.msg == "OK") {
                        decimal _IOUExpireAmount = (decimal)(_rtn.wLst.Where(q => q.wTranType == "").FirstOrDefault().wIOUExpireAmount ?? 0);

                        if (SettleRemarkComplexDtlVM != null) {
                            SettleRemarkComplexDtlVM.ActionAfterOnChild_Closed -= OnSettleRemarkComplexDtlChild_Closed;
                        }

                        SettleRemarkComplexDtlVM = new SettleRemarkComplexDtlViewModel(__repository);
                        SettleRemarkComplexDtlVM.PageActionType = ActionType.EDIT;
                        SettleRemarkComplexDtlVM.ParamIn = new SettleRemarkComplexModel {
                            bActionType = ActionType.EDIT,
                            bData = param,
                            bFunctionCd = this.FunctionCd,
                            AgentCodeIn = (param as GetSettleTranMthForOpenTranRequestResult).wAgentCodeIn,
                            RecByCName = !string.IsNullOrEmpty((param as GetSettleTranMthForOpenTranRequestResult).wRecByCName) ? (param as GetSettleTranMthForOpenTranRequestResult).wRecByCName : string.Empty,
                            Remark = !string.IsNullOrEmpty((param as GetSettleTranMthForOpenTranRequestResult).wRemark) ? (param as GetSettleTranMthForOpenTranRequestResult).wRemark : string.Empty,
                            LocationGrp = "",
                            UpdByUserRid = LoginInfo.wUserRid.Value,
                            Commission = (param as GetSettleTranMthForOpenTranRequestResult).wRealCommissionCutoffHKD ?? 0,
                            IOUExpireAmount = _IOUExpireAmount,
                            IsCentralLogin = __isCentralLogin,
                            YearMth = (param as GetSettleTranMthForOpenTranRequestResult).wYearMth,
                            Guid = (param as GetSettleTranMthForOpenTranRequestResult).wGuid
                        };
                        SettleRemarkComplexDtlVM.Preload();
                        SettleRemarkComplexDtlVM.ActionAfterOnChild_Closed -= OnSettleRemarkComplexDtlChild_Closed;
                        SettleRemarkComplexDtlVM.ActionAfterOnChild_Closed += OnSettleRemarkComplexDtlChild_Closed;
                    }
                    IsShowSettleRemarkComplexDtlVM = true;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void Preload() {
            if (ParamIn != null) {
                AgentCodeIn = ParamIn.bAgentCodeIn;
                CompNo = ParamIn.bCompNo;
                CageCodeIn = ParamIn.bCageCodeIn;

                __isCentralLogin = (CompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;

                LoadData();
            }

            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST;
            TitleName = Lang.typePopupPayCommOpenTranRequest_Core;
            base.Set_ViewModel();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand(SettleTranMthForOpenTranRequestLst == null || SettleTranMthForOpenTranRequestLst.Count() == 0);
        }

        public override void Run_PreviewCommand() {
            if (SettleRemarkComplexDtlVM != null) {
                SettleRemarkComplexDtlVM.Run_PreviewCommand();
            }
            base.Run_PreviewCommand();
        }

        private async void OnSettleRemarkComplexDtlChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                if (pRtn is SettleRemarkComplexModel) {
                    var _obj = pRtn as SettleRemarkComplexModel;
                    var _data = _obj.bData as GetSettleTranMthForOpenTranRequestResult;
                    _data.wStatus = 'C';
                    _data.wUpdBy = _obj.UpdByUserRid;

                    if (LoginInfo.wLineGrp == "") {
                        this.SendSMS(_obj);

                        IsShowSettleRemarkComplexDtlVM = false;
                        SettleRemarkComplexDtlVM.ActionAfterOnChild_Closed -= OnSettleRemarkComplexDtlChild_Closed;
                        SettleRemarkComplexDtlVM = null;
                        await GetSettleTranForOpenTranRequest();
                    }

                    if (_obj.bActionType == ActionType.EDIT) {
                        PrintAndSave(_obj.bActionType.ToString(), _data);

                        //if (_data.wIOUAmt > 0 || _data.wIOUPenaltyAmt > 0) {
                        //    CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new Base.Model.FinancialCentreModel {
                        //        bAgentCodeIn = _data.wAgentCodeIn,
                        //        pDisplayType = FinancialDisplayType.ALL,
                        //        bType = "SETTLEPAID"
                        //    }, true, ActionType.NONE, false);
                        //}
                    }
                }
            }
        }

        private void SendSMS(SettleRemarkComplexModel pResult) {
            string _smsType = "";
            switch (pResult.bActionType) {
                case ActionType.EDIT:
                    _smsType = SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX;
                    break;

                default:
                    _smsType = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX;
                    break;
            }

            var _data = pResult.bData as GetSettleTranComplexLstResult;
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = pResult.AgentCodeIn;
            _smsModel.SMSType = _smsType;
            _smsModel.MainCompNo = LoginInfo.wCompNo;
            _smsModel.ActionType = 'I';
            //_smsModel.RowID = _data.RowID ?? 0;
            _smsModel.pGuid = pResult.Guid;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);

            BaseSetSMS(smsModelList);
        }

        private void PrintAndSave(string actionType, GetSettleTranMthForOpenTranRequestResult _data) {
            string __reportName = "rSalaryComplex2";
            //Only Print report
            if (_data.wStatus == 'C') {
                string strExtend = "";

                if (string.Compare(_data.wYearMth, "201604") >= 0 && SysInfo.GetLoginInfoSysParam("Use_New_Statement", "") == "Y") {
                    __reportName = "rSalaryStatement";

                    strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=&" +
                                              "pLocationGrp={7}&pTryRunMode={8}&" +
                                              "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}&pIsIncludeRewards={16}",
                                      __reportName,
                                      _data.wAgentCodeIn,
                                      _data.wYearMth,
                                      LoginInfo.wCompNo,
                                      LoginInfo.wLineGrp,
                                      _data.wUpdBy,
                                      "N",
                                      "ALL",
                                      "N",
                                      "Y",
                                      "Y",
                                      "Y",
                                      "Y",
                                      "Y",
                                      LoginInfo.wPrintoutLang,
                                      "",
                                      "N"
                                      );
                } else {
                    __reportName = string.Compare(_data.wYearMth, "201512") >= 0 ? "rSalaryComplex2" : "rSalaryComplex";
                    strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=&" +
                                              "pLocationGrp={7}&pTryRunMode={8}&" +
                                              "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}",
                                      __reportName,
                                      _data.wAgentCodeIn,
                                      _data.wYearMth,
                                      LoginInfo.wCompNo,
                                      LoginInfo.wLineGrp,
                                      _data.wUpdBy,
                                      "N",
                                      "ALL",
                                      "N",
                                      "Y",
                                      "Y",
                                      "Y",
                                      "Y",
                                      "Y",
                                      LoginInfo.wPrintoutLang,
                                      ""
                                      );
                }

                Call_ActiveReport(strExtend, base.FunctionCd);
            }
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, Lang.typeSETTLETRANCOMPLEXLST_Core + Lang.global_Salary, true, null, "", "", null);
                    _grp = await __repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new CustomException(Lang.global_msgNoRecord);
                        }
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, Lang.typeSETTLETRANCOMPLEXLST_Core + Lang.global_Salary, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }
    }
}