using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD
{
    public interface IAgentMDRepository
    {
        GetEAgentMDResult RetrieveEAgentMD(string pRefNo, string pAgentCodeIn, string pAgentCName, long pTeamRid, long pUserRid, string pIDNo, string pIsAgent);

        GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn, long pUserID);

        GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn, long pUserID);

        GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIDNo, string pIsNew, long pUserID);

        SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, XElement pAgentMDInfoXML, XElement pAgentMDCompInfoXML, XElement pAgentMDOtherInfoXML, XElement pAgentMDTelXML, char pActionType, long? pUpdBy, int pMainCompNo, string pNonceToken);

        SetEAgentMDRp SetEAgentMDInfoByRefRID(long pRefRID, string pAgentCodeIn, int pMainCompNo, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy);
    }
}