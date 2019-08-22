using MultipartDataMediaFormatter.Infrastructure;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public interface IAgentService
    {
        GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
        Task<List<long>> ManageDocuments(long pAgentRowID, List<HttpFile> pFileList, long[] pRowIDList, string[] pTypeList, string[] pDescList, RecordStatus[] pRecordStatusList, long pUpdBy);
        Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveEAgentDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize);
        GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pAgentRowID);
    }
}