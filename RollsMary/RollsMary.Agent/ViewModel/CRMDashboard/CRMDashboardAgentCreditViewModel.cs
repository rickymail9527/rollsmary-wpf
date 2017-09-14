using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentCreditViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (__UcAgentLabelMDViewModel != null) {
                __UcAgentLabelMDViewModel.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentCreditViewModel>(TypeKey);
        }

        private Service.IAgentRepository __repository;

        public CRMDashboardAgentCreditViewModel(Service.IAgentRepository rp) {
            __repository = rp;
        }

        #region Command


        #endregion

        #region getter and setter

        private string __agentCodeIn;
        public string AgentCodeIn { get { return __agentCodeIn; } set { __agentCodeIn = value; } }
        private bool __IsCreditStatus_V2Busy;

        public bool IsCreditStatus_V2Busy {
            get { return __IsCreditStatus_V2Busy; }
            set { Set(() => IsCreditStatus_V2Busy, ref __IsCreditStatus_V2Busy, value); }
        }

        private string __CreditStatusItemV2 = "ALL";

        public string CreditStatusItemV2 {
            get { return __CreditStatusItemV2; }
            set {
                Set(() => CreditStatusItemV2, ref __CreditStatusItemV2, value);
                Load_AgentSummary_CreditInfo_V2(this.AgentCodeIn);
            }
        }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTCREDIT;
                }
                return __UcAgentLabelMDViewModel;
            }
        }

        private ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result> __agentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result>();
        public ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result> AgentSummaryCredit_Summary_UpLv_V2 { get { return __agentSummaryCredit_Summary_UpLv_V2; } set { Set(() => AgentSummaryCredit_Summary_UpLv_V2, ref __agentSummaryCredit_Summary_UpLv_V2, value); } }


        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();



        #endregion

        #region private function


        public async void Load_AgentSummary_CreditInfo_V2(string pAgentCodeIn) {
            IsCreditStatus_V2Busy = true;
            try {
                AgentCodeIn = pAgentCodeIn;
                string _wAgentCodeIn = pAgentCodeIn;

                Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt = new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = 'Y', pCreditType = CreditStatusItemV2.First() };

                Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Rp _u = await GetAgentSummaryCredit_UpLvl_V2Async(_pRt);

                AgentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result>(_u.wLst);

                AgentSummaryCredit_Summary_UpLv_V2.Where(x => x.wAgentCodeIn.Equals(_wAgentCodeIn)).FirstOrDefault(x => x.wShowRemarkBtn = false);

            } catch (Exception) {
                AgentSummaryCredit_Summary_UpLv_V2 = null;

                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditStatus_V2Busy = false;
            }
        }

        private Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode
            });
        }

        private Base.BaseService.GetAgentSummaryCredit_IOUPenalty_V2Rp Call_GetAgentSummaryCredit_IOUPenalty_V2(string pAgentCodeIn, char pIsUpAgent, string pMType) {
            var rt = new Base.BaseService.GetAgentSummaryCredit_IOUPenalty_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pMType = pMType
            };
            return GetAgentSummaryCredit_IOUPenalty_V2(rt);
        }

        public override void Pop_Page(object pValue) {
            base.Pop_Page(pValue);

            switch (UcPopUpControlObject.pPage) {
                #region Credit Popup
                case "PopPaymentMethod":
                    GetAgentSummary_PaymentSolutionRp _agentSummary_PaymentSolutionRp =
                                __repository.GetAgentSummary_PaymentSolution(new GetAgentSummary_PaymentSolutionRt() {
                                    pAgentCodeIn = AgentCodeIn
                                });
                    if (_agentSummary_PaymentSolutionRp.msg == "OK") {
                        UcPopUpControlObject.pObject = _agentSummary_PaymentSolutionRp.wLst.ToList();
                        PopUp_page(UcPopUpControlObject);
                    }
                    break;
                case "Dev_PopCS_RemarkForAgent":
                case "Dev_PopCS_RemarkForAgentUpLevel":
                    GetAgentRemarkHistoryRp _agentRemarkHistoryRp = __repository.GetAgentRemarkHistoryList(new GetAgentRemarkHistoryRt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCompNo = LoginInfo.wCompNo,
                        pUserRid = LoginInfo.wUserRid ?? 0,
                        pForFunc = "",
                        pLocation = ""
                    });

                    //var curCreditControlV2_AgentCodeIn = UcPopUpControlObject.pValue;

                    var _AgentRemarkResult = new List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>();

                    if (_agentRemarkHistoryRp.mLst != null) {
                        var mLst = _agentRemarkHistoryRp.mLst.ToList();
                        mLst.ForEach(e => _AgentRemarkResult.Add(e.CastWithPropertyNames<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>()));
                    }

                    if (UcPopUpControlObject.pValue != this.AgentCodeIn && UcPopUpControlObject.pPage == "Dev_PopCS_RemarkForAgent")
                        UcPopUpControlObject.pPage = "Dev_PopCS_RemarkForAgentUpLevel_AgentSummary";

                    UcPopUpControlObject.pObject = _AgentRemarkResult;
                    PopUp_page(UcPopUpControlObject);

                    break;




                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    var dLst = GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_Sum > 0);
                    UcPopUpControlObject.pObject = new List<object>(dLst);
                    PopUp_page(UcPopUpControlObject);
                    break;
                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    var realOutstanding_OD_SumDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_OD_Sum > 0));
                    UcPopUpControlObject.pObject = realOutstanding_OD_SumDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;
                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":

                    var outstanding_NSettleDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_NSettle > 0));
                    UcPopUpControlObject.pObject = outstanding_NSettleDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;
                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    var outstanding_StoreDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_Store > 0));
                    UcPopUpControlObject.pObject = outstanding_StoreDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount":
                    #region PopCS_CI_FREEZE_Amount

                    var FREEZE_AmountDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pIsUpAgent = 'Y' }).wLst);
                    UcPopUpControlObject.pObject = FREEZE_AmountDataSet;
                    PopUp_page(UcPopUpControlObject);

                    #endregion PopCS_CI_FREEZE_Amount

                    break;

                case "Dev_PopCS_CI_FREEZE_Amount_p":

                    #region PopCS_CI_FREEZE_Amount_p



                    var FREEZE_Amount_pDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pIsUpAgent = 'N' }).wLst);
                    UcPopUpControlObject.pObject = FREEZE_Amount_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    #endregion PopCS_CI_FREEZE_Amount_p

                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":

                    #region PopCS_CI_EXPCREDITAMT_Amount_p

                    var EXPCREDITAMT_Amount_pDataSet = new List<object>(__repository.GetMonthlyInterest(new GetMonthlyInterestRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pStatus = "A" }).wLst.OrderBy(o => o.wAgentCode_Display).ThenByDescending(o => o.wCurDateTime));

                    UcPopUpControlObject.pObject = EXPCREDITAMT_Amount_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    #endregion PopCS_CI_EXPCREDITAMT_Amount_p

                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":


                    var SO_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "SO", "N").wLst);
                    UcPopUpControlObject.pObject = SO_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired_p":


                    var SO_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "SO", "N").wLst);
                    UcPopUpControlObject.pObject = SO_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":


                    var CREDITAMTU_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "IOU", "N").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":


                    var CREDITAMTU_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "IOU", "N").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":


                    var CASHTYPECH_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "CH", "N").wLst);

                    UcPopUpControlObject.pObject = CASHTYPECH_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOUExpired":


                    var SO_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "SO", "OD").wLst);
                    UcPopUpControlObject.pObject = SO_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOUExpired_p":


                    var SO_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "SO", "OD").wLst);
                    UcPopUpControlObject.pObject = SO_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":


                    var CREDITAMTU_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "IOU", "OD").wLst);
                    UcPopUpControlObject.pObject = CREDITAMTU_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":


                    var CREDITAMTU_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "IOU", "OD").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":


                    var CASHTYPECH_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "CH", "OD").wLst);

                    UcPopUpControlObject.pObject = CASHTYPECH_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOU":


                    var SO_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "SO", "ALL").wLst);

                    UcPopUpControlObject.pObject = SO_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOU_p":


                    var SO_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "SO", "ALL").wLst);

                    UcPopUpControlObject.pObject = SO_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU":


                    var CREDITAMTU_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "IOU", "ALL").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":


                    var CREDITAMTU_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "IOU", "ALL").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOU":

                    var CASHTYPECH_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "CH", "ALL").wLst);
                    UcPopUpControlObject.pObject = CASHTYPECH_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":


                    var FOREIGN_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "N").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":


                    var FOREIGN_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "N").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan":


                    var FOREIGN_IOUNotExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "N_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan_p":


                    var FOREIGN_IOUNotExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "N_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":


                    var OPERATE_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "N").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":


                    var OPERATE_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "N").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan":


                    var OPERATE_IOUNotExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "N_L").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan_p":


                    var OPERATE_IOUNotExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "N_L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired":


                    var FOREIGN_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "OD").wLst);

                    UcPopUpControlObject.pObject = FOREIGN_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":


                    var FOREIGN_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "OD").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":


                    var FOREIGN_IOUExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "OD_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":


                    var FOREIGN_IOUExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "OD_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired":


                    var OPERATE_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "OD").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":


                    var OPERATE_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "OD").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":


                    var OPERATE_IOUExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "OD_L").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":


                    var OPERATE_IOUExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "OD_L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU":


                    var FOREIGN_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "ALL").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU_p":


                    var FOREIGN_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "ALL").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":      // Loan


                    var FOREIGN_IOU_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":      // Loan


                    var FOREIGN_IOU_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":      // Loan


                    var FOREIGN_IOU_StoreDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "STORE").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_StoreDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":      // Loan


                    var FOREIGN_IOU_Store_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "STORE").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_Store_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":      // Loan


                    var FOREIGN_IOU_NSettleDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "F", "NS").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_NSettleDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":      // Loan


                    var FOREIGN_IOU_NSettle_DataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "F", "NS").wLst);

                    UcPopUpControlObject.pObject = FOREIGN_IOU_NSettle_DataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU":


                    var OPERATE_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "ALL").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU_p":


                    var OPERATE_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "ALL").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);




                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":      // Loan


                    var OPERATE_IOU_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":      // Loan


                    var OPERATE_IOU_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store":      // Loan


                    var OPERATE_IOU_StoreDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "STORE").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_StoreDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":      // Loan


                    var OPERATE_IOU_Store_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "STORE").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_Store_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":      // Loan


                    var OPERATE_IOU_NSettleDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'Y', "Y", "NS").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_NSettleDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":      // Loan


                    var OPERATE_IOU_NSettle_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(UcPopUpControlObject.pValue, 'N', "Y", "NS").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_NSettle_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "PopCS_CI_SO_Amount":

                    #region PopCS_CI_SO_Amount

                    GetAgentCapitalRp _PopCS_CI_SO_AmountData = __repository.GetAgentCapital(new GetByAgentCodeIn() { pAgentCodeIn = UcPopUpControlObject.pValue });
                    if (_PopCS_CI_SO_AmountData.wRecordCount > 0) {
                        UcPopUpControlObject.pObject = new List<object>(_PopCS_CI_SO_AmountData.wLst);
                        PopUp_page(UcPopUpControlObject);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopCS_CI_SO_Amount

                    break;

                case "PopCS_CI_M_Amount":

                    #region PopCS_CI_M_Amount

                    GetAgentSummary_MthInterestByCompRp _PopMthInterestByCompRp =
                        __repository.GetAgentSummary_MthInterestByComp(new GetAgentSummary_MthInterestByCompRt() {
                            pAgentCodeIn = UcPopUpControlObject.pValue
                        });

                    if (_PopMthInterestByCompRp.msg == "OK") {
                        if (_PopMthInterestByCompRp.wRecordCount > 0) {
                            UcPopUpControlObject.pObject = new List<object>(_PopMthInterestByCompRp.wLst);
                            PopUp_page(UcPopUpControlObject);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopMthInterestByCompRp.msg);
                    }

                    #endregion PopCS_CI_M_Amount

                    break;

                case "PopCS_CI_CREDITAMT_Amount":

                    #region PopCS_CI_CREDITAMT_Amount

                    GetAgentCredit_AgentSummaryRp _PopCS_CI_CREDITAMT_AmountData = __repository.GetAgentCredit_AgentSummary(new GetByAgentCodeIn() { pAgentCodeIn = UcPopUpControlObject.pValue });
                    if (_PopCS_CI_CREDITAMT_AmountData.wRecordCount > 0) {
                        UcPopUpControlObject.pObject = new List<object>(_PopCS_CI_CREDITAMT_AmountData.wLst);
                        PopUp_page(UcPopUpControlObject);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopCS_CI_CREDITAMT_Amount

                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty":
                    var wTTLIOUPenaltyDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "IOU").wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenaltyDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_F":
                    var wTTLIOUPenalty_FDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "F").wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenalty_FDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_Y":
                    var wTTLIOUPenalty_YDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "Y").wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenalty_YDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_wIOUPenalty":
                    var wIOUPenaltyDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "IOU").wLst);
                    UcPopUpControlObject.pObject = wIOUPenaltyDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_wIOUPenalty_F":
                    var wIOUPenalty_FDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "F").wLst);
                    UcPopUpControlObject.pObject = wIOUPenalty_FDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_wIOUPenalty_Y":
                    var wIOUPenalty_YDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "Y").wLst);
                    UcPopUpControlObject.pObject = wIOUPenalty_YDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;
                    #endregion Credit Popup
            }
        }

        #endregion
    }
}
