using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD {
    public class AgentMDService : IAgentMDService {
        private readonly IAgentMDRepository _agentMDRepository;
        private readonly ICountryOptionRepository _countryOptionRepository;
        private readonly IDocumentRepository _ownDocRepository;


        public AgentMDService(IAgentMDRepository pAgentMDRepository, ICountryOptionRepository pCountryOptionRepository, IDocumentRepository pOwnDocRepository) {
            _agentMDRepository = pAgentMDRepository;
            _countryOptionRepository = pCountryOptionRepository;
            _ownDocRepository = pOwnDocRepository;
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

        public GetEAgentMDTelListRp RetrieveEAgentMDTelList(long pRefRID, string pRecType) {
            return _agentMDRepository.RetrieveEAgentMDTelList(pRefRID, pRecType);
        }

        public SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, long pUpdBy) {
            XElement agentMDCompInfoListXML = null, agentMDOtherInfoListXML = null, agentMDTelListXML = null;
            if (pEAgentMDCompInfoList != null) {
                int tmpRowID = 1;
                var countryDialOptionList = _countryOptionRepository.RetrieveCountryList();
                List<SetEAgentMDCompTel> agentMDTelList = null;
                foreach (var compInfo in pEAgentMDCompInfoList) {
                    if (compInfo.RecordState == RecordStatus.INSERT)
                        compInfo.RowID = tmpRowID++;
                    if (!string.IsNullOrEmpty(compInfo.CountryDialCode)) {
                        countryDialOptionList.Where(r => r.CountryCode.Equals(compInfo.CountryDialCode))
                                             .Select(r => { compInfo.CountryCode = r.CountryCode; compInfo.DialCode = r.DialCode?.ToString(); return r; }).FirstOrDefault();
                    }

                    if (compInfo.AgentMDTelList.Any() && agentMDTelList == null)
                        agentMDTelList = new List<SetEAgentMDCompTel>();
                    foreach (var tel in compInfo.AgentMDTelList) {
                        tel.RefRID = compInfo.RowID;
                        if (!string.IsNullOrEmpty(tel.CountryCode)) {
                            countryDialOptionList.Where(r => r.CountryCode.Equals(tel.CountryCode))
                                                 .Select(r => { tel.CountryCode = r.CountryCode; tel.DialCode = r.DialCode?.ToString(); return r; }).FirstOrDefault();
                        }
                    }
                    agentMDTelList.AddRange(compInfo.AgentMDTelList);
                }
                agentMDCompInfoListXML = pEAgentMDCompInfoList != null ? XElement.Parse(Xml.Serializer(pEAgentMDCompInfoList)) : null;
                agentMDTelListXML = agentMDTelList != null ? XElement.Parse(Xml.Serializer(agentMDTelList.ToArray())) : null;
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
            return _agentMDRepository.SetProcessEAgentMD(pAgentCodeIn, null, agentMDCompInfoListXML, agentMDOtherInfoListXML, agentMDTelListXML, null, pUpdBy, ConstantString.MOBILE_MAIN_COMPNO, null);
        }

        public SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy) {
            return _agentMDRepository.SetEAgentMDInfoByRefRID(pAgentCodeIn, ConstantString.MOBILE_MAIN_COMPNO, pLoyaltyRating, pFundSourceRemark, pUpdBy);
        }

        public Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveCompDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize) {
            return _ownDocRepository.GetDocumentByCategoryAndTypes(pAgentRowID, ConstantString.DOCUMENT_CAT_AGENTMD, pTypeList == null ? AgentMDCompInfoDocumentType.TYPE_LIST : pTypeList, new DocumentStatus[1] { DocumentStatus.ACTIVE }, pPage, pPageSize);
        }
    }
}