using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Data.Infos.Place;
using RollsMary.Data.RequestModels.Place;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Wcf {

    public sealed class CalWinLoss {
        PlaceInfo _info = new PlaceInfo();

        public string GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, ref decimal pCapitalRemarkAmt, ref decimal pLeaveRemarkAmt, ref decimal pCapialCashAmt, bool pIsOffline = false) {
            string _msg = String.Empty;
            pCapitalRemarkAmt = decimal.Zero;
            pLeaveRemarkAmt = decimal.Zero;
            pCapialCashAmt = decimal.Zero;
            string capitalRemarkStr = "";
            string leaveRemarkStr = "";
            string[] _cashAmtType = { "CA", "WC", "C", "CC" };

            string _wInputType = pCapitalRemarkChangeList == null ? "" : pCapitalRemarkChangeList.Select(s => s.wInputType).FirstOrDefault();
            List<Task> _taskLst = new List<Task>();
            List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
            List<GetRemark_PLACEResult> _lstOffline = new List<GetRemark_PLACEResult>();
            GetRemarkRt _gr = new GetRemarkRt { pCustWinLossTranRID = pCustWinLossRID, pRemarkType = "", pInputType = _wInputType, bPageSize = 99999, bPageNum = 1 };
            //_lst = _info.GetRemark(_gr, ref _msg);
            _taskLst.Add(Task.Run(() => _info.GetRemark(_gr, ref _msg)));

            // Start RollsMary 3.5 offline merging data...
            if (pIsOffline) {
                _gr.bIsOffline = pIsOffline;
                _taskLst.Add(Task.Run(() => _info.GetRemark(_gr, ref _msg)));
            }

            Task.WaitAll(_taskLst.ToArray());

            _lst = ((Task<List<GetRemark_PLACEResult>>)_taskLst[0]).Result;

            if (pIsOffline) {
                _lstOffline = ((Task<List<GetRemark_PLACEResult>>)_taskLst[1]).Result;

                if (_lst != null && _lst.Count() > 0) {
                    _lst = _lst.Union(_lstOffline).OrderBy(q => q.wDate).OrderByDescending(q => q.wSeqNo).ToList();
                }
            }
            // End RollsMary 3.5 offline merging data...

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

        public string GetWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, ref decimal winLossAmt, bool pIsOffline = false) {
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

        public List<GetCustWinLossTranByCustomerResult> GetCustWinLossTranByCustomer(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, bool pIsOffline = false) {
            string _msg = String.Empty;
            long CustWLRID = (pRelateCustWLTranRID == 0 ? pCustWinLossRID : pRelateCustWLTranRID);

            GetCustWinLossTranByCustomerRt _rt = new GetCustWinLossTranByCustomerRt() { pRollTranNo = pRollTranNo, pRowID = CustWLRID, pCustomerRid = 0 };
            List<Task> _taskLst = new List<Task>();
            List<GetCustWinLossTranByCustomerResult> _custWinLossLst = new List<GetCustWinLossTranByCustomerResult>();
            List<GetCustWinLossTranByCustomerResult> _custWinLossLstOffline = new List<GetCustWinLossTranByCustomerResult>();
            _taskLst.Add(Task.Run(() => _info.GetCustWinLossTranByCustomer(_rt, ref _msg)));

            // Start RollsMary 3.5 offline merging data...            
            if (pIsOffline) {
                _rt.bIsOffline = pIsOffline;
                _taskLst.Add(Task.Run(() => _info.GetCustWinLossTranByCustomer(_rt, ref _msg)));
            }
            Task.WaitAll(_taskLst.ToArray());

            _custWinLossLst = ((Task<List<GetCustWinLossTranByCustomerResult>>)_taskLst[0]).Result;

            if (pIsOffline) {
                _custWinLossLstOffline = ((Task<List<GetCustWinLossTranByCustomerResult>>)_taskLst[1]).Result;

                if (_custWinLossLst != null && _custWinLossLst.Count() > 0) {
                    _custWinLossLst = _custWinLossLst.Union(_custWinLossLstOffline).ToList();
                }
            }
            // End RollsMary 3.5 offline merging data...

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