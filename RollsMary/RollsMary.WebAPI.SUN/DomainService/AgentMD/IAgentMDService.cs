using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD {
    public interface IAgentMDService {
        GetEAgentMDResult RetrieveEAgentMD(string pAgentCodeIn);

        GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn);

        GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn);

        GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIsNew);

        GetEAgentMDTelListRp RetrieveEAgentMDTelList(string pAgentCodeIn, string pRecType);

        SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, SetEAgentMDCompInfo[] pEAgentMDCompInfoList, SetEAgentMDOtherInfo[] pEAgentMDOtherInfoList, SetEAgentMDTel[] pEAgentMDTelList, long pUpdBy);

        SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy);

        Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveCompDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize);
    }
}