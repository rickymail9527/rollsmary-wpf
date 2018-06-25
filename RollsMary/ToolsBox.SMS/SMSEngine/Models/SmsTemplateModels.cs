using System;

namespace SMSEngine.Models {

    public sealed partial class spqGetSMSOperateCustStatusResultTest {

        public string wAgentCName { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCodeIn { get; set; }

        public decimal wAmount { get; set; }

        public Nullable<decimal> wBFRollingTotal { get; set; }

        public Nullable<decimal> wBFWinLossTotal { get; set; }

        public decimal wBFWinLossTotalHKD { get; set; }

        public decimal wBFWinLossTotalHKD_Comp { get; set; }

        public decimal wCapital { get; set; }

        public string wCapitalCurrCode { get; set; }

        public string wCapitalCurrCodeCName { get; set; }

        public decimal wCapitalFxRate { get; set; }

        public decimal wCapitalFxRateDiv { get; set; }

        public Nullable<decimal> wCapitalHKD { get; set; }

        public Nullable<decimal> wCapitalHKD_Comp { get; set; }

        public string wCapitalTempRemark { get; set; }

        public decimal wCapitalTempSMS { get; set; }

        public string wCapitalTempSMSStr { get; set; }

        public decimal wCapitalToCompFxRate { get; set; }

        public decimal wCapitalToCompFxRateDiv { get; set; }

        public decimal wCommRate { get; set; }

        public decimal wCompCommRate { get; set; }

        public string wCompPortion { get; set; }

        public string wCustCName { get; set; }

        public string wCustCurrCode { get; set; }

        public string wCustCurrCodeCName { get; set; }

        public decimal wCustFxRate { get; set; }

        public decimal wCustFxRateDiv { get; set; }

        public long wCustomerRID { get; set; }

        public decimal wCustToCompFxRate { get; set; }

        public decimal wCustToCompFxRateDiv { get; set; }

        public string wExternalAgentCodeName { get; set; }

        public string wFollowStaff { get; set; }

        public string wGameSite { get; set; }

        public string wGameSiteName { get; set; }

        public string wGunterLogin { get; set; }

        public string wGunterPassword { get; set; }

        public string wHaveExchangeDiff { get; set; }

        public string wIntroAgentCName { get; set; }

        public string wIntroAgentCode_Display { get; set; }

        public string wIntroducerCodeIn { get; set; }

        public decimal wMutiplyPercentage { get; set; }

        public decimal wOnTableCapitalAmt { get; set; }

        public Nullable<decimal> wOnTableCapitalAmtHKD { get; set; }

        public decimal wOpenBalance { get; set; }

        public string wOpenBalanceRemark { get; set; }

        public string wOperateCompany { get; set; }

        public string wOperateStatus { get; set; }

        public string wPlayType { get; set; }

        public decimal wRealWinLossHKD_CustSettle { get; set; }

        public string wRefNo { get; set; }

        public string wRemark { get; set; }

        public decimal wRolling { get; set; }

        public Nullable<decimal> wRollingHKD { get; set; }

        public Nullable<decimal> wRollingHKD_Comp { get; set; }

        public Nullable<int> wSeqNo { get; set; }

        public string wStatusOperate { get; set; }

        public string wTableName { get; set; }

        public decimal wTotRollingHKD { get; set; }

        public decimal wTotRollingHKD_Comp { get; set; }

        public decimal wTotWinLossHKD { get; set; }

        public decimal wTotWinLossHKD_Comp { get; set; }

        public string wType { get; set; }

        public string wUpdBy { get; set; }

        public string wUsrId { get; set; }

        public decimal wWinLoss { get; set; }

        public Nullable<decimal> wWinLossHKD { get; set; }

        public Nullable<decimal> wWinLossHKD_Comp { get; set; }
    }

    public sealed partial class spqGetSMSOperateShareTelLstResult {

        public Nullable<long> rowID { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wCompCName { get; set; }

        public string wCompPortionStr { get; set; }

        public string wCustomerCName { get; set; }

        public string wIsManagement { get; set; }

        public string wIsSMSShowAgent { get; set; }

        public string wIsSMSShowAllRatio { get; set; }

        public string wOperateAgent { get; set; }

        public Nullable<long> wOperateCompRID { get; set; }

        public string wShareCName { get; set; }

        public string wSMSLanguage { get; set; }

        public string wTelSMS { get; set; }

        public string wType { get; set; }
    }

    public class mSMSLexL1Info {

        public long RowID { get; set; }

        public string wTemplateType {
            get {
                return TemplateTypeEnum.ToString();
            }
            set {
                __TemplateTypeEnum = GetTemplateType(value);
            }
        }

        public TemplateType GetTemplateType(string pTemplateTypeName) {
            return (TemplateType)Enum.Parse(typeof(TemplateType), pTemplateTypeName);
        }

        private TemplateType __TemplateTypeEnum;

        public TemplateType TemplateTypeEnum {
            get {
                return __TemplateTypeEnum;
            }
            set {
                __TemplateTypeEnum = value;
            }
        }

        public string wLang { get; set; }

        public RecipientType wRecipientType { get; set; }

        public string wTemplateDesc { get; set; }

        public string wTemplateValue { get; set; }
    }

    public class mSMSLexL2Info {

        public long RowID { get; set; }

        public string wTemplateType {
            get {
                return TemplateTypeEnum.ToString();
            }
            set {
                __TemplateTypeEnum = GetTemplateType(value);
            }
        }

        public TemplateType GetTemplateType(string pTemplateTypeName) {
            return (TemplateType)Enum.Parse(typeof(TemplateType), pTemplateTypeName);
        }

        private TemplateType __TemplateTypeEnum;

        public TemplateType TemplateTypeEnum {
            get {
                return __TemplateTypeEnum;
            }
            set {
                __TemplateTypeEnum = value;
            }
        }

        public string wLang { get; set; }

        public RecipientType wRecipientType { get; set; }

        public string wTemplateName { get; set; }

        /// <summary>
        /// If True, Activate. If False, Empty Template
        /// </summary>
        public string wPreCondition { get; set; }

        public string wIfCondition { get; set; }

        public string wIfTrueTemplateValue { get; set; }

        public string wIfFalseTemplateValue { get; set; }

        public string IfTrueTemplateFunctionCall { get; set; }

        public string IfFalseTemplateFunctionCall { get; set; }

        public string FinalTemplateFunctionCall { get; set; }

        /// <summary>
        /// Can be an expression or a function call
        /// </summary>
        public string wL2FunctionCall { get; set; }

        //public string L2CalcResultType { get; set; }
        public string wL3FormatCode { get; set; }

        /// <summary>
        /// Prepend Text in front of the template if precondition met and after processing
        /// </summary>
        public string wPostPrependText { get; set; }

        /// <summary>
        /// Append Text after the template if precondition met and after processing
        /// </summary>
        public string wPostAppendText { get; set; }
    }

    public class mSMSLexL3Info {

        public long RowID { get; set; }

        public string wTemplateType {
            get {
                return TemplateTypeEnum.ToString();
            }
            set {
                __TemplateTypeEnum = GetTemplateType(value);
            }
        }

        public TemplateType GetTemplateType(string pTemplateTypeName) {
            return (TemplateType)Enum.Parse(typeof(TemplateType), pTemplateTypeName);
        }

        private TemplateType __TemplateTypeEnum;

        public TemplateType TemplateTypeEnum {
            get {
                return __TemplateTypeEnum;
            }
            set {
                __TemplateTypeEnum = value;
            }
        }

        public string wLang { get; set; }

        public RecipientType wRecipientType { get; set; }

        public string wTemplateName { get; set; }

        public string wTemplateDesc { get; set; }

        public string wValue { get; set; }
    }
}