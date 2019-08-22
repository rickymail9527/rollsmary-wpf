using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Web;
using System.Xml.Linq;
using MultipartDataMediaFormatter.Infrastructure;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.AutoMapper;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD
{
    public class AgentMDService : IAgentMDService
    {
        private IAgentMDRepository _agentMDRepository;
        private IAutoMapper _autoMapper;
        private ICountryOptionRepository _countryOptionRepository;
        
        
        public AgentMDService(IAgentMDRepository pAgentMDRepository, IAutoMapper pAutoMapper, ICountryOptionRepository pCountryOptionRepository)
        {
            _agentMDRepository = pAgentMDRepository;
            _autoMapper = pAutoMapper;
            _countryOptionRepository = pCountryOptionRepository;
        }
        public GetEAgentMDResult RetrieveEAgentMD(string pAgentCodeIn)
        {
            return _agentMDRepository.RetrieveEAgentMD(string.Empty, pAgentCodeIn, null, 0, 0, null, string.Empty);
        }

        public List<GetEAgentMDCompInfoRp> RetrieveEAgentMDCompInfo(long pRefRID)
        {
            return _agentMDRepository.RetrieveEAgentMDCompInfo(pRefRID);
        }

        public List<GetEAgentMDOtherInfoRp> RetrieveEAgentMDOtherInfo(long pRefRID)
        {
            return _agentMDRepository.RetrieveEAgentMDOtherInfo(pRefRID);
        }

        public GetEAgentMDInfoRp RetrieveEAgentMDInfo(long pRefRID, string pAgentCodeIn, string pIDNo, string pIsNew)
        {
            return _agentMDRepository.RetrieveEAgentMDOtherInfo(pRefRID, pAgentCodeIn, pIDNo, pIsNew);
        }

        public SetEAgentMDRp SetProcessEAgentMD(SetEAgentMDRt pEAgentMD, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, char pActionType)
        {
            XElement agentMDCompInfoListXML = null, agentMDOtherInfoListXML = null;
            if (pEAgentMDCompInfoList != null)
            {
                var countryDialOptionList = _countryOptionRepository.RetrieveCountryList();
                foreach (var compInfo in pEAgentMDCompInfoList)
                {
                    if (!string.IsNullOrEmpty(compInfo.CountryDialCode))
                    {
                        countryDialOptionList.Where(r => r.wCountryCode.Equals(compInfo.CountryDialCode))
                                             .Select(r => { compInfo.wCountryCode = r.wCountryCode; compInfo.wDialCode = r.wDialCode?.ToString(); return r; }).FirstOrDefault();
                    }
                }
                agentMDCompInfoListXML = pEAgentMDCompInfoList != null ? XElement.Parse(Xml.Serializer(pEAgentMDCompInfoList)) : null;
            }
            if(pEAgentMDOtherInfoList != null)
            {
                foreach(var otherInfo in pEAgentMDOtherInfoList)
                {
                    if(otherInfo.wFromMonth > 0 && otherInfo.wFromYear > 0)
                    {
                        otherInfo.wStartDateTime = new DateTime(otherInfo.wFromYear, otherInfo.wFromMonth, 1);
                    }
                    if (otherInfo.wToMonth > 0 && otherInfo.wToYear > 0)
                    {
                        otherInfo.wEndDateTime = new DateTime(otherInfo.wToYear, otherInfo.wToMonth, 1);
                    }
                }
                agentMDOtherInfoListXML = pEAgentMDOtherInfoList != null ? XElement.Parse(Xml.Serializer(pEAgentMDOtherInfoList)) : null;
            }
            var agentMDXML = pEAgentMD != null ? XElement.Parse($"<DataSet>{Xml.Serializer(pEAgentMD)}</DataSet>") : null;
            return _agentMDRepository.SetProcessEAgentMD(agentMDXML, null, agentMDCompInfoListXML, agentMDOtherInfoListXML, null, pActionType, null, ConstantString.MOBILE_MAIN_COMPNO, null);
        }

        public SetEAgentMDRp SetEAgentMDInfoByRefRID(long pRefRID, string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy)
        {
            return _agentMDRepository.SetEAgentMDInfoByRefRID(pRefRID, pAgentCodeIn, ConstantString.MOBILE_MAIN_COMPNO, pLoyaltyRating, pFundSourceRemark, pUpdBy);
        }
    }
}