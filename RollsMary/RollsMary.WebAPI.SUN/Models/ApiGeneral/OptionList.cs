using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    public enum OptionListKey
    {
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
        DOC_TYPE_AGENTMD
    }
    public static class StaticOptions
    {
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