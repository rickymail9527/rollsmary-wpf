using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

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
            {OptionListKey.LOYALITYRATING, new LoyalityRatingOptionRepository() }
        };

        public Dictionary<OptionListKey, List<OptionView>> GetOptionListBy<T>(List<OptionListKey> pKeys, params T[] param) {
            Dictionary<OptionListKey, List<OptionView>> result = new Dictionary<OptionListKey, List<OptionView>>();
            List<OptionListKey> lookUpKeyList = new List<OptionListKey>();
            List<OptionListKey> lookUpRMKeyList = new List<OptionListKey>();
            foreach (OptionListKey key in pKeys) {
                if (LOOKUP_KEYS_MAP.Keys.Any(k => k == key)) {
                    lookUpKeyList.Add(key);
                } else if (LOOKUP_RM_KEYS_MAP.Keys.Any(k => k == key)) {
                    lookUpRMKeyList.Add(key);
                } else if (!result.ContainsKey(key)) {
                    result.Add(key, FactoryKeyMap[key]?.GenerateOptions<T>(param));
                }
            }
            var repo = new LookupOptionRepository();
            if (lookUpKeyList.Any()) {
                AddLookUpResult(result, LOOKUP_KEYS_MAP, lookUpKeyList, repo.GenerateOptions($"|{string.Join("|", lookUpKeyList.Distinct().Select(key => LOOKUP_KEYS_MAP[key]))}|"));
            }
            if (lookUpRMKeyList.Any()) {
                AddLookUpResult(result, LOOKUP_RM_KEYS_MAP, lookUpRMKeyList, repo.GenerateRMOptions($"|{string.Join("|", lookUpRMKeyList.Distinct().Select(key => LOOKUP_RM_KEYS_MAP[key]))}|"));
            }
            return result;
        }

        private void AddLookUpResult(Dictionary<OptionListKey, List<OptionView>> pFinalResult, Dictionary<OptionListKey, string> pLookKeysMap, List<OptionListKey> pKeyList, List<OptionView> pLookUpResult) {
            var mapResult = pLookUpResult.GroupBy(r => r.RecType).ToDictionary(r => r.Key, r => r.ToList());
            foreach (var key in pKeyList) {
                if (!pFinalResult.ContainsKey(key)) {
                    pFinalResult.Add(key, mapResult[pLookKeysMap[key]]);
                }
            }
        }

        public List<OptionView> GetOptionListBy<T>(OptionListKey pKey, params T[] param) {
            if (LOOKUP_KEYS_MAP.Keys.Any(k => k == pKey)) {
                var repo = new LookupOptionRepository();
                return repo.GenerateOptions($"|{LOOKUP_KEYS_MAP[pKey]}|");
            } else if (LOOKUP_RM_KEYS_MAP.Keys.Any(k => k == pKey)) {
                var repo = new LookupOptionRepository();
                return repo.GenerateRMOptions($"|{LOOKUP_RM_KEYS_MAP[pKey]}|");
            } else {
                return FactoryKeyMap[pKey]?.GenerateOptions<T>(param);
            }
        }
    }
}