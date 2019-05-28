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
        [JsonProperty(PropertyName = "usrRid")]
        public long? pUsrID { get; set; }
        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }
        [JsonProperty(PropertyName = "searchKey")]
        public string pSearchKey { get; set; }
        [JsonProperty(PropertyName = "pageNum")]
        public int pPageNum { get; set; }
        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }

    public class GetAgentMarkerRt {
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }
        [JsonProperty(PropertyName = "searchKey")]
        public string pSearchKey { get; set; }
        [JsonProperty(PropertyName = "pageNum")]
        public int pPageNum { get; set; }
        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }

    }

    public class GetAgentSummaryDetailRt {
        [JsonProperty(PropertyName = "usrRid")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }

    }

    public class GetHistoricalMarkerSumbyAgentnYearRt {
        [JsonProperty(PropertyName = "usrRid")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "year")]
        public string pYear { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    #endregion

    #region Response Models
    public class GenTokenRp : SUNKPIApiResponseBase {
        // guid encrypted by client public key
        // ie. decrpt by client private key
        //[JsonProperty(PropertyName = "cypher_token")]
        //public string cypher_token { get; set; }
        [JsonProperty(PropertyName = "token")]
        public string token { get; set; }
    }

    public class GetAgentInLostRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "InLost_In")]
        public List<GetAgentInLostDataModel> wLst_In { get; set; } //本月入場

        [JsonProperty(PropertyName = "InLost_CreditRollNonStd")]
        public List<GetAgentInLostDataModel> wLst_CreditRollNonStd { get; set; } //本月轉碼不達標

        [JsonProperty(PropertyName = "InLost_NotIn")]
        public List<GetAgentInLostDataModel> wLst_NotIn { get; set; } //本月無入場 - 準備流失 (今個月無入場 + < 30日冇入場 + 特批戶口)

        [JsonProperty(PropertyName = "InLost_PreLost1")]
        public List<GetAgentInLostDataModel> wLst_PreLost1 { get; set; } //本月無入場-30 - 59日流失

        [JsonProperty(PropertyName = "InLost_PreLost2")]
        public List<GetAgentInLostDataModel> wLst_PreLost2 { get; set; } //本月無入場-60 - 89日流失

        [JsonProperty(PropertyName = "InLost_Lost")]
        public List<GetAgentInLostDataModel> wLst_Lost { get; set; } //本月無入場-90日以上流失
    }

    public class GetAgentMarkerRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "Marker")]
        public List<GetAgentMarkerDataModel> wLst { get; set; } //全部
    }

    public class GetAgentSummaryDetailRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "Data")]
        public List<GetAgentSummaryDetailDataModel> wLst { get; set; } //全部
    }

    public class GetHistoricalMarkerSumbyAgentnYearRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "Result")]
        public List<HistoricalMarkerSumbyAgentnYearModel> wLst { get; set; } //全部
    }

    public class GetMDTeamListRp : SUNKPIApiResponseBase {
        [JsonProperty(PropertyName = "wType")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "wManager")]
        public List<GetMDTeamManagerListDataModel> wManager { get; set; }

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

        [JsonProperty(PropertyName = "wThreeMthRolling")]
        public decimal wThreeMthRolling { get; set; }

        [JsonProperty(PropertyName = "wThreeMthTtlCredit")]
        public decimal wThreeMthTtlCredit { get; set; }

        [JsonProperty(PropertyName = "wCreditRollingRatio")]
        public decimal wCreditRollingRatio { get; set; }

        [JsonProperty(PropertyName = "wLatestCapital")]
        public decimal wLatestCapital { get; set; }

        [JsonProperty(PropertyName = "wLatestRolling")]
        public decimal wLatestRolling { get; set; }

        [JsonProperty(PropertyName = "wLatestWinLoss")]
        public decimal wLatestWinLoss { get; set; }

        [JsonProperty(PropertyName = "wIsBossSpecial")]
        public string wIsBossSpecial { get; set; }

        //[JsonProperty(PropertyName = "wIsCurMth")]
        //public string wIsCurMth { get; set; }

        //[JsonProperty(PropertyName = "wIsLost")]
        //public string wIsLost { get; set; }


    }

    public class DataMissAgentModel {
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

        [JsonProperty(PropertyName = "wDetailRemark")]
        public string wDetailRemark { get; set; }

        [JsonProperty(PropertyName = "wFollowTeam")]
        public string wFollowTeam { get; set; }

        [JsonProperty(PropertyName = "wFollowMember")]
        public string wFollowMember { get; set; }

        [JsonProperty(PropertyName = "wMissAgentRollHKD")]
        public decimal wMissAgentRollHKD { get; set; }
    }

    public class DataReturnMRatioModel {
        [JsonProperty(PropertyName = "wStart")]
        public string wStart { get; set; }

        [JsonProperty(PropertyName = "wEnd")]
        public string wEnd { get; set; }

        [JsonProperty(PropertyName = "wCurrReturnMAmt")]
        public decimal wCurrReturnMAmt { get; set; }

        //[JsonProperty(PropertyName = "wRate_CurrReturnM")]
        //public decimal wRate_CurrReturnM { get; set; }

        [JsonProperty(PropertyName = "wTtlReturnMAmt")]
        public decimal wTtlReturnMAmt { get; set; }

        [JsonProperty(PropertyName = "wRate_TtlReturnM")]
        public decimal wRate_TtlReturnM { get; set; }

        [JsonProperty(PropertyName = "wOutstadingM")]
        public decimal wOutstadingM { get; set; }

        [JsonProperty(PropertyName = "wRate_OutsadingM")]
        public decimal wRate_OutsadingM { get; set; }

        [JsonProperty(PropertyName = "wTotalMAmt")]
        public decimal wTotalMAmt { get; set; }
    }

    public class GetAgentMarkerDataModel {
        [JsonProperty(PropertyName = "wRecordType")]
        public string wRecordType { get; set; }

        [JsonProperty(PropertyName = "wCommAmt")]
        public decimal wCommAmt { get; set; }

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

        [JsonProperty(PropertyName = "wOutStandingComm")]
        public decimal wOutStandingComm { get; set; }

        [JsonProperty(PropertyName = "wCheckOutDateTime")]
        public DateTime? wCheckOutDateTime { get; set; }

        [JsonProperty(PropertyName = "wYear")]
        public string wYear { get; set; } // wCheckOutDateTime 的年份

        [JsonProperty(PropertyName = "wLatestReturnDateTime")]
        public DateTime? wLatestReturnDateTime { get; set; }

        [JsonProperty(PropertyName = "wStatus")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "wIsCurMthIOU")]
        public string wIsCurMthIOU { get; set; } // Non nullable 

        [JsonProperty(PropertyName = "wIsCurMthRTN")]
        public string wIsCurMthRTN { get; set; } // Non nullable
    }

    public class GetAgentSummaryDetailDataModel {
        [JsonProperty(PropertyName = "wTotalCommAmt")]
        public decimal wTotalCommAmt { get; set; } //業績(1)

        [JsonProperty(PropertyName = "wTotalCommAmtRate")]
        public decimal wTotalCommAmtRate { get; set; } //業績%(1)

        [JsonProperty(PropertyName = "wCommM_Rate")]
        public decimal wCommM_Rate { get; set; } //M數%(2)

        [JsonProperty(PropertyName = "wCommM_RateColor")]
        public string wCommM_RateColor { get; set; }

        [JsonProperty(PropertyName = "wCommM_Amt")]
        public decimal wCommM_Amt { get; set; } //M業績(2)

        [JsonProperty(PropertyName = "wCashRoleCommAmt")]
        public decimal wCashRoleCommAmt { get; set; } //Cash(本月)佣金

        [JsonProperty(PropertyName = "wRate_CashRoleCommAmt")]
        public decimal wRate_CashRoleCommAmt { get; set; } //Cash(本月)佣金率

        [JsonProperty(PropertyName = "wCommM_Amt_Cur")]
        public decimal wCommM_Amt_Cur { get; set; } //回M(本月)佣金

        [JsonProperty(PropertyName = "wRate_CommM_Amt_Cur")]
        public decimal wRate_CommM_Amt_Cur { get; set; } //回M(本月)佣金率

        [JsonProperty(PropertyName = "wCommM_Amt_Old")]
        public decimal wCommM_Amt_Old { get; set; } //回M(上月)佣金

        [JsonProperty(PropertyName = "wRate_CommM_Amt_Old")]
        public decimal wRate_CommM_Amt_Old { get; set; } //回M(上月)佣金率

        [JsonProperty(PropertyName = "wCommM_Win_Amt")]
        public decimal wCommM_Win_Amt { get; set; } //M業績上(4)

        [JsonProperty(PropertyName = "wCommM_Loss_Amt")]
        public decimal wCommM_Loss_Amt { get; set; } //M業績下(4)

        [JsonProperty(PropertyName = "wCommC_Rate")]
        public decimal wCommC_Rate { get; set; } //現金%(2)

        [JsonProperty(PropertyName = "wCommC_Amt")]
        public decimal wCommC_Amt { get; set; } //現金業績(2)

        [JsonProperty(PropertyName = "wCommC_Win_Amt")]
        public decimal wCommC_Win_Amt { get; set; } //現金業績上(4)

        [JsonProperty(PropertyName = "wCommC_Loss_Amt")]
        public decimal wCommC_Loss_Amt { get; set; } //現金業績下(4)

        [JsonProperty(PropertyName = "wTotalSettleMRate")]
        public decimal wTotalSettleMRate { get; set; } //回M% (1)

        [JsonProperty(PropertyName = "wCommC_RateColor")]
        public string wCommC_RateColor { get; set; }

        [JsonProperty(PropertyName = "wOutStandingAmt")]
        public decimal wOutStandingAmt { get; set; }  //未回M

        [JsonProperty(PropertyName = "wOutStandingComm")]
        public decimal wOutStandingComm { get; set; }  //未回M佣

        [JsonProperty(PropertyName = "wMarkerAmt")]
        public decimal wMarkerAmt { get; set; } //本月出 (2)

        [JsonProperty(PropertyName = "wSettleMarkerAmt")]
        public decimal wSettleMarkerAmt { get; set; } //本月回 (2)

        [JsonProperty(PropertyName = "wTotalActiveRate")]
        public decimal wTotalActiveRate { get; set; } //開發比例 (1)

        [JsonProperty(PropertyName = "wActiveRate")]
        public decimal wActiveRate { get; set; } //開工率% (3)

        [JsonProperty(PropertyName = "wActiveRateColor")]
        public string wActiveRateColor { get; set; }

        [JsonProperty(PropertyName = "wActiveCount")]
        public decimal wActiveCount { get; set; } //開工戶 (X)


        [JsonProperty(PropertyName = "wLossRate")]
        public decimal wLossRate { get; set; } //流失率%

        [JsonProperty(PropertyName = "wLossRateColor")]
        public string wLossRateColor { get; set; } //流失率%


        [JsonProperty(PropertyName = "wLossCount")]
        public decimal wLossCount { get; set; } //流失戶 (X)

        [JsonProperty(PropertyName = "wAgentCount")]
        public decimal wAgentCount { get; set; } //總戶口 (X)

        [JsonProperty(PropertyName = "wCommByType")] //業績(數類)
        public List<CommByDataModel> wCommByType { get; set; }

        [JsonProperty(PropertyName = "wCommByLocation")] //業績(地區)
        public List<CommByDataModel> wCommByLocation { get; set; }

        [JsonProperty(PropertyName = "wCommM")] //M現比例
        public List<CommByDataModel> wCommM { get; set; }

        [JsonProperty(PropertyName = "wActiveList")] //開發比例
        public List<ActiveDataModel> wActiveList { get; set; }

        [JsonProperty(PropertyName = "wCreditRatioTargetRate")]
        public decimal wCreditRatioTargetRate { get; set; } //批額倍數不達標%

        [JsonProperty(PropertyName = "wCreditRatioTargetRateColor")]
        public string wCreditRatioTargetRateColor { get; set; } //批額倍數不達標%

        [JsonProperty(PropertyName = "wCreditRatioTargetCount")]
        public decimal wCreditRatioTargetCount { get; set; } //批額倍數不達標戶 (X)

        [JsonProperty(PropertyName = "wFinalRoleCommAmt")]
        public decimal wFinalRoleCommAmt { get; set; }   //現級佣

        [JsonProperty(PropertyName = "wNextActiveCount")]
        public decimal wNextActiveCount { get; set; }  //下級開工

        [JsonProperty(PropertyName = "wNextLossCount")]
        public decimal wNextLossCount { get; set; }   //下級流失

        [JsonProperty(PropertyName = "wNextTotalActiveRate")]
        public decimal wNextTotalActiveRate { get; set; }  //下級開發%

        [JsonProperty(PropertyName = "wNextFinalRoleCommAmt")]
        public decimal wNextFinalRoleCommAmt { get; set; }  //下級佣

        [JsonProperty(PropertyName = "wAgentMiss")] //客戶資料
        public List<AgentMissDataModel> wAgentMiss { get; set; }

        [JsonProperty(PropertyName = "wMarkerDtlLst")] //Marker Dtl List
        public List<GetAgentMarkerDataModel> wMarkerDtlLst { get; set; }

        [JsonProperty(PropertyName = "wMarkerHdrLst")] //Marker Header List
        public List<GetAgentMarkerDataModel> wMarkerHdrLst { get; set; }

        [JsonProperty(PropertyName = "wDataMissAgentLst")] //Marker Header List
        public List<DataMissAgentModel> wDataMissAgentLst { get; set; }

        [JsonProperty(PropertyName = "wReturnMRatio")] //Marker Header List
        public List<DataReturnMRatioModel> wReturnMRatio { get; set; }

        [JsonProperty(PropertyName = "wRollingCNYRatio")] //人民幣/ 其他(非人民幣)的業績Bar Chart (人民幣轉碼比例)
        public List<YTACNYRatioModel> wRollingCNYRatio { get; set; }

        [JsonProperty(PropertyName = "wRollingYTARatio")] //營運 / 其他(非營運) 的業績Bar Chart (轉碼比例)
        public List<YTACNYRatioModel> wRollingYTARatio { get; set; }

        [JsonProperty(PropertyName = "wRollingCNYRatioAgentLst")]
        public List<RollingCNYRatioAgentModel> wRollingCNYRatioAgentLst { get; set; }

        [JsonProperty(PropertyName = "wRollingYTARatioAgentLst")]
        public List<RollingYTARatioAgentModel> wRollingYTARatioAgentLst { get; set; }

        [JsonProperty(PropertyName = "wHistoricalMarkerSumbyYearLst")]
        public List<HistoricalMarkerSumbyYearModel> wHistoricalMarkerSumbyYearLst { get; set; }

        [JsonProperty(PropertyName = "wHistoricalMarkerSumbyAgentnYearLst")]
        public List<HistoricalMarkerSumbyAgentnYearModel> wHistoricalMarkerSumbyAgentnYearLst { get; set; }

    }

    public class KPIRequestContent {
        //Required fields
        [JsonProperty(PropertyName = "requestDt")]
        public DateTime pRequestDt { get; set; }
        [JsonProperty(PropertyName = "usrRid")]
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

        [JsonProperty(PropertyName = "wCommWinAmt")]
        public decimal wCommWinAmt { get; set; }

        [JsonProperty(PropertyName = "wCommLossAmt")]
        public decimal wCommLossAmt { get; set; }

        [JsonProperty(PropertyName = "wCommAmt_HKD")]
        public decimal wCommAmt_HKD { get; set; }

        [JsonProperty(PropertyName = "wCommAmt_CNY")]
        public decimal wCommAmt_CNY { get; set; }
    }

    public class YTACNYRatioModel {
        [JsonProperty(PropertyName = "wHeader")]
        public string wHeader { get; set; }

        [JsonProperty(PropertyName = "wRollingAmtHKD")]
        public decimal wRollingAmtHKD { get; set; }

        [JsonProperty(PropertyName = "wCount")]
        public int wCount { get; set; }

        [JsonProperty(PropertyName = "wRate")]
        public decimal wRate { get; set; }
    }

    public class ActiveDataModel {
        [JsonProperty(PropertyName = "wHeader")]
        public string wHeader { get; set; }

        [JsonProperty(PropertyName = "wRate")]
        public decimal wRate { get; set; }

        [JsonProperty(PropertyName = "wCommAmt")]
        public decimal wCommAmt { get; set; }

        [JsonProperty(PropertyName = "wColor")]
        public string wColor { get; set; }
    }

    public class AgentMissDataModel {
        [JsonProperty(PropertyName = "wHeader")]
        public string wHeader { get; set; }

        [JsonProperty(PropertyName = "wRate")]
        public decimal wRate { get; set; }

        [JsonProperty(PropertyName = "wRollAmt")]
        public decimal wRollAmt { get; set; }

        [JsonProperty(PropertyName = "wColor")]
        public string wColor { get; set; }

        [JsonProperty(PropertyName = "wCount")]
        public decimal wCount { get; set; }
    }

    public abstract class RollingRatioAgentModel {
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
        public DateTime? wLatestInDateTime { get; set; }

        [JsonProperty(PropertyName = "wIsBossSpecial")]
        public string wIsBossSpecial { get; set; }

        [JsonProperty(PropertyName = "wOtherRollingAmt")]
        public decimal wOtherRollingAmt { get; set; }

    }

    public class RollingCNYRatioAgentModel : RollingRatioAgentModel {
        [JsonProperty(PropertyName = "wCNYRollingAmt")]
        public decimal wCNYRollingAmt { get; set; }

        [JsonProperty(PropertyName = "wCNYRollingRatio")]
        public decimal wCNYRollingRatio { get; set; }

        [JsonProperty(PropertyName = "wIsCNYRolling")]
        public string wIsCNYRolling { get; set; }
    }

    public class RollingYTARatioAgentModel : RollingRatioAgentModel {
        [JsonProperty(PropertyName = "wYTARollingAmt")]
        public decimal wYTARollingAmt { get; set; }

        [JsonProperty(PropertyName = "wYTARollingRatio")]
        public decimal wYTARollingRatio { get; set; }

        [JsonProperty(PropertyName = "wIsYTARolling")]
        public string wIsYTARolling { get; set; }
    }

    public class HistoricalMarkerSumbyYearModel {
        [JsonProperty(PropertyName = "wHeader")]
        public string wHeader { get; set; }

        [JsonProperty(PropertyName = "wCommAmt")]
        public decimal wCommAmt { get; set; }

        [JsonProperty(PropertyName = "wOutMarkerAmt")]
        public decimal wOutMarkerAmt { get; set; }

        [JsonProperty(PropertyName = "wMarkerSum")]
        public decimal wMarkerSum { get; set; }

        [JsonProperty(PropertyName = "wRate")]
        public decimal wRate { get; set; }
    }

    public class HistoricalMarkerSumbyAgentnYearModel {
        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wAgentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "wAgentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "wAgentNickName")]
        public string wAgentNickName { get; set; }

        [JsonProperty(PropertyName = "wAmountHKD")]
        public decimal wAmountHKD { get; set; }

        [JsonProperty(PropertyName = "wOutStandingAmtHKD")]
        public decimal wOutStandingAmtHKD { get; set; }

        [JsonProperty(PropertyName = "wOutStandingComm")]
        public decimal wOutStandingComm { get; set; }
    }


    public class GetMDTeamManagerListDataModel {

        [JsonProperty(PropertyName = "wCName_Manager")]
        public string wCName_Manager { get; set; }

        [JsonProperty(PropertyName = "wADAccount")]
        public string wADAccount { get; set; }

        [JsonProperty(PropertyName = "wUsrRId")]
        public string wUsrRId { get; set; }

        [JsonProperty(PropertyName = "wTeamList")]

        public List<GetMDTeamListDataModel> wTeamList { get; set; }
    }



    public class GetMDTeamListDataModel {

        [JsonProperty(PropertyName = "wTeam")]
        public string wTeam { get; set; }

        [JsonProperty(PropertyName = "Leader")]
        public List<GetMDTeamMemberListDataModel> wTeamLeaderList { get; set; }

        [JsonProperty(PropertyName = "wTeamMemberList")]
        public List<GetMDTeamMemberListDataModel> wTeamMemberList { get; set; }

    }



    public class GetMDTeamMemberListDataModel {

        [JsonProperty(PropertyName = "wCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "wADAccount")]
        public string wADAccount { get; set; }

        [JsonProperty(PropertyName = "wUsrRId")]
        public string wUsrRId { get; set; }

    }
    #endregion


}
