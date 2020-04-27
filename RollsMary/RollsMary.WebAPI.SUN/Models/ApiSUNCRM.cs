using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models {

    [Serializable]
    [XmlRoot("ResultSet")]
    public class SUNApiResponseBase {

        //[JsonProperty(PropertyName = "ResponseCode")]
        //public string ResponseCode { get; set; }

        //[JsonProperty(PropertyName = "ErrorCode")]
        //public string ErrorCode { get; set; }

        [JsonProperty(PropertyName = "code")]
        public string Code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }
    }

    public class AgentcodeInLstModel : SUNApiResponseBase {
        public List<AgentcodeInLst> agent_list { get; set; }
        public AgentcodeInLstModel() {
            agent_list = new List<AgentcodeInLst>();
            Code = "";
            Message = "";
        }

    }

    public class AgentcodeInLst {

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agent_name")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_hidden_boss")]
        public string wMDBOSS_CName { get; set; }

        [JsonProperty(PropertyName = "is_responsible_agent")]
        public char wIsResponsibleAgent { get; set; }
    }

    #region GetAgentProfile

    public class GetAgentProfileModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentcode_display { get; set; }

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_name")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_nickname")]
        public string wNickName { get; set; }

        [JsonProperty(PropertyName = "agent_level")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "agent_level_name_tag")]
        public agent_level_name_tag wagent_level_name_tag { get; set; }

        [JsonProperty(PropertyName = "agent_identity_tag")]
        public agent_identity_tag wagent_identity_tag { get; set; }

        [JsonProperty(PropertyName = "agent_identity_detail_tag")]
        public agent_identity_detail_tag wagent_identity_detail_tag { get; set; }

        [JsonProperty(PropertyName = "agent_type_AP")]
        public string wAgentTypeAp { get; set; }

        [JsonProperty(PropertyName = "agent_type_tag")]
        public List<agent_type_tag> wagent_type_tag { get; set; }

        [JsonProperty(PropertyName = "has_direct_credit")]
        public char? wIsDirectCreditAcc { get; set; }

        [JsonProperty(PropertyName = "gender")]
        public char wSex { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string wlang1 { get; set; }

        [JsonProperty(PropertyName = "nationality")]
        public string wNationality { get; set; }

        [JsonProperty(PropertyName = "dob")]
        public DateTime? wBirthDate { get; set; }

        [JsonProperty(PropertyName = "account_registration_date")]
        public DateTime wCreateDate { get; set; }

        [JsonProperty(PropertyName = "is_new_registered")]
        public string wIsNewRegistered { get; set; }

        [JsonProperty(PropertyName = "related_accounts")]
        public string wRelationAc { get; set; }

        [JsonProperty(PropertyName = "last_HL_checkin_date")]
        public DateTime? wLastHLDate { get; set; }

        [JsonProperty(PropertyName = "agent_representative_list")]
        public List<agent_representative_list> wagent_representative_list { get; set; }

        [JsonProperty(PropertyName = "uplevel_agent_code_in")]
        public string wUpAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "uplevel_agent_code")]
        public string wUpAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "uplevel_agent_name")]
        public string wUpCName { get; set; }

        [JsonProperty(PropertyName = "uplevel_agent_nickname")]
        public string wUpNickName { get; set; }

        //
        [JsonProperty(PropertyName = "agent_hidden_boss")]
        public string wHiddenBoss { get; set; }

        [JsonProperty(PropertyName = "agent_hidden_boss_photo")]
        public byte[] wHiddenBossPhoto { get; set; }

        [JsonProperty(PropertyName = "agent_iou_contract_no")]
        public string wIOUContractNo { get; set; }

        public GetAgentProfileModel() {
            //agent_profile = new GetAgentProfileLst();
            Code = "";
            Message = "";
        }

    }

    public class agent_level_name_tag {
        [JsonProperty(PropertyName = "name")]
        public string wAccountTypeName { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wtxt_color { get; set; }

    }

    public class agent_identity_tag {
        [JsonProperty(PropertyName = "name")]
        public string wAccountTypeName { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wtxt_color { get; set; }

    }

    public class agent_identity_detail_tag {
        [JsonProperty(PropertyName = "name")]
        public string wAccountTypeName { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wtxt_color { get; set; }

    }

    public class agent_type_tag {
        [JsonProperty(PropertyName = "name")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wtxt_color { get; set; }

    }



    public class agent_representative_list {
        [JsonProperty(PropertyName = "team")]
        public string wTeamName { get; set; }

        [JsonProperty(PropertyName = "department")]
        public string wDeptName { get; set; }

        [JsonProperty(PropertyName = "members")]
        public List<members> wMembers { get; set; }

    }

    public class members {
        [JsonProperty(PropertyName = "name")]
        public string wUsrCName { get; set; }

        [JsonProperty(PropertyName = "phone")]
        public string wPhone { get; set; }

        [JsonProperty(PropertyName = "is_main_in_charge")]
        public char wIsMainInCharge { get; set; }

        [JsonProperty(PropertyName = "is_md_tran_follow")]
        public string wIsMDTranFollow { get; set; }

    }



    #endregion

    public class AgentImageModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "DocType")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "DocName")]
        public string wDocName { get; set; }

        [JsonProperty(PropertyName = "DocExtension")]
        public string wwDocExt { get; set; }

        [JsonProperty(PropertyName = "ImageBytes")]
        public System.Data.Linq.Binary wFileData { get; set; }

        public AgentImageModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentPerformanceModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_type_AP")]
        public string wAgentTypeAp { get; set; }

        [JsonProperty(PropertyName = "monthly_rolling_list")]
        public List<monthly_rolling_list> wmonthly_rolling_list { get; set; }

        [JsonProperty(PropertyName = "highest_rolling_HKD")]
        public decimal wHighestRollgHKD { get; set; }

        [JsonProperty(PropertyName = "avg_rolling_HKD")]
        public decimal wAvgRollingHKD { get; set; }

        [JsonProperty(PropertyName = "credit_rolling_ratio")]
        public decimal wCreditRollingRatio { get; set; }

        [JsonProperty(PropertyName = "active_period_in_days")]
        public decimal wActivePeriodInDays { get; set; }

        [JsonProperty(PropertyName = "winloss_ratio_all")]
        public decimal wWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "winloss_ratio_last_month")]
        public decimal wWinLossRatioLastMth { get; set; }

        [JsonProperty(PropertyName = "is_high_deposit_credit")]
        public string wIsHighDepositCredit { get; set; }

        [JsonProperty(PropertyName = "is_senior_account")]
        public string wIsSeniorAc { get; set; }

        [JsonProperty(PropertyName = "is_special_approved_credit")]
        public string wIsSPappCredit { get; set; }

        public AgentPerformanceModel() {
            Code = "";
            Message = "";
        }

    }

    public class monthly_rolling_list {

        [JsonProperty(PropertyName = "period")]
        public string wYearMth { get; set; }

        [JsonProperty(PropertyName = "rolling_amount_HKD")]
        public decimal wRollingHKD { get; set; }


    }

    public class AgentCreditModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "is_large_deposit")]
        public string wIsHighDeposit { get; set; }

        [JsonProperty(PropertyName = "commission_condition_tags")]
        public commission_condition_tags wcommission_condition_tags { get; set; }

        [JsonProperty(PropertyName = "credit_amount_HKD")]
        public decimal wTtlRealOutStanding { get; set; }

        [JsonProperty(PropertyName = "expired_credit_amount_HKD")]
        public decimal wTtlRealOutStanding_OD { get; set; }

        [JsonProperty(PropertyName = "non_expired_credit_amount_HKD")]
        public decimal wTtlRealOutStanding_N { get; set; }

        [JsonProperty(PropertyName = "credit_tags")]
        public List<credit_tags> wcredit_tags { get; set; }

        [JsonProperty(PropertyName = "preset_credit_amount_HKD")]
        public decimal preset_credit_amount_HKD { get; set; }

        public AgentCreditModel() {
            Code = "";
            Message = "";
        }

    }

    public class commission_condition_tags {
        [JsonProperty(PropertyName = "name")]
        public string wCommCondition { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wtxt_color { get; set; }

    }

    public class commission_condition_tags_v2 {
        [JsonProperty(PropertyName = "name")]
        public string wCommCondition { get; set; }

        [JsonProperty(PropertyName = "bgColor")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txtColor")]
        public string wtxt_color { get; set; }

    }

    public class credit_tags {

        [JsonProperty(PropertyName = "name")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wbg_color { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wtxt_color { get; set; }
    }

    public class AgentCheckinModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "active_period_in_days")]
        public int wActivePeriodInDays { get; set; }

        [JsonProperty(PropertyName = "avg_checkin_stay_in_days")]
        public int wAvgCheckinStayInDays { get; set; }

        [JsonProperty(PropertyName = "avg_checkin_amount_HKD")]
        public decimal wAvgCheckinAmountHKD { get; set; }

        [JsonProperty(PropertyName = "total_checkin_times")]
        public int wCheckinCnt { get; set; }

        [JsonProperty(PropertyName = "checkin_status_tags")]
        public List<checkin_status_tags> wcheckin_status_tags { get; set; }


        public AgentCheckinModel() {
            Code = "";
            Message = "";
        }

    }

    public class checkin_status_tags {
        [JsonProperty(PropertyName = "name")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wBGColor { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wTextColor { get; set; }

    }


    #region GetAgentGamingProducts
    public class GetAgentGamingProductsModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "product_dataset")]
        public List<product_dataset> wproduct_dataset { get; set; }

        [JsonProperty(PropertyName = "product_detail_dataset")]
        public List<product_detail_dataset> wproduct_detail_dataset { get; set; }

    }

    public class product_dataset {
        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "has_location")]
        public char wHasLocation { get; set; }

        [JsonProperty(PropertyName = "has_CNY")]
        public char wHasCNY { get; set; }


        [JsonProperty(PropertyName = "has_APlay")]
        public char wHasAPlay { get; set; }

        [JsonProperty(PropertyName = "has_BPlay")]
        public char wHasBPlay { get; set; }


        [JsonProperty(PropertyName = "has_Operate")]
        public char wHasOperate { get; set; }


        [JsonProperty(PropertyName = "has_Telebet")]
        public char wHasTelb { get; set; }

    }

    public class product_detail_dataset {

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "curr_code")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "winloss_ratio")]
        public decimal wWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "winloss_ratio_last_mth")]
        public decimal wWinLossRatio_LastMth { get; set; }

    }
    #endregion GetAgentGamingProducts

    #region GetAgentGamingProductsV2
    public class GetAgentGamingProductsV2Model : SUNApiResponseBase {
        [JsonProperty(PropertyName = "hasMacau")]
        public char wHasMacau { get; set; }

        [JsonProperty(PropertyName = "hasAustralia")]
        public char wHasAustralia { get; set; }

        [JsonProperty(PropertyName = "hasManila")]
        public char wHasManila { get; set; }

        [JsonProperty(PropertyName = "hasKorea")]
        public char wHasKorea { get; set; }

        [JsonProperty(PropertyName = "hasVietnam")]
        public char wHasVietnam { get; set; }

        [JsonProperty(PropertyName = "hasCambodia")]
        public char wHasCambodia { get; set; }

        [JsonProperty(PropertyName = "hasForeign")]
        public char wHasForeign { get; set; }

        [JsonProperty(PropertyName = "hasCNY")]
        public char wHasCNY { get; set; }

        [JsonProperty(PropertyName = "lastSixMonthsProductDetail")]
        public List<lastSixMonthsProductDetail> wLastSixMonthsProductDetail { get; set; }

        [JsonProperty(PropertyName = "pastProductDetail")]
        public List<pastProductDetail> wPastProductDetail { get; set; }

    }

    public class lastSixMonthsProductDetail {
        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "year")]
        public string wYear { get; set; }

        [JsonProperty(PropertyName = "month")]
        public string wMonth { get; set; }


        [JsonProperty(PropertyName = "rollingAHKD")]
        public decimal wRollingAHKD { get; set; }

        [JsonProperty(PropertyName = "rollingOperationAHKD")]
        public decimal wRollingOperationAHKD { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetAHKD")]
        public decimal wRollingTelebetAHKD { get; set; }


        [JsonProperty(PropertyName = "rollingBHKD")]
        public decimal wRollingBHKD { get; set; }

        [JsonProperty(PropertyName = "rollingOperationBHKD")]
        public decimal wRollingOperationBHKD { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetBHKD")]
        public decimal wRollingTelebetBHKD { get; set; }

        [JsonProperty(PropertyName = "rollingACNY")]
        public decimal wRollingACNY { get; set; }

        [JsonProperty(PropertyName = "rollingOperationACNY")]
        public decimal wRollingOperationACNY { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetACNY")]
        public decimal wRollingTelebetACNY { get; set; }


        [JsonProperty(PropertyName = "rollingBCNY")]
        public decimal wRollingBCNY { get; set; }

        [JsonProperty(PropertyName = "rollingOperationBCNY")]
        public decimal wRollingOperationBCNY { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetBCNY")]
        public decimal wRollingTelebetBCNY { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetAHKD")]
        public decimal wRollingEasyBetAHKD { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetBHKD")]
        public decimal wRollingEasyBetBHKD { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetACNY")]
        public decimal wRollingEasyBetACNY { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetBCNY")]
        public decimal wRollingEasyBetBCNY { get; set; }
    }

    public class pastProductDetail {

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "rollingAHKD")]
        public decimal wRollingAHKD { get; set; }

        [JsonProperty(PropertyName = "rollingOperationAHKD")]
        public decimal wRollingOperationAHKD { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetAHKD")]
        public decimal wRollingTelebetAHKD { get; set; }


        [JsonProperty(PropertyName = "rollingBHKD")]
        public decimal wRollingBHKD { get; set; }

        [JsonProperty(PropertyName = "rollingOperationBHKD")]
        public decimal wRollingOperationBHKD { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetBHKD")]
        public decimal wRollingTelebetBHKD { get; set; }

        [JsonProperty(PropertyName = "rollingACNY")]
        public decimal wRollingACNY { get; set; }

        [JsonProperty(PropertyName = "rollingOperationACNY")]
        public decimal wRollingOperationACNY { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetACNY")]
        public decimal wRollingTelebetACNY { get; set; }


        [JsonProperty(PropertyName = "rollingBCNY")]
        public decimal wRollingBCNY { get; set; }

        [JsonProperty(PropertyName = "rollingOperationBCNY")]
        public decimal wRollingOperationBCNY { get; set; }


        [JsonProperty(PropertyName = "rollingTelebetBCNY")]
        public decimal wRollingTelebetBCNY { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetAHKD")]
        public decimal wRollingEasyBetAHKD { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetBHKD")]
        public decimal wRollingEasyBetBHKD { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetACNY")]
        public decimal wRollingEasyBetACNY { get; set; }

        [JsonProperty(PropertyName = "rollingEasyBetBCNY")]
        public decimal wRollingEasyBetBCNY { get; set; }

    }
    #endregion GetAgentGamingProductsV2

    #region GetAgentCreditHistory
    public class GetAgentCreditHistoryModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "DataSet_CreditPreset")]
        public List<credit_preset_dataset> wDataSet_CreditPreset { get; set; }

        [JsonProperty(PropertyName = "DataSet_CreditV2")]
        public List<credit_dataset> wDataSet_CreditV2 { get; set; }
    }

    public class credit_preset_dataset {
        [JsonProperty(PropertyName = "RowNum")]
        public int RowNum { get; set; }

        [JsonProperty(PropertyName = "wCurrCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "wCreditStartDate")]
        public DateTime? wCreditStartDate { get; set; }

        [JsonProperty(PropertyName = "wCreditEndDate")]
        public DateTime? wCreditEndDate { get; set; }

        [JsonProperty(PropertyName = "wRemark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "wCreditCapitalAmt")]
        public decimal wCreditCapitalAmt { get; set; }
    }

    public class credit_dataset {
        [JsonProperty(PropertyName = "wCreditAmt")]
        public decimal wCreditAmt { get; set; }

        [JsonProperty(PropertyName = "wCashLoanAmt")]
        public decimal wCashLoanAmt { get; set; }

        [JsonProperty(PropertyName = "wCapitalAmt")]
        public decimal wCapitalAmt { get; set; }

        [JsonProperty(PropertyName = "wCreditCapitalAmt")]
        public decimal wCreditCapitalAmt { get; set; }

        [JsonProperty(PropertyName = "wMthInterestAmt")]
        public decimal wMthInterestAmt { get; set; }

        [JsonProperty(PropertyName = "wUpdDt")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "wMasterCasinoCreditAmt")]
        public decimal wMasterCasinoCreditAmt { get; set; }

        [JsonProperty(PropertyName = "wRemark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "wURemark")]
        public string wURemark { get; set; }

        [JsonProperty(PropertyName = "wForeignCapitalAmt")]
        public decimal wForeignCapitalAmt { get; set; }

        [JsonProperty(PropertyName = "wCurrCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "wSetAmtDate")]
        public DateTime? wSetAmtDate { get; set; }
    }
    #endregion GetAgentCreditHistory

    public class AgentExpensesModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "avg_expense_HKD")]
        public decimal wAvgExpAmtHKD { get; set; }

        [JsonProperty(PropertyName = "eat_amount_HKD")]
        public decimal wAmountHKD_eat { get; set; }

        [JsonProperty(PropertyName = "stay_amount_HKD")]
        public decimal wAmountHKD_stay { get; set; }

        [JsonProperty(PropertyName = "transport_amount_HKD")]
        public decimal wAmountHKD_tran { get; set; }

        [JsonProperty(PropertyName = "shop_amount_HKD")]
        public decimal wAmountHKD_shop { get; set; }

        [JsonProperty(PropertyName = "entertain_amount_HKD")]
        public decimal wAmountHKD_entertain { get; set; }

        [JsonProperty(PropertyName = "suggest_comp_amount_HKD")]
        public decimal wSuggestRefuneAmtHKD { get; set; }
        [JsonProperty(PropertyName = "this_month_suggest_comp_amount_HKD")]
        public decimal wThisMonthSuggestRefuneAmtHKD { get; set; }

        public AgentExpensesModel() {
            Code = "";
            Message = "";
        }

    }

    public class AgentLastActivityModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "last_transaction_datetime")]
        public DateTime? wLastTranDt { get; set; }

        [JsonProperty(PropertyName = "last_transaction_action_tag")]
        public last_transaction_action_tag wlast_transaction_action_tag { get; set; }

        [JsonProperty(PropertyName = "last_checkin_datetime")]
        public DateTime? wLastCheckinDt { get; set; }

        [JsonProperty(PropertyName = "last_checkin_days")]
        public int wLastCheckinDays { get; set; }

        [JsonProperty(PropertyName = "last_checkin_amount_HKD")]
        public decimal wLastCheckinAmtHKD { get; set; }

        [JsonProperty(PropertyName = "last_checkin_winloss_HKD")]
        public decimal wLastCheckinWinLossHKD { get; set; }

        [JsonProperty(PropertyName = "last_checkin_rolling_HKD")]
        public decimal wLastCheckinRollingHKD { get; set; }

        [JsonProperty(PropertyName = "comp_times")]
        public int wCRMCompTimes { get; set; }

        [JsonProperty(PropertyName = "comp_amount_HKD")]
        public decimal wCRMCompAmtHKD { get; set; }

        [JsonProperty(PropertyName = "deposit_withdraw_times_last_year")]
        public int wDWTimesLastYear { get; set; }

        [JsonProperty(PropertyName = "checkin_times_last_year")]
        public int wCheckinTimesLastYear { get; set; }

        [JsonProperty(PropertyName = "checkin_times_all")]
        public int wCheckinTimesAll { get; set; }

        [JsonProperty(PropertyName = "rolling_amount_HKD_last_year")]
        public decimal wRollingHKDLastYear { get; set; }

        [JsonProperty(PropertyName = "rolling_amount_HKD_all")]
        public decimal wRollingHKDAll { get; set; }

        [JsonProperty(PropertyName = "winloss_amount_HKD_last_year")]
        public decimal wWinLossHKDLastYear { get; set; }

        [JsonProperty(PropertyName = "winloss_amount_HKD_all")]
        public decimal wWinLossHKDAll { get; set; }

        public AgentLastActivityModel() {
            Code = "";
            Message = "";
        }


    }

    public class last_transaction_action_tag {

        [JsonProperty(PropertyName = "name")]
        public string wLastTranAction_Title { get; set; }

        [JsonProperty(PropertyName = "bg_color")]
        public string wLastTranAction_TextColor { get; set; }

        [JsonProperty(PropertyName = "txt_color")]
        public string wLastTranAction_BGColor { get; set; }
    }


    public class AgentCheckinActivitiesModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "activities")]
        public List<activitiestag> wactivities { get; set; }

        public AgentCheckinActivitiesModel() {
            Code = "";
            Message = "";
        }
    }

    public class activitiestag {

        [JsonProperty(PropertyName = "company_no")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "company_name")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_name")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "customer_name")]
        public string wCustCName { get; set; }

        [JsonProperty(PropertyName = "currency_code")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "currency_name")]
        public string wCurrCodeCName { get; set; }

        [JsonProperty(PropertyName = "type_AP")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "rolling_amount")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "winloss")]
        public decimal wWinLoss { get; set; }

        [JsonProperty(PropertyName = "capital_amount")]
        public decimal wCapitalAmt { get; set; }


        [JsonProperty(PropertyName = "checkin_datetime")]
        public DateTime? wStartTime { get; set; }

        [JsonProperty(PropertyName = "checkout_datetime")]
        public DateTime? wEndTime { get; set; }

        [JsonProperty(PropertyName = "is_BPlay")]
        public string wIsBPlay { get; set; }

        [JsonProperty(PropertyName = "is_Telebet")]
        public string wIsTelb { get; set; }

        [JsonProperty(PropertyName = "is_Operation")]
        public string wIsOperate { get; set; }

        [JsonProperty(PropertyName = "customer_count")]
        public int wCustCnt { get; set; }

        [JsonProperty(PropertyName = "capital_remark")]
        public List<capital_remark> wcapital_remark { get; set; }

    }

    public class capital_remark {
        [JsonProperty(PropertyName = "date")]
        public DateTime? wDate { get; set; }

        [JsonProperty(PropertyName = "time")]
        public string wTime { get; set; }

        [JsonProperty(PropertyName = "io")]
        public string wAction { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

    }

    public class AgentFavoriteVIPHotelModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "VIP_rank1_name")]
        public string wCName_R1 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank1_times")]
        public int wCheckin_R1 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank2_name")]
        public string wCName_R2 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank2_times")]
        public int wCheckin_R2 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank3_name")]
        public string wCName_R3 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank3_times")]
        public int wCheckin_R3 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank4_name")]
        public string wCName_R4 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank4_times")]
        public int wCheckin_R4 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank5_name")]
        public string wCName_R5 { get; set; }

        [JsonProperty(PropertyName = "VIP_rank5_times")]
        public int wCheckin_R5 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank1_name")]
        public string wHotelName_R1 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank1_times")]
        public int wHotelCheckin_R1 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank2_name")]
        public string wHotelName_R2 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank2_times")]
        public int wHotelCheckin_R2 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank3_name")]
        public string wHotelName_R3 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank3_times")]
        public int wHotelCheckin_R3 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank4_name")]
        public string wHotelName_R4 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank4_times")]
        public int wHotelCheckin_R4 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank5_name")]
        public string wHotelName_R5 { get; set; }

        [JsonProperty(PropertyName = "hotel_rank5_times")]
        public int wHotelCheckin_R5 { get; set; }

        public AgentFavoriteVIPHotelModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentTreeViewModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "sub_agent_list")]
        public List<sub_agent_list> wsub_agent_list { get; set; }

        public AgentTreeViewModel() {
            Code = "";
            Message = "";
        }

    }

    public class sub_agent_list {
        [JsonProperty(PropertyName = "sub_agent_level")]
        public int wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "sub_agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "sub_agent_code")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "sub_agent_name")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "sub_agent_type_AP")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "number_of_agent")]
        public int wSubAgentCnt_Agent { get; set; }

        [JsonProperty(PropertyName = "number_of_player")]
        public int wSubAgentCnt_Player { get; set; }

        [JsonProperty(PropertyName = "up_agent_codein")]
        public string wUpAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "up_agent_code")]
        public string wUpAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "up_agent_name")]
        public string wUpCName { get; set; }


    }


    public class AgentScheduleModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "task_list")]
        public List<task_list> wtask_list { get; set; }

        public AgentScheduleModel() {
            Code = "";
            Message = "";
        }
    }

    public class task_list {
        [JsonProperty(PropertyName = "set")]
        public string wSet { get; set; }

        [JsonProperty(PropertyName = "datetime")]
        public DateTime? wDatetime { get; set; }

        [JsonProperty(PropertyName = "end_datetime")]
        public DateTime? wEndDatetime { get; set; }

        [JsonProperty(PropertyName = "category_type")]
        public string wCategory { get; set; }

        [JsonProperty(PropertyName = "category_name")]
        public string wCategoryName { get; set; }

        [JsonProperty(PropertyName = "location_name")]
        public string wLocationName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }

    }

    public class AgentCommentModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "comment_list")]
        public List<comment_list> comment_list { get; set; }

        public AgentCommentModel() {
            Code = "";
            Message = "";
        }
    }

    public class comment_list {
        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "referNo")]
        public string wRefNo { get; set; }

        [JsonProperty(PropertyName = "rowId")]
        public long rowId { get; set; }

        [JsonProperty(PropertyName = "create_datetime")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "create_by")]
        public string wCrtBy { get; set; }

        [JsonProperty(PropertyName = "last_modify_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "last_modify_by")]
        public string wUpdCName { get; set; }

        [JsonProperty(PropertyName = "subject")]
        public string wSubject { get; set; }

        [JsonProperty(PropertyName = "comment")]
        public string wContent { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }

    }

    public class AgentMeetUpModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "cold_call_dataset")]
        public List<MeetUpComment_ColdCall> wColdCallDataset { get; set; }

        [JsonProperty(PropertyName = "comp_dataset")]
        public List<MeetUpComment_Comp> wCompDataset { get; set; }

        [JsonProperty(PropertyName = "md_contact_dataset")]
        public List<MeetUpComment_MD_Contact> wMDContactDataset { get; set; }

        //OP#17630 加新dataset:dating_dataset 20180330 UAT_MDV2
        [JsonProperty(PropertyName = "dating_dataset")]
        public List<MeetUpComment_CRM_Contact> wCRM_ContactDataset { get; set; }


        public AgentMeetUpModel() {
            Code = "";
            Message = "";
        }
    }

    public class MeetUpComment_ColdCall {
        [JsonProperty(PropertyName = "rowid")]
        public long? RowID { get; set; }

        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }

        [JsonProperty(PropertyName = "last_modify_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "last_modify_by")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string wRemark { get; set; }
    }

    public class MeetUpComment_Comp {
        [JsonProperty(PropertyName = "rowid")]
        public long? RowID { get; set; }

        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }

        [JsonProperty(PropertyName = "sub_category")]
        public string wSubCategory { get; set; }

        [JsonProperty(PropertyName = "last_modify_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "last_modify_by")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "received")]
        public char? wIsReceived { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char? wStatus { get; set; }
    }

    public class MeetUpComment_MD_Contact {
        [JsonProperty(PropertyName = "rowid")]
        public long? RowID { get; set; }

        [JsonProperty(PropertyName = "agentType")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "followerRemark")]
        public string wContactRemark { get; set; }

        [JsonProperty(PropertyName = "onsiteRemark")]
        public string wOnSiteRemark { get; set; }

        [JsonProperty(PropertyName = "last_modify_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "followerUpdated_by")]
        public string wFollowByName { get; set; }

        [JsonProperty(PropertyName = "onsideUpdated_by")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "option_dataset")]
        public List<MeetUpComment_MD_Contact_Option> wOptionList { get; set; }
    }

    public class MeetUpComment_MD_Contact_Option {
        [JsonProperty(PropertyName = "category")]
        public string wMDContactCategory { get; set; }

        [JsonProperty(PropertyName = "optionName")]
        public string wMDContactOptionName { get; set; }

        [JsonProperty(PropertyName = "value")]
        public string wMDContactValue { get; set; }
    }

    //OP#17630 加新dataset:dating_dataset 20180330 UAT_MDV2
    public class MeetUpComment_CRM_Contact {
        [JsonProperty(PropertyName = "rowid")]
        public long? RowID { get; set; }
        [JsonProperty(PropertyName = "title")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string wRefNo { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "deptCName")]
        public string wDeptCName { get; set; }

        [JsonProperty(PropertyName = "category")]
        public List<MeetUpComment_CRM_Contact_Category> wCategoryLst { get; set; }

        [JsonProperty(PropertyName = "regionName")]
        public string wRegionName { get; set; }

        [JsonProperty(PropertyName = "dateFrom")]
        public DateTime? wDateFrom { get; set; }

        [JsonProperty(PropertyName = "dateTo")]
        public DateTime? wDateTo { get; set; }

        [JsonProperty(PropertyName = "contactStatus")]
        public string wContactStatus { get; set; }

        [JsonProperty(PropertyName = "last_modify_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "last_modify_by")]
        public string wUpdByCName { get; set; }

    }

    public class MeetUpComment_CRM_Contact_Category {
        [JsonProperty(PropertyName = "categoryName")]
        public string wCategoryName { get; set; }

    }
    public class AgentPreferenceAndInterestModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dataset")]
        public List<AgentPreferenceAndInterestdataset> wdataset { get; set; }

        public AgentPreferenceAndInterestModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentPreferenceAndInterestdataset {
        [JsonProperty(PropertyName = "code")]
        public string wMainCat { get; set; }

        [JsonProperty(PropertyName = "expType")]
        public string wMainCatName { get; set; }

        [JsonProperty(PropertyName = "nagative")]
        public char wIsNagative { get; set; }

        [JsonProperty(PropertyName = "catgorySet")]
        public List<AgentPreferenceAndInterestcatgorySet> wcatgorySet { get; set; }

    }

    public class AgentPreferenceAndInterestcatgorySet {

        [JsonProperty(PropertyName = "subcategoryId")]
        public string wItemCode { get; set; }

        [JsonProperty(PropertyName = "subcategory")]
        public string wItemName { get; set; }


        [JsonProperty(PropertyName = "sorting")]
        public int wSeqNo { get; set; }

    }

    public class AgentShoppingRecordModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dataset")]
        public List<AgentShoppingRecordDataset> wdataset { get; set; }

        public AgentShoppingRecordModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentShoppingRecordDataset {
        [JsonProperty(PropertyName = "order_datetime")]
        public DateTime? wOrderDateTime { get; set; }

        [JsonProperty(PropertyName = "purchase_order_no")]
        public string wPurchaseOrderNo { get; set; }

        [JsonProperty(PropertyName = "warehouse_name")]
        public string wWarehouseName { get; set; }

        [JsonProperty(PropertyName = "item_list")]
        public List<AgentShoppingRecordItemList> wItemList { get; set; }

        [JsonProperty(PropertyName = "last_modify_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "last_modify_by")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }
    }

    public class AgentShoppingRecordItemList {
        [JsonProperty(PropertyName = "name")]
        public string wItemName { get; set; }

        [JsonProperty(PropertyName = "qty")]
        public int? wQty { get; set; }
    }

    public class AgentPreferenceAndInterestV2Model : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dataset")]
        public List<List<AgentPreferenceAndInterestV2datasetModel>> wdataset { get; set; }

        public AgentPreferenceAndInterestV2Model() {
            Code = "";
            Message = "";
        }
    }

    public class AgentPreferenceAndInterestV2datasetModel {
        [JsonProperty(PropertyName = "wLayer")]
        public int? wLayer { get; set; }

        [JsonProperty(PropertyName = "wCode")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "wName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "wIsOther")]
        public char? wIsOthers { get; set; }

        [JsonProperty(PropertyName = "wValue")]
        public string wValue { get; set; }

        [JsonProperty(PropertyName = "wNegative")]
        public char? wIsNegative { get; set; }
    }

    public class GetUsrModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "wResult")]
        public string wResult { get; set; }
        [JsonProperty(PropertyName = "wUsrId")]
        public string wUsrId { get; set; }
        [JsonProperty(PropertyName = "wCName")]
        public string wCName { get; set; }

        public override string ToString() {
            return "{\"wResult\":\"" + wResult + "\",\"wUsrId\":\"" + wUsrId + "\",\"wCName\":\"" + wCName + "\"}";
        }
    }

    public class AgentScheduleByDateModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "is_onfloor")]
        public char? wIsOnFloor { get; set; }

        [JsonProperty(PropertyName = "task_list")]
        public List<AgentScheduleByDatedatasetModel> wdataset { get; set; }

        public AgentScheduleByDateModel() {
            Code = "";
            Message = "";
        }
    }


    public class AgentActivityDateModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "lastGamingStartDate")]
        public DateTime? wLastGamingStartDate { get; set; }

        [JsonProperty(PropertyName = "lastContactStartDate")]
        public DateTime? wLastContactStartDate { get; set; }

        [JsonProperty(PropertyName = "lastBookingStartDate")]
        public DateTime? wLastBookingStartDate { get; set; }

        [JsonProperty(PropertyName = "lastComplainStartDate")]
        public DateTime? wLastComplainStartDate { get; set; }

        [JsonProperty(PropertyName = "nextGamingStartDate")]
        public DateTime? wNextGamingStartDate { get; set; }

        [JsonProperty(PropertyName = "nextContactStartDate")]
        public DateTime? wNextContactStartDate { get; set; }

        [JsonProperty(PropertyName = "nextBookingStartDate")]
        public DateTime? wNextBookingStartDate { get; set; }

        [JsonProperty(PropertyName = "nextComplainStartDate")]
        public DateTime? wNextComplainStartDate { get; set; }

        public AgentActivityDateModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentScheduleByDatedatasetModel {
        [JsonProperty(PropertyName = "category_type")]
        public string wCategoryType { get; set; }

        [JsonProperty(PropertyName = "category_detail_type")]
        public string wCategoryDetailType { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? wDate { get; set; }

        [JsonProperty(PropertyName = "start_datetime")]
        public DateTime? wStartDateTime { get; set; }

        [JsonProperty(PropertyName = "end_datetime")]
        public DateTime? wEndDateTime { get; set; }

        [JsonProperty(PropertyName = "region_list")]
        public List<RegionModel> wRegionList { get; set; }

        [JsonProperty(PropertyName = "category_name")]
        public string wCategoryName { get; set; }

        [JsonProperty(PropertyName = "location_name")]
        public string wLocationName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "trip_name")]
        public string wTripTitle { get; set; }
    }

    public class RegionModel {
        [JsonProperty(PropertyName = "region")]
        public string wRegion { get; set; }
    }

    public class IsAgentFollowModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "input")]
        public IsAgentFollowInputModel wInput { get; set; }

        [JsonProperty(PropertyName = "output")]
        public IsAgentFollowOutputModel wOutput { get; set; }

        public IsAgentFollowModel() {
            Code = "";
            Message = "";
        }
    }

    public class IsAgentFollowInputModel {
        [JsonProperty(PropertyName = "wADAccount")]
        public string wADAccount { get; set; }

        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }
    }

    public class IsAgentFollowOutputModel {
        [JsonProperty(PropertyName = "wResult")]
        public string wResult { get; set; }

        [JsonProperty(PropertyName = "wIsMainIncharge")]
        public char wIsMainIncharge { get; set; }
    }

    public class AgentListForSMSModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agentListProfile")]
        public List<AgentListForSMSProfileModel> wProfile { get; set; }

        public AgentListForSMSModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentListForSMSProfileModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "comment")]
        public string wComment { get; set; }
    }

    public class AgentListForSMSCommentModel {
        [JsonProperty(PropertyName = "帳戶編號")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "戶口姓名")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "幕後老闆")]
        public string wMDBOSS_CName { get; set; }

        [JsonProperty(PropertyName = "級別")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "身份")]
        public string wAgentIdentity { get; set; }

        [JsonProperty(PropertyName = "類型")]
        public string wAgentLabel { get; set; }

        [JsonProperty(PropertyName = "性別")]
        public string wSex { get; set; }

        [JsonProperty(PropertyName = "語言")]
        public string wLang { get; set; }

        [JsonProperty(PropertyName = "上線編號")]
        public string wLvlAgentCodeIn_Display { get; set; }

        [JsonProperty(PropertyName = "上線姓名")]
        public string wLvlCName { get; set; }

        [JsonProperty(PropertyName = "上線幕後老闆")]
        public string wLvlMDBOSS_CName { get; set; }

        [JsonProperty(PropertyName = "跟進人員/組別")]
        public string wFollowUsr { get; set; }
    }


    public class AgentListForSMS_CREDITCommentModel {
        [JsonProperty(PropertyName = "帳戶編號")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "戶口姓名")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "幕後老闆")]
        public string wMDBOSS_CName { get; set; }

        [JsonProperty(PropertyName = "直接授信")]
        public string wIsDirectCreditAcc { get; set; }


        [JsonProperty(PropertyName = "信貸額")]
        public string wCreditTotalinHKD { get; set; }

        [JsonProperty(PropertyName = "已簽額")]
        public string wMarkerTotalinHKD { get; set; }

        [JsonProperty(PropertyName = "信貸餘額")]
        public string wCreditRemaininHKD { get; set; }

        [JsonProperty(PropertyName = "過期額")]
        public string wMarkerOverdueinHKD { get; set; }

        [JsonProperty(PropertyName = "未結算")]
        public string wMarkerNonSettleinHKD { get; set; }

        [JsonProperty(PropertyName = "暫存/未取")]
        public string wTempStoreinHKD { get; set; }

        [JsonProperty(PropertyName = "股本已簽")]
        public string wMarkerCreditShareinHKD { get; set; }

        [JsonProperty(PropertyName = "U已簽")]
        public string wMarkerUinHKD { get; set; }

        [JsonProperty(PropertyName = "個人已簽")]
        public string wMarkerPersonalinHKD { get; set; }

        [JsonProperty(PropertyName = "營運已簽")]
        public string wMarkerOperationinHKD { get; set; }


        [JsonProperty(PropertyName = "海外已簽")]
        public string wMarkerOverseainHKD { get; set; }

    }

    public class AgentListForSMS_SAVINGCommentModel {
        [JsonProperty(PropertyName = "帳戶編號")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "戶口姓名")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "幕後老闆")]
        public string wMDBOSS_CName { get; set; }

        [JsonProperty(PropertyName = "折算港幣結餘")]
        public string wTotalSavingAmountHKD { get; set; }

        [JsonProperty(PropertyName = "結餘")]
        public string wTotalSavingAmount { get; set; }
    }

    #region "AgentPerformanceV2Model"
    public class AgentPerformanceV2Model : SUNApiResponseBase {
        [JsonProperty(PropertyName = "thisMonthWinLossRatio")]
        public decimal wThisMonthWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "thisMonthWinLossAmountHKD")]
        public decimal wThisMonthWinLossAmountHKD { get; set; }

        [JsonProperty(PropertyName = "lastMonthWinLossRatio")]
        public decimal wLastMonthWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "lastMonthWinLossAmountHKD")]
        public decimal wLastMonthWinLossAmountHKD { get; set; }

        [JsonProperty(PropertyName = "pastSixMonthsWinLossRatio")]
        public decimal wPastSixMonthsWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "pastSixMonthsWinLossAmountHKD")]
        public decimal wPastSixMonthsWinLossAmountHKD { get; set; }

        [JsonProperty(PropertyName = "pastTwelveMonthsWinLossRatio")]
        public decimal wPastTwelveMonthsWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "pastTwelveMonthsWinLossAmountHKD")]
        public decimal wPastTwelveMonthsWinLossAmountHKD { get; set; }

        [JsonProperty(PropertyName = "winLossRatio")]
        public decimal wWinLossRatio { get; set; }

        [JsonProperty(PropertyName = "winLossAmountHKD")]
        public decimal wWinLossAmountHKD { get; set; }

        [JsonProperty(PropertyName = "avgPastSixMonthsRollingAmountHKD")]
        public decimal wAvgPastSixMonthsRollingAmountHKD { get; set; }

        [JsonProperty(PropertyName = "avgPastSixMonthsCheckInCount")]
        public decimal wAvgPastSixMonthsCheckInCount { get; set; }

        [JsonProperty(PropertyName = "avgPastSixMonthsCheckInAmountHKD")]
        public decimal wAvgPastSixMonthsCheckInAmountHKD { get; set; }

        [JsonProperty(PropertyName = "avgPastSixMonthsRollingAndCreditRatio")]
        public decimal wAvgPastSixMonthsRollingAndCreditRatio { get; set; }

        [JsonProperty(PropertyName = "hasCredit")]
        public char? wHasCredit { get; set; }

        [JsonProperty(PropertyName = "hasLargeDeposit")]
        public char? wHasLargeDeposit { get; set; }

        [JsonProperty(PropertyName = "hasSpecialApprovedCredit")]
        public char? wHasSpecialApprovedCredit { get; set; }

        [JsonProperty(PropertyName = "hasCreditExpired")]
        public char? wHasCreditExpired { get; set; }

        [JsonProperty(PropertyName = "isSeniorAccount")]
        public char? wIsSeniorAccount { get; set; }

        [JsonProperty(PropertyName = "activePeriodInDays")]
        public int? wActivePeriodInDays { get; set; }

        [JsonProperty(PropertyName = "hasMacau")]
        public char? wHasMacau { get; set; }

        [JsonProperty(PropertyName = "hasAustralia")]
        public char? wHasAustralia { get; set; }

        [JsonProperty(PropertyName = "hasManila")]
        public char? wHasManila { get; set; }

        [JsonProperty(PropertyName = "hasKorea")]
        public char? wHasKorea { get; set; }

        [JsonProperty(PropertyName = "hasVietnam")]
        public char? wHasVietnam { get; set; }

        [JsonProperty(PropertyName = "hasCambodia")]
        public char? wHasCambodia { get; set; }

        [JsonProperty(PropertyName = "hasForeign")]
        public char? wHasForeign { get; set; }

        [JsonProperty(PropertyName = "hasCNY")]
        public char? wHasCNY { get; set; }

        [JsonProperty(PropertyName = "pastSixMonthsRollingDetail")]
        public List<PastSixMonthsRollingDetailModel> wPastSixMonthsRollingDetail { get; set; }

        [JsonProperty(PropertyName = "pastSixMonthsCreditDetail")]
        public List<PastSixMonthsCreditDetailModel> wPastSixMonthsCreditDetail { get; set; }



    }

    public class PastSixMonthsRollingDetailModel {
        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "year")]
        public string wYear { get; set; }

        [JsonProperty(PropertyName = "month")]
        public string wMonth { get; set; }

        [JsonProperty(PropertyName = "rollingAmountHKD")]
        public decimal wRollingAmountHKD { get; set; }

        [JsonProperty(PropertyName = "checkInCount")]
        public int wCheckInCount { get; set; }

        [JsonProperty(PropertyName = "checkInAmountHKD")]
        public decimal wTotalCheckInAmountHKD { get; set; }

        [JsonProperty(PropertyName = "highestCheckInAmountHKD")]
        public decimal wHighestCheckInAmountHKD { get; set; }

        [JsonProperty(PropertyName = "winLossAmountHKD")]
        public decimal wWinLossAmountHKD { get; set; }
    }

    public class PastSixMonthsCreditDetailModel {
        [JsonProperty(PropertyName = "year")]
        public string wYear { get; set; }

        [JsonProperty(PropertyName = "month")]
        public string wMonth { get; set; }

        [JsonProperty(PropertyName = "monthEndCreditAmount")]
        public decimal wMonthEndCreditAmount { get; set; }
    }
    #endregion

    public class AgentCreditV2Model : SUNApiResponseBase {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "iouContractNo")]
        public string wIOUContractNo { get; set; }

        [JsonProperty(PropertyName = "commissionConditionTags")]
        public commission_condition_tags_v2 wCommission_condition_tags { get; set; }

        [JsonProperty(PropertyName = "lastMonthTotalRollingAmountHKD")]
        public decimal wLastMonthTotalRollingAmountHKD { get; set; }

        [JsonProperty(PropertyName = "lastMonthAvgCheckInAmountHKD")]
        public decimal wLastMonthAvgCheckInAmountHKD { get; set; }

        [JsonProperty(PropertyName = "totalCreditAmountHKD")]
        public decimal wTotalCreditAmountHKD { get; set; }

        [JsonProperty(PropertyName = "presetCreditAmountHKD")]
        public decimal wPresetCreditAmountHKD { get; set; }

        [JsonProperty(PropertyName = "masterExpiredMarker")]
        public AgentCreditV2MarkerModel wMasterExpiredMarker { get; set; }

        [JsonProperty(PropertyName = "masterNonExpiredMarker")]
        public AgentCreditV2MarkerModel wMasterNonExpiredMarker { get; set; }

        [JsonProperty(PropertyName = "subExpiredMarker")]
        public AgentCreditV2MarkerModel wSubExpiredMarker { get; set; }

        [JsonProperty(PropertyName = "subNonExpiredMarker")]
        public AgentCreditV2MarkerModel wSubNonExpiredMarker { get; set; }

        [JsonProperty(PropertyName = "pastSixMonthsCreditDetail")]
        public List<AgentCreditV2MonthDtl> wPastSixMonthsCreditDetail { get; set; }

        public AgentCreditV2Model() {
            Code = "";
            Message = "";
        }

    }

    public class AgentCreditV2MarkerModel {
        [JsonProperty(PropertyName = "markerAmonutHKD")]
        public decimal wMarkerAmonutHKD { get; set; }

        [JsonProperty(PropertyName = "operationMarkerAmountHKD")]
        public decimal wOperationMarkerAmountHKD { get; set; }

        [JsonProperty(PropertyName = "overseaMarkerAmountHKD")]
        public decimal wOverseaMarkerAmountHKD { get; set; }
    }

    public class AgentCreditV2MonthDtl {
        [JsonProperty(PropertyName = "year")]
        public string wYear { get; set; }

        [JsonProperty(PropertyName = "month")]
        public string wMonth { get; set; }

        [JsonProperty(PropertyName = "highestCreditSetAmountHKD")]
        public decimal wHighestCreditSetAmountHKD { get; set; }

        [JsonProperty(PropertyName = "highestCreditUseAmountHKD")]
        public decimal wHighestCreditUseAmountHKD { get; set; }

        [JsonProperty(PropertyName = "monthEndCreditAmountHKD")]
        public decimal wMonthEndCreditAmountHKD { get; set; }

        [JsonProperty(PropertyName = "monthEndExpiredMarkerAmountHKD")]
        public decimal wMonthEndExpiredMarkerAmountHKD { get; set; }

        [JsonProperty(PropertyName = "monthEndNonExpiredMarkerAmountHKD")]
        public decimal wMonthEndNonExpiredMarkerAmountHKD { get; set; }

        [JsonProperty(PropertyName = "returnMarkerAmountHKD")]
        public decimal wReturnMarkerAmountHKD { get; set; }

        [JsonProperty(PropertyName = "cashReturnMarkerAmountHKD")]
        public decimal wCashReturnMarkerAmountHKD { get; set; }

        [JsonProperty(PropertyName = "expiredCount")]
        public decimal wExpiredCount { get; set; }

        [JsonProperty(PropertyName = "rollingAndCreditRatio")]
        public decimal wRollingAndCreditRatio { get; set; }
    }
    public class AgentSavingHistoryModel : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "savingAmountHKD")]
        public decimal wStoreCashChipHKD { get; set; }


        [JsonProperty(PropertyName = "frozenAmountHKD")]
        public decimal wFreezeAmtHKD { get; set; }

        [JsonProperty(PropertyName = "savingDetailRecord")]
        public List<AgentSavingHistoryList> wLst { get; set; }

        public AgentSavingHistoryModel() {
            Code = "";
            Message = "";
        }
    }

    public class AgentSavingHistoryV2Model : SUNApiResponseBase {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "savingAmountHKD")]
        public decimal wStoreCashChipHKD { get; set; }


        [JsonProperty(PropertyName = "frozenAmountHKD")]
        public decimal wFreezeAmtHKD { get; set; }

        [JsonProperty(PropertyName = "savingDetailRecord")]
        public List<AgentSavingHistoryList> wLst { get; set; }

        [JsonProperty(PropertyName = "totalPageNum")]
        public int? wTotalPageNum { get; set; }

        public AgentSavingHistoryV2Model() {
            Code = "";
            Message = "";
        }
    }

    public class AgentSavingHistoryList {
        [JsonProperty(PropertyName = "rownum")]
        public int? wRowNum { get; set; }

        [JsonProperty(PropertyName = "datetime")]
        public DateTime? wDateTime { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "currencyCode")]
        public string wCurrencyCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal? wAmount { get; set; }

        [JsonProperty(PropertyName = "relateAccount")]
        public string wRelateAccount { get; set; }

        [JsonProperty(PropertyName = "balanceDetail")]
        public List<BalanceDetailModel> wBalanceDetailList { get; set; }
    }
    public class BalanceDetailModel {

        [JsonProperty(PropertyName = "currencyCode")]
        public string wCurrencyCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal? wAmount { get; set; }

    }

    public class AgentFundFlowSummaryModel : SUNApiResponseBase {
        [JsonProperty(PropertyName = "chipCnt")]
        public Nullable<int> wChipCnt { get; set; }

        [JsonProperty(PropertyName = "saveAmt")]
        public Nullable<decimal> wCSAmt { get; set; }

        [JsonProperty(PropertyName = "withdrawAmt")]
        public Nullable<decimal> wCRAmt { get; set; }

        [JsonProperty(PropertyName = "saveCnt")]
        public System.Nullable<decimal> wCSCnt { get; set; }

        [JsonProperty(PropertyName = "withdrawCnt")]
        public System.Nullable<decimal> wCRCnt { get; set; }

        [JsonProperty(PropertyName = "ttlChip")]
        public Nullable<decimal> wTtlChip { get; set; }

        [JsonProperty(PropertyName = "iouCnt")]
        public Nullable<int> wIOUCnt { get; set; }

        [JsonProperty(PropertyName = "iouAmt")]
        public Nullable<decimal> wIOUAmt { get; set; }

        [JsonProperty(PropertyName = "rtnCnt")]
        public Nullable<decimal> wRTNCnt { get; set; }

        [JsonProperty(PropertyName = "winCnt")]
        public Nullable<decimal> wWINCnt { get; set; }

        [JsonProperty(PropertyName = "storeCCnt")]
        public Nullable<decimal> wSTORECCnt { get; set; }

        [JsonProperty(PropertyName = "rtnAmt")]
        public Nullable<decimal> wRTNAmt { get; set; }

        [JsonProperty(PropertyName = "winAmt")]
        public Nullable<decimal> wWINAmt { get; set; }

        [JsonProperty(PropertyName = "storeCAmt")]
        public Nullable<decimal> wSTORECAmt { get; set; }

        [JsonProperty(PropertyName = "overdueAmt")]
        public Nullable<decimal> wOverdueAmt { get; set; }

        [JsonProperty(PropertyName = "nonOverdueAmt")]
        public Nullable<decimal> wNonOverdueAmt { get; set; }

        [JsonProperty(PropertyName = "curTtlCreditAmt")]
        public Nullable<decimal> wCurTtlCreditAmt { get; set; }

        [JsonProperty(PropertyName = "ttlCreditAmtDiff")]
        public Nullable<decimal> wTtlCreditAmtDiff { get; set; }

        [JsonProperty(PropertyName = "creditTranPresetCnt")]
        public Nullable<decimal> wCreditTranPresetCnt { get; set; }

        [JsonProperty(PropertyName = "creditTranPresetAmt")]
        public Nullable<decimal> wCreditTranPresetAmt { get; set; }

        [JsonProperty(PropertyName = "creditTranCnt")]
        public Nullable<decimal> wCreditTranCnt { get; set; }
    }

    public class AgentComplexSMSLst {
        [JsonProperty(PropertyName = "agentCode")]
        public string agentCode { get; set; }
        [JsonProperty(PropertyName = "comment")]
        public string comment { get; set; }
    }

    public class AgentComplexSMSModel : SUNApiResponseBase {
        public List<AgentComplexSMSLst> agentListProfile { get; set; }
        public AgentComplexSMSModel() {
            agentListProfile = new List<AgentComplexSMSLst>();
            Code = "";
            Message = "";
        }
    }
}

