using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public enum OptionListKey {
        UNKNOWN,
        EMPLOYSTATUS,
        ISLISTED,
        COMPSCALE,
        ENTERPRISETYPE,
        JOBCATEGORY,
        TURNOVER,
        JOBTYPE,
        HASPROOFASSETS,
        CURRCODE,
        CREDITTYPE,
        ADDRESS,
        NATIONALITY,
        COUNTRY,
        PROVINCE,
        CITY,
        COUNTY,
        COUNTRYDTL,
        COUNTRYDIALCODE,
        MDCOMP,
        LOYALITYRATING,
        DOC_TYPE_AGENTMD,
		DOC_TYPE_AGENTMDCOMP,
        MD_GAMBLING_TYPE,
        NSLN_REC_TYPE,
        NSLN_REC_STATUS,
        COMPANY,
        MD_TEL_RECTYPE,
        AGENT_OTHER_CONTACT_RELATION,
        CREDIT_DOC_TYPE,
        CREDIT_ASSET_TYPE,
        AGENT_APPLICATION_SUB_REC_TYPE,
        ACCOUNT_APP_MAIN_TYPE,
        ACCOUNT_APP_SUB_TYPE,
        CREDIT_APP_LONG_MAIN_TYPE,
        CREDIT_APP_TEMP_MAIN_TYPE,
        CREDIT_APP_LONG_SUB_TYPE,
        PENALTY_APP_MAIN_TYPE,
        SHARE_APP_MAIN_TYPE,
        POINT_APP_MAIN_TYPE,
        POINT_APP_SUB_TYPE,
        SPECIFIC_COMM_MAIN_TYPE,
    }
    public static class StaticOptions {
        public static readonly Dictionary<OptionListKey, List<Option>> OptionListDict = new Dictionary<OptionListKey, List<Option>>()
        {
            {OptionListKey.EMPLOYSTATUS, Share.Global.OptionLst.EmployStatusOptLst.Options },
            {OptionListKey.ISLISTED, Share.Global.OptionLst.YesNoOptLst.Options },
            {OptionListKey.COMPSCALE, Share.Global.OptionLst.ScaleOptLst.Options },
            {OptionListKey.ENTERPRISETYPE, Share.Global.OptionLst.EnterpriseTypeOptLst.Options },
            {OptionListKey.JOBCATEGORY, Share.Global.OptionLst.MDAgentJobCategory.OptionAll },
            {OptionListKey.JOBTYPE,  Share.Global.OptionLst.MDAgentJobType.OptionAll},
            {OptionListKey.TURNOVER, Share.Global.OptionLst.TurnoverOptLst.Options},
            {OptionListKey.HASPROOFASSETS, Share.Global.OptionLst.HasNotOptLst.Options },
            {OptionListKey.CREDITTYPE, Share.Global.OptionLst.CreditTypeLst.Options },
            {OptionListKey.DOC_TYPE_AGENTMD, Share.Global.OptionLst.DocumentTypeLst.MDAgentOption }
    };
    }
}
