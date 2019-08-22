using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Web;
using MultipartDataMediaFormatter.Infrastructure;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD
{
    public interface IAgentMDService
    {
        GetEAgentMDResult RetrieveEAgentMD(string pAgentCodeIn);

        List<GetEAgentMDCompInfoRp> RetrieveEAgentMDCompInfo(long pRefRID);

        List<GetEAgentMDOtherInfoRp> RetrieveEAgentMDOtherInfo(long pRefRID);

        GetEAgentMDInfoRp RetrieveEAgentMDInfo(long pRefRID, string pAgentCodeIn, string pIDNo, string pIsNew);

        SetEAgentMDRp SetProcessEAgentMD(SetEAgentMDRt pEAgentMD, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, char pActionType);

        SetEAgentMDRp SetEAgentMDInfoByRefRID(long pRefRID, string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy);
    }
}