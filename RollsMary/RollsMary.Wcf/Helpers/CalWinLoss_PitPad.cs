using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Data.Infos.Place;
using RollsMary.Data.RequestModels.PitPad;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Wcf {

    public sealed class CalWinLoss_PitPad {
        PitPadInfo _info = new PitPadInfo();

        public string GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, ref decimal pCapitalRemarkAmt, ref decimal pLeaveRemarkAmt, ref decimal pCapialCashAmt) {
            string _msg = String.Empty;
            pCapitalRemarkAmt = decimal.Zero;
            pLeaveRemarkAmt = decimal.Zero;
            pCapialCashAmt = decimal.Zero;
            string capitalRemarkStr = "";
            string leaveRemarkStr = "";
            string[] _cashAmtType = { "CA", "WC", "C", "CC" };

            string _wInputType = pCapitalRemarkChangeList == null ? "" : pCapitalRemarkChangeList.Select(s => s.wInputType).FirstOrDefault();
            List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
            GetRemarkRt _gr = new GetRemarkRt { pCustWinLossTranRID = pCustWinLossRID, pRemarkType = "", pInputType = _wInputType, bPageSize = 99999, bPageNum = 1 };
            _lst = _info.GetRemark(_gr, ref _msg);

            foreach (GetRemark_PLACEResult remarkData in pCapitalRemarkChangeList) {
                if (remarkData.wIsAddCapital == 'Y' && remarkData.wRemarkType == "CAPITAL" && remarkData.RecordState != "D") {
                    if (_cashAmtType.Contains(remarkData.wAmtType)) {
                        pCapialCashAmt += remarkData.wAmt;
                    }
                    pCapitalRemarkAmt += remarkData.wAmt;
                    capitalRemarkStr += (string.IsNullOrEmpty(capitalRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
                }
            }
            foreach (GetRemark_PLACEResult remarkData in pLeaveRemarkChangeList) {
                if (remarkData.wRemarkType == "LEAVE" && remarkData.RecordState != "D") {
                    pLeaveRemarkAmt += remarkData.wAmt;
                    leaveRemarkStr += (string.IsNullOrEmpty(leaveRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
                }
            }
            foreach (GetRemark_PLACEResult remarkData in _lst) {
                if (remarkData.wIsAddCapital == 'Y' && remarkData.wRemarkType == "CAPITAL" && pCapitalRemarkChangeList.Count == 0) {
                    if (_cashAmtType.Contains(remarkData.wAmtType)) {
                        pCapialCashAmt += remarkData.wAmt;
                    }
                    pCapitalRemarkAmt += remarkData.wAmt;
                    capitalRemarkStr += (string.IsNullOrEmpty(capitalRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
                } else if (remarkData.wRemarkType == "LEAVE" && pLeaveRemarkChangeList.Count == 0) {
                    pLeaveRemarkAmt += remarkData.wAmt;
                    leaveRemarkStr += (string.IsNullOrEmpty(leaveRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
                }
            }
            return Lang.txtOutSite + "(" + leaveRemarkStr + ")\r\n- " + Lang.txtCapital + Lang.btnSetType + "(" + capitalRemarkStr + ")";
        }

        public string GetWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, ref decimal winLossAmt) {
            List<GetCustWinLossTranByCustomerResult> _custWinLossLst = new List<GetCustWinLossTranByCustomerResult>();
            _custWinLossLst = GetCustWinLossTranByCustomer(pRelateCustWLTranRID, pCustWinLossRID, pRollTranNo);
            Amount10kConvertor _convertor = new Amount10kConvertor();
            string custWinLossStr = "";
            foreach (GetCustWinLossTranByCustomerResult winLossResult in _custWinLossLst) {
                if (winLossResult.RowID != pCustWinLossRID) {
                    winLossAmt += (decimal)winLossResult.wWinLoss;
                    custWinLossStr += (string.IsNullOrEmpty(custWinLossStr) ? "" : " + ") + "(" + winLossResult.wDate.ToString("dd/MM/yyyy") + ") " + string.Format(ConstantString.STR_AMT_FORMAT_SMS, (decimal)_convertor.Convert(winLossResult.wWinLoss, null, null, null));
                }
            }
            return Lang.global_txtLastWinLoss + "(" + custWinLossStr + ")";
        }

        public List<GetCustWinLossTranByCustomerResult> GetCustWinLossTranByCustomer(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo) {
            string _msg = String.Empty;
            long CustWLRID = (pRelateCustWLTranRID == 0 ? pCustWinLossRID : pRelateCustWLTranRID);

            List<GetCustWinLossTranByCustomerResult> _custWinLossLst = _info.GetCustWinLossTranByCustomer(new GetCustWinLossTranByCustomerRt() { pRollTranNo = pRollTranNo, pRowID = CustWLRID, pCustomerRid = 0 }, ref _msg);
            _custWinLossLst = _custWinLossLst.Where(s => s.RowID == CustWLRID || s.wRelateCustWLTranRID == CustWLRID).ToList();

            return _custWinLossLst;
        }

        public decimal CalWinLossAmt(long pCustWinLossRID, long pRelateCustWLTranRID, string pRollTranNo, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList) {
            decimal thisWinLoss = decimal.Zero;
            decimal __capitalRemarkAmt = decimal.Zero;
            decimal __leaveRemarkAmt = decimal.Zero;
            decimal __capitalCashAmt = decimal.Zero;
            decimal totalWinLoss = decimal.Zero;
            Amount10kConvertor _convertor = new Amount10kConvertor();
            GetCapitalLeaveAmt(pCustWinLossRID, pCapitalRemarkChangeList, pLeaveRemarkChangeList, ref __capitalRemarkAmt, ref __leaveRemarkAmt, ref __capitalCashAmt);
            GetWinLossAmt(pRelateCustWLTranRID, pCustWinLossRID, pRollTranNo, ref totalWinLoss);
            decimal convertWinLoss = (decimal)_convertor.Convert(totalWinLoss, null, null, null);
            thisWinLoss = __leaveRemarkAmt - (__capitalRemarkAmt + convertWinLoss);
            return thisWinLoss;
        }
    }
}