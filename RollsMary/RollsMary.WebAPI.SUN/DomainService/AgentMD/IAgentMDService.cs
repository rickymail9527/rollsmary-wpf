using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD {
    public interface IAgentMDService {
        GetEAgentMDResult RetrieveEAgentMD(string pAgentCodeIn);

        GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn);

        GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn);

        GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIsNew);

        SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, long pUpdBy);

        SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy);
    }
}