using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public interface IAgentService
    {
        GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
        Task<List<long>> ManageDocuments(long pAgentRowID, List<FileInfoRt> pFileInfoList, long pUpdBy);
        Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveEAgentDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize);
    }
}