using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models {

    /// <summary>
    /// Base class for all models
    /// </summary>
    public class ModelBase {
        public object bData { get; set; }

        public object bPageActionType { get; set; }

        public ActionType bActionType { get; set; }

        public string bFunctionCd { get; set; }

        public string bAgentCodeIn { get; set; }

        public string bAgentCode { get; set; }

        public string bMsg { get; set; }

        public long bRowID { get; set; }

        public string bRefNo { get; set; }

        public BaseRt bRt { get; set; }

        public string bFlowCd { get; set; }

        public string bGuid { get; set; }

        public bool IsDirty { get; set; }

        public string bType { get; set; }

        public int bCompNo { get; set; }

        public string bCageCodeIn { get; set; }

        public long bRowID2 { get; set; }

        public bool bIsPrint { get; set; }

        public string bCurrCode { get; set; }

        public string bRefTable { get; set; }

        public dynamic bCreditMainType { get; set; }

        public string bEnquiryAgentCodeIn { get; set; }

    }
}
