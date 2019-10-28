using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Global;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class OptionListService : IOptionListService {
        private static readonly Dictionary<OptionListKey, string> LOOKUP_KEYS_MAP = new Dictionary<OptionListKey, string>() {
            { OptionListKey.EMPLOYSTATUS, LookupType.EMPLOYSTATUS}, {OptionListKey.ISLISTED, LookupType.YESNO }, {OptionListKey.COMPSCALE, LookupType.COMPSCALE },
            { OptionListKey.ENTERPRISETYPE, LookupType.ENTERPRISETYPE }, {OptionListKey.JOBCATEGORY, LookupType.JOBCATEGORY }, {OptionListKey.JOBTYPE, LookupType.JOBTYPE },
            { OptionListKey.TURNOVER, LookupType.TURNOVER }, {OptionListKey.HASPROOFASSETS, LookupType.HASNOT }, {OptionListKey.DOC_TYPE_AGENTMD, LookupType.DOC_TYPE_AGENTMD },
            { OptionListKey.CREDITTYPE, LookupType.CREDIT_APP_CREDIT_TYPE }
        };
        private static readonly Dictionary<OptionListKey, string> LOOKUP_RM_KEYS_MAP = new Dictionary<OptionListKey, string>() {
            { OptionListKey.MDCOMP, LookupType.MDCOMP }
        };
        private static readonly Dictionary<OptionListKey, OptionListRepository> FactoryKeyMap = new Dictionary<OptionListKey, OptionListRepository>()
        {
            {OptionListKey.CURRCODE, new CurrencyOptionRepository() },
            {OptionListKey.ADDRESS, new AddressListOptionRepository(4) },
            {OptionListKey.NATIONALITY, new CountryOptionRepository() },
            {OptionListKey.COUNTRY, new CountryOptionRepository() },
            {OptionListKey.PROVINCE, new CountryDtlOptionRepository(ConstantString.PROVINCE_LEVEL) },
            {OptionListKey.CITY, new CountryDtlOptionRepository(ConstantString.CITY_LEVEL) },
            {OptionListKey.COUNTY, new CountryDtlOptionRepository(ConstantString.COUNTY_LEVEL) },
            {OptionListKey.COUNTRYDTL, new CountryDtlOptionRepository(null) },
            {OptionListKey.COUNTRYDIALCODE, new CountryDialOptionRepository() },
            {OptionListKey.MDCOMP, new LookupOptionRepository($"|{LookupType.MDCOMP}|") },
            {OptionListKey.LOYALITYRATING, new LoyalityRatingOptionRepository() }
        };

        public Dictionary<OptionListKey, List<OptionView>> GetOptionListBy<T>(List<OptionListKey> pKeys, params T[] param)
        {
            Dictionary<OptionListKey, List<OptionView>> result = new Dictionary<OptionListKey, List<OptionView>>();
            List<Option> staticOptions;
            foreach (OptionListKey key in pKeys)
            {
                if (result.ContainsKey(key))
                    continue;
                if (StaticOptions.OptionListDict.TryGetValue(key, out staticOptions))
                {
                    result.Add(key, staticOptions.Select(opt => new OptionView() { Key = opt.Key, Title = opt.Title }).ToList());
                }
                else
                {
                    result.Add(key, FactoryKeyMap[key]?.GenerateOptions<T>(param));
                }
            }
            return result;
        }

        public List<OptionView> GetOptionListBy<T>(OptionListKey pKey, params T[] param)
        {
            List<Option> staticOptions;
            if (StaticOptions.OptionListDict.TryGetValue(pKey, out staticOptions))
            {
                return staticOptions.Select(opt => new OptionView() { Key = opt.Key, Title = opt.Title }).ToList();
            }
            else
            {
                return FactoryKeyMap[pKey]?.GenerateOptions<T>(param);
            }
        }
    }
}