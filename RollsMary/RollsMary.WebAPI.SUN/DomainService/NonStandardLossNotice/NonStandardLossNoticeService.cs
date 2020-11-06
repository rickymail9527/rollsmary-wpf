using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice {
    public class NonStandardLossNoticeService : INonStandardLossNoticeService {
        private INonStandardLossNoticeRepository _nonStandardLossNoticeRepository;
        public NonStandardLossNoticeService(INonStandardLossNoticeRepository pNonStandardLossNoticeRepository, IAutoMapper pAutoMapper) {
            _nonStandardLossNoticeRepository = pNonStandardLossNoticeRepository;
        }

        public List<GetNonStandardLossNoticeTotalItemRp> RetrieveNonStandardLossNoticeTotalByStatus(long pUserID, List<string> pRecTypeKeys, List<char> pRecStatusKeys, string pKeywords) {
            var isRecStatusKeysNotEmpty = pRecStatusKeys != null && pRecStatusKeys.Any();
            var result = _nonStandardLossNoticeRepository.RetrieveNonStandardLossNoticeTotalByStatus(pUserID, pRecTypeKeys != null && pRecTypeKeys.Any() ? $"|{string.Join("|", pRecTypeKeys.Distinct())}|" : null, isRecStatusKeysNotEmpty ? $"|{string.Join("|", pRecStatusKeys.Distinct())}|" : null, pKeywords);

            if (isRecStatusKeysNotEmpty) {
                result.AddRange(pRecStatusKeys
                    .Where(status => !result.Any(r => r.RecStatus == status))
                    .Select(status => new GetNonStandardLossNoticeTotalItemRp() { RecStatus = status }));
            } else {
                result.AddRange(Share.Global.Constants.NonStandardLossNotice.VALID_STATUS_LIST
                    .Where(status => !result.Any(r => r.RecStatus == status))
                    .Select(status => new GetNonStandardLossNoticeTotalItemRp() { RecStatus = (char)status }));
            }
            return result;
        }

        public Tuple<int, List<GetNonStandardLossNoticeListItemRp>> RetrieveNonStandardLossNoticeListByStatus(long pUserID, List<string> pRecTypeKeys, List<char> pRecStatusKeys, string pKeywords, int pPage, int pPageSize) {
            return _nonStandardLossNoticeRepository.RetrieveNonStandardLossNoticeListByStatus(pUserID, pRecTypeKeys != null && pRecTypeKeys.Any() ? $"|{string.Join("|", pRecTypeKeys.Distinct())}|" : null, pRecStatusKeys != null && pRecStatusKeys.Any() ? $"|{string.Join("|", pRecStatusKeys.Distinct())}|" : null, pKeywords, pPage, pPageSize);
        }

        public GetNonStandardLossNoticeBaseRp RetrieveNonStandardLossNoticeBy(long pRowID, long pUserID) {
            return _nonStandardLossNoticeRepository.RetrieveNonStandardLossNoticeBy(pRowID, pUserID);
        }

        public SetNonStandardLossNoticeRp SetNonStandardLossNotice(SetNonStandardLossNotice[] pNonStandardLossNoticeList, long executedBy) {
            return _nonStandardLossNoticeRepository.SetNonStandardLossNotice(pNonStandardLossNoticeList != null && pNonStandardLossNoticeList.Any() ? JsonConvert.SerializeObject(pNonStandardLossNoticeList) : null, executedBy, ConstantString.MOBILE_MAIN_COMPNO);
        }
    }
}