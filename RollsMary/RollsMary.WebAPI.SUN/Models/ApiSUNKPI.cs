using Newtonsoft.Json;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUNKPI.Models {

    #region Request Models 
   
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
        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "AgentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "AgentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "AgentNickName")]
        public string wAgentNickName { get; set; }

        [JsonProperty(PropertyName = "MDBossCName")]
        public string wMDBossCName { get; set; }

        [JsonProperty(PropertyName = "MDBossNickName")]
        public string wMDBossNickName { get; set; }

        [JsonProperty(PropertyName = "AccountType")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "StayArea")]
        public string wStayArea { get; set; }

        [JsonProperty(PropertyName = "Language")]
        public string wLanguage { get; set; }

        [JsonProperty(PropertyName = "FollowTeam")]
        public string wFollowTeam { get; set; }

        [JsonProperty(PropertyName = "ActivePeriodInDays")]
        public int wActivePeriodInDays { get; set; }

        [JsonProperty(PropertyName = "LatestCompCName")]
        public string wLatestCompCName { get; set; }

        [JsonProperty(PropertyName = "LatestInDateTime")]
        public DateTime wLatestInDateTime { get; set; }

        //[JsonProperty(PropertyName = "IsCurMth")]
        //public string wIsCurMth { get; set; }

        //[JsonProperty(PropertyName = "IsLost")]
        //public string wIsLost { get; set; }


    }

    public class GetAgentMarkerDataModel {
        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "AgentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "AgentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "AgentNickName")]
        public string wAgentNickName { get; set; }

        [JsonProperty(PropertyName = "RefNo")]
        public string wRefNo { get; set; }

        [JsonProperty(PropertyName = "Amount")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "AmountHKD")]
        public decimal wAmountHKD { get; set; }

        [JsonProperty(PropertyName = "CurrCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "CurMthSetAmt")]
        public decimal wCurMthSetAmt { get; set; }

        [JsonProperty(PropertyName = "CurMthSetAmtHKD")]
        public decimal wCurMthSetAmtHKD { get; set; }

        [JsonProperty(PropertyName = "OutStandingAmt")]
        public decimal wOutStandingAmt { get; set; }

        [JsonProperty(PropertyName = "OutStandingAmtHKD")]
        public decimal wOutStandingAmtHKD { get; set; }

        [JsonProperty(PropertyName = "CheckOutDateTime")]
        public DateTime wCheckOutDateTime { get; set; }

        [JsonProperty(PropertyName = "LatestReturnDateTime")]
        public DateTime wLatestReturnDateTime { get; set; }

        [JsonProperty(PropertyName = "Status")]
        public string wStatus { get; set; }

        //[JsonProperty(PropertyName = "IsCurMthIOU")]
        //public string wIsCurMthIOU { get; set; }

        //[JsonProperty(PropertyName = "IsCurMthRTN")]
        //public string wIsCurMthRTN { get; set; }
    }

    public class GetAgentSummaryDetailDataModel {
        [JsonProperty(PropertyName = "TotalCommAmt")]
        public decimal wTotalCommAmt { get; set; }

        [JsonProperty(PropertyName = "CommM_Rate")]
        public decimal wCommM_Rate { get; set; }

        [JsonProperty(PropertyName = "CommM_Amt")]
        public decimal wCommM_Amt { get; set; }

        [JsonProperty(PropertyName = "CommM_Win_Amt")]
        public decimal wCommM_Win_Amt { get; set; }

        [JsonProperty(PropertyName = "CommM_Loss_Amt")]
        public decimal wCommM_Loss_Amt { get; set; }

        [JsonProperty(PropertyName = "CommC_Rate")]
        public decimal wCommC_Rate { get; set; }

        [JsonProperty(PropertyName = "wCommC_Amt")]
        public decimal CommC_Amt { get; set; }

        [JsonProperty(PropertyName = "CommC_Win_Amt")]
        public decimal wCommC_Win_Amt { get; set; }

        [JsonProperty(PropertyName = "CommC_Loss_Amt")]
        public decimal wCommC_Loss_Amt { get; set; }

        [JsonProperty(PropertyName = "TotalSettleMRate")]
        public decimal wTotalSettleMRate { get; set; }

        [JsonProperty(PropertyName = "MarkerAmt")]
        public decimal wMarkerAmt { get; set; }

        [JsonProperty(PropertyName = "SettleMarkerAmt")]
        public decimal wSettleMarkerAmt { get; set; }

        [JsonProperty(PropertyName = "TotalActiveRate")]
        public decimal TotalActiveRate { get; set; }

        [JsonProperty(PropertyName = "ActiveRate")]
        public decimal wActiveRate { get; set; }

        [JsonProperty(PropertyName = "ActiveCount")]
        public decimal wActiveCount { get; set; }

        [JsonProperty(PropertyName = "LossRate")]
        public decimal wLossRate { get; set; }

        [JsonProperty(PropertyName = "LossCount")]
        public decimal wLossCount { get; set; }

        [JsonProperty(PropertyName = "AgentCount")]
        public decimal wAgentCount { get; set; }

    }






    #endregion

}

