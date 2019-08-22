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

        GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn, long pUserID);

        GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn, long pUserID);

        GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIDNo, string pIsNew, long pUserID);

        SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, char pActionType, long pUpdBy);

        SetEAgentMDRp SetEAgentMDInfoByRefRID(long pRefRID, string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy);
    }
}