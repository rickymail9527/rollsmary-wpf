using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using System;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD {
    public class AgentMDService : IAgentMDService {
        private IAgentMDRepository _agentMDRepository;
        private ICountryOptionRepository _countryOptionRepository;


        public AgentMDService(IAgentMDRepository pAgentMDRepository, ICountryOptionRepository pCountryOptionRepository) {
            _agentMDRepository = pAgentMDRepository;
            _countryOptionRepository = pCountryOptionRepository;
        }
        public GetEAgentMDResult RetrieveEAgentMD(string pAgentCodeIn) {
            return _agentMDRepository.RetrieveEAgentMD(string.Empty, pAgentCodeIn, null, 0, 0, null, string.Empty);
        }

        public GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn) {
            return _agentMDRepository.RetrieveEAgentMDCompInfo(pAgentCodeIn);
        }

        public GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn) {
            return _agentMDRepository.RetrieveEAgentMDOtherInfo(pAgentCodeIn);
        }

        public GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIsNew) {
            return _agentMDRepository.RetrieveEAgentMDInfo(pAgentCodeIn, string.Empty, pIsNew);
        }

        public SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, long pUpdBy) {
            XElement agentMDCompInfoListXML = null, agentMDOtherInfoListXML = null;
            if (pEAgentMDCompInfoList != null) {
                var countryDialOptionList = _countryOptionRepository.RetrieveCountryList();
                foreach (var compInfo in pEAgentMDCompInfoList) {
                    if (!string.IsNullOrEmpty(compInfo.CountryDialCode)) {
                        countryDialOptionList.Where(r => r.CountryCode.Equals(compInfo.CountryDialCode))
                                             .Select(r => { compInfo.CountryCode = r.CountryCode; compInfo.DialCode = r.DialCode?.ToString(); return r; }).FirstOrDefault();
                    }
                }
                agentMDCompInfoListXML = pEAgentMDCompInfoList != null ? XElement.Parse(Xml.Serializer(pEAgentMDCompInfoList)) : null;
            }
            if (pEAgentMDOtherInfoList != null) {
                foreach (var otherInfo in pEAgentMDOtherInfoList) {
                    if (otherInfo.FromMonth > 0 && otherInfo.FromYear > 0) {
                        otherInfo.StartDateTime = new DateTime(otherInfo.FromYear, otherInfo.FromMonth, 1);
                    }
                    if (otherInfo.ToMonth > 0 && otherInfo.ToYear > 0) {
                        otherInfo.EndDateTime = new DateTime(otherInfo.ToYear, otherInfo.ToMonth, 1);
                    }
                }
                agentMDOtherInfoListXML = pEAgentMDOtherInfoList != null ? XElement.Parse(Xml.Serializer(pEAgentMDOtherInfoList)) : null;
            }
            return _agentMDRepository.SetProcessEAgentMD(pAgentCodeIn, null, agentMDCompInfoListXML, agentMDOtherInfoListXML, null, null, pUpdBy, ConstantString.MOBILE_MAIN_COMPNO, null);
        }

        public SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy) {
            return _agentMDRepository.SetEAgentMDInfoByRefRID(pAgentCodeIn, ConstantString.MOBILE_MAIN_COMPNO, pLoyaltyRating, pFundSourceRemark, pUpdBy);
        }
    }
}