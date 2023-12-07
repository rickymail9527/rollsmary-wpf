using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.CreditControl {
    public interface ICreditControlRepository {
        Tuple<int, List<GetCreditControlAssetByAgentCodeInItemRp>> GetCreditControlAssetByAgentCodeIn(string pAgentCodeIn, int pPage, int pPageSize);
        List<GetCreditControlItemRp> GetCreditControl(string pAgentCodeIn);
        SetCreditControlAssetRp SetCreditControlAsset(string pBaseJson, string pJson, int pMainCompNo);
        SetCreditControlRp SetCreditControl(string pBaseJson, string pJson, int pMainCompNo);
        Tuple<int, List<GetAgentCreditHistoryItemRp>> GetAgentCreditHistory(string pAgentCodeIn, string pYearMth, int pPage, int pPageSize);
        List<GetCreditControlContactPastSolutionItemRp> GetCreditControlContactPastSolution(string pAgentCodeIn, bool pIsShowAll);
        List<GetCreditControlContactPastResponseItemRp> GetCreditControlContactPastResponse(string pAgentCodeIn, bool pIsShowAll);
        Tuple<int, List<GetCreditControlAgentDocumentItemRp>> GetCreditControlAgentDocument(string pAgentCodeIn, bool pIncludeSubsidiary, char? pStatus, char pSizeType, int pPage, int pPageSize);
    }
}