using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.CreditControl {
    public interface ICreditControlService {
        Tuple<int, List<GetCreditControlAssetByAgentCodeInItemRp>> GetCreditControlAssetByAgentCodeIn(string pAgentCodeIn, int pPage, int pPageSize);
        List<GetCreditControlItemRp> GetCreditControl(string pAgentCodeIn);
        SetCreditControlAssetRp SetCreditControlAsset(SetCreditControlAsset[] pCreditControlAssetList, long updBy);
        SetCreditControlRp SetCreditControl(SetCreditControl[] pCreditControlList, long updBy);
        Tuple<int, List<GetAgentCreditHistoryItemRp>> GetAgentCreditHistory(string pAgentCodeIn, string pYearMth, int pPage, int pPageSize);
        List<GetCreditControlContactPastSolutionItemRp> GetCreditControlContactPastSolution(string pAgentCodeIn, bool pIsShowAll);
        List<GetCreditControlContactPastResponseItemRp> GetCreditControlContactPastResponse(string pAgentCodeIn, bool pIsShowAll);
        Tuple<int, List<GetCreditControlAgentDocumentItemRp>> GetCreditControlAgentDocument(string pAgentCodeIn, bool pIncludeSubsidiary, char? pStatus, char pSizeType, int pPage, int pPageSize);
    }
}