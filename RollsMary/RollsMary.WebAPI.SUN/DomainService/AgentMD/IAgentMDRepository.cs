using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD {
    public interface IAgentMDRepository {
        GetEAgentMDResult RetrieveEAgentMD(string pRefNo, string pAgentCodeIn, string pAgentCName, long pTeamRid, long pUserRid, string pIDNo, string pIsAgent);

        GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn);

        GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn);

        GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIDNo, string pIsNew);

        GetEAgentMDTelListRp RetrieveEAgentMDTelList(string pAgentCodeIn, string pRecType);

        SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, XElement pAgentMDInfoXML, XElement pAgentMDCompInfoXML, XElement pAgentMDOtherInfoXML, XElement pAgentMDTelXML, char? pActionType, long? pUpdBy, int pMainCompNo, string pNonceToken);

        SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, int pMainCompNo, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy);
    }
}