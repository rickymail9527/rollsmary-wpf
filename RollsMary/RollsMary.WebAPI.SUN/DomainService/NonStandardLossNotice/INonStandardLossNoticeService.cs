using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice {
    public interface INonStandardLossNoticeService {
        List<GetNonStandardLossNoticeTotalItemRp> RetrieveNonStandardLossNoticeTotalByStatus(long pUserID, List<string> pRecTypeKeys, List<char> pRecStatusKeys, string pKeywords);

        Tuple<int, List<GetNonStandardLossNoticeListItemRp>> RetrieveNonStandardLossNoticeListByStatus(long pUserID, List<string> pRecTypeKeys, List<char> pRecStatusKeys, string pKeywords, int pPage, int pPageSize);

        GetNonStandardLossNoticeBaseRp RetrieveNonStandardLossNoticeBy(long pRowID, long pUserID);

        SetNonStandardLossNoticeRp SetNonStandardLossNotice(SetNonStandardLossNotice[] pNonStandardLossNoticeList, long executedBy);
    }
}