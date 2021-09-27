using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice {
    public interface INonStandardLossNoticeRepository {
        List<GetNonStandardLossNoticeTotalItemRp> RetrieveNonStandardLossNoticeTotalByStatus(long pUserID, string pRecTypeKeys, string pRecStatusKeys, string pKeywords);

        Tuple<int, List<GetNonStandardLossNoticeListItemRp>> RetrieveNonStandardLossNoticeListByStatus(long pUserID, string pRecTypeKeys, string pRecStatusKeys, string pKeywords, int pPage, int pPageSize);

        GetNonStandardLossNoticeBaseRp RetrieveNonStandardLossNoticeBy(long pRowID, long pUserID);

        SetNonStandardLossNoticeRp SetNonStandardLossNotice(string pJson, long pExecutedBy, int pMainCompNo);
    }
}