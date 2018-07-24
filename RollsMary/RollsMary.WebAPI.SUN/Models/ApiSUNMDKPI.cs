using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUNMDKPI.Models {

    #region Request Models 

    public class GenTokenRt {
        // Datetime encrypted by server public key
        // ie. decrpt by server private key
        [JsonProperty(PropertyName = "cypher")]
        public string pCypher { get; set; }
    }

    public class GetAgentInLostRt {
        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }
    }

    public class GetAgentMarkerRt {
        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

    }

    public class GetAgentSummaryDetailRt {
        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

    }



    #endregion

    #region Response Models
    public class GenTokenRp : SUNKPIApiResponseBase {
        // guid encrypted by client public key
        // ie. decrpt by client private key
        [JsonProperty(PropertyName = "cypher_token")]
        public string cypher_token { get; set; }
    }

    public class GetAgentInLostRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "InLost_In")]
        public List<GetAgentInLostDataModel> wLst_In { get; set; } //本月入場

        [JsonProperty(PropertyName = "InLost_NotIn")]
        public List<GetAgentInLostDataModel> wLst_NotIn { get; set; } //本月無入場

        [JsonProperty(PropertyName = "InLost_Lost")]
        public List<GetAgentInLostDataModel> wLst_Lost { get; set; } //本月流失
    }

    public class GetAgentMarkerRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "Marker")]
        public List<GetAgentMarkerDataModel> wLst { get; set; } //全部
    }

    public class GetAgentSummaryDetailRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "Data")]
        public List<GetAgentSummaryDetailDataModel> wLst { get; set; } //全部
    }



    #endregion

    #region Data Models

    public class SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }

    public class GetAgentInLostDataModel {
        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wAgentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "wAgentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "wAgentNickName")]
        public string wAgentNickName { get; set; }

        [JsonProperty(PropertyName = "wMDBossCName")]
        public string wMDBossCName { get; set; }

        [JsonProperty(PropertyName = "wMDBossNickName")]
        public string wMDBossNickName { get; set; }

        [JsonProperty(PropertyName = "wAccountType")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "wStayArea")]
        public string wStayArea { get; set; }

        [JsonProperty(PropertyName = "wLanguage")]
        public string wLanguage { get; set; }

        [JsonProperty(PropertyName = "wFollowTeam")]
        public string wFollowTeam { get; set; }

        [JsonProperty(PropertyName = "wFollowMember")]
        public string wFollowMember { get; set; }

        [JsonProperty(PropertyName = "wActivePeriodInDays")]
        public int wActivePeriodInDays { get; set; }

        [JsonProperty(PropertyName = "wLatestCompCName")]
        public string wLatestCompCName { get; set; }

        [JsonProperty(PropertyName = "wLatestInDateTime")]
        public DateTime wLatestInDateTime { get; set; }

        //[JsonProperty(PropertyName = "wIsCurMth")]
        //public string wIsCurMth { get; set; }

        //[JsonProperty(PropertyName = "wIsLost")]
        //public string wIsLost { get; set; }


    }

    public class GetAgentMarkerDataModel {
        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wAgentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "wAgentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "wAgentNickName")]
        public string wAgentNickName { get; set; }

        [JsonProperty(PropertyName = "wRefNo")]
        public string wRefNo { get; set; }

        [JsonProperty(PropertyName = "wAmount")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "wAmountHKD")]
        public decimal wAmountHKD { get; set; }

        [JsonProperty(PropertyName = "wCurrCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "wCurMthSetAmt")]
        public decimal wCurMthSetAmt { get; set; }

        [JsonProperty(PropertyName = "wCurMthSetAmtHKD")]
        public decimal wCurMthSetAmtHKD { get; set; }

        [JsonProperty(PropertyName = "wOutStandingAmt")]
        public decimal wOutStandingAmt { get; set; }

        [JsonProperty(PropertyName = "wOutStandingAmtHKD")]
        public decimal wOutStandingAmtHKD { get; set; }

        [JsonProperty(PropertyName = "wCheckOutDateTime")]
        public DateTime? wCheckOutDateTime { get; set; }

        [JsonProperty(PropertyName = "wLatestReturnDateTime")]
        public DateTime? wLatestReturnDateTime { get; set; }

        [JsonProperty(PropertyName = "wStatus")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "wIsCurMthIOU")]
        public string wIsCurMthIOU { get; set; }

        [JsonProperty(PropertyName = "wIsCurMthRTN")]
        public string wIsCurMthRTN { get; set; }
    }

    public class GetAgentSummaryDetailDataModel {
        [JsonProperty(PropertyName = "wTotalCommAmt")]
        public decimal wTotalCommAmt { get; set; }

        [JsonProperty(PropertyName = "wTotalCommAmtRate")]
        public decimal wTotalCommAmtRate { get; set; }

        [JsonProperty(PropertyName = "wCommM_Rate")]
        public decimal wCommM_Rate { get; set; }

        [JsonProperty(PropertyName = "wCommM_Amt")]
        public decimal wCommM_Amt { get; set; }

        [JsonProperty(PropertyName = "wCommM_Win_Amt")]
        public decimal wCommM_Win_Amt { get; set; }

        [JsonProperty(PropertyName = "wCommM_Loss_Amt")]
        public decimal wCommM_Loss_Amt { get; set; }

        [JsonProperty(PropertyName = "wCommC_Rate")]
        public decimal wCommC_Rate { get; set; }

        [JsonProperty(PropertyName = "wCommC_Amt")]
        public decimal wCommC_Amt { get; set; }

        [JsonProperty(PropertyName = "wCommC_Win_Amt")]
        public decimal wCommC_Win_Amt { get; set; }

        [JsonProperty(PropertyName = "wCommC_Loss_Amt")]
        public decimal wCommC_Loss_Amt { get; set; }

        [JsonProperty(PropertyName = "wTotalSettleMRate")]
        public decimal wTotalSettleMRate { get; set; }

        [JsonProperty(PropertyName = "wMarkerAmt")]
        public decimal wMarkerAmt { get; set; }

        [JsonProperty(PropertyName = "wSettleMarkerAmt")]
        public decimal wSettleMarkerAmt { get; set; }

        [JsonProperty(PropertyName = "wTotalActiveRate")]
        public decimal wTotalActiveRate { get; set; }

        [JsonProperty(PropertyName = "wActiveRate")]
        public decimal wActiveRate { get; set; }

        [JsonProperty(PropertyName = "wActiveCount")]
        public decimal wActiveCount { get; set; }

        [JsonProperty(PropertyName = "wLossRate")]
        public decimal wLossRate { get; set; }

        [JsonProperty(PropertyName = "wLossCount")]
        public decimal wLossCount { get; set; }

        [JsonProperty(PropertyName = "wAgentCount")]
        public decimal wAgentCount { get; set; }

        [JsonProperty(PropertyName = "wCommByType")]
        public List<CommByDataModel> wCommByType { get; set; }

        [JsonProperty(PropertyName = "wCommByLocation")]
        public List<CommByDataModel> wCommByLocation { get; set; }
    }

    public class KPIRequestContent {
        //Required fields
        [JsonProperty(PropertyName = "requestDt")]
        public DateTime pRequestDt { get; set; }
        [JsonProperty(PropertyName = "usrId")]
        public long pUsrID { get; set; }
        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

        //Optional Field for future
        [JsonProperty(PropertyName = "ip")]
        public string pIp { get; set; }
    }

    public class CommByDataModel {
        [JsonProperty(PropertyName = "wHeader")]
        public string wHeader { get; set; }

        [JsonProperty(PropertyName = "wRate")]
        public decimal wRate { get; set; }

        [JsonProperty(PropertyName = "wCommAmt")]
        public decimal wCommAmt { get; set; }

        [JsonProperty(PropertyName = "wColor")]
        public string wColor { get; set; }



    }

    #endregion

}

