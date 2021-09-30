using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice {
    public class NonStandardLossNoticeRepository : BaseRepository, INonStandardLossNoticeRepository {
        private IAutoMapper _autoMapper;
        public NonStandardLossNoticeRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }

        public List<GetNonStandardLossNoticeTotalItemRp> RetrieveNonStandardLossNoticeTotalByStatus(long pUserID, string pRecTypeKeys, string pRecStatusKeys, string pKeywords) {
            Func<SUN_SUNERPDataContext, List<GetNonStandardLossNoticeTotalItemRp>> logic =
                dc => _autoMapper.Mapper.Map<IEnumerable<SUN_GetNonStandardLossNoticeTotalByStatusResult>, IEnumerable<GetNonStandardLossNoticeTotalItemRp>>(dc.SUN_GetNonStandardLossNoticeTotalByStatus(pUserID, pRecTypeKeys, pRecStatusKeys, pKeywords)).ToList();
            return RetrieveDataFromSUNERP(logic);
        }

        public Tuple<int, List<GetNonStandardLossNoticeListItemRp>> RetrieveNonStandardLossNoticeListByStatus(long pUserID, string pRecTypeKeys, string pRecStatusKeys, string pKeywords, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetNonStandardLossNoticeListItemRp>>> logic =
                dc => {
                    int recordCount = 0;
                    var result = dc.SUN_GetNonStandardLossNoticeListByStatus(pUserID, pRecTypeKeys, pRecStatusKeys, pKeywords, pPage, pPageSize).GroupBy(record => new {
                        record.RowID,
                        record.CompNo,
                        record.AgentCodeIn,
                        record.RefNo,
                        record.Title,
                        record.Reason,
                        record.RecType,
                        record.RecTypeName,
                        record.RecDate,
                        record.RecStatus,
                        record.RecStatusName,
                        record.CrtTimestamp,
                        record.CrtBy,
                        record.CrtByCName,
                        record.CrtByUsrID,
                        record.UpdDT,
                        record.UpdBy,
                        record.UpdByCName,
                        record.SubmittedDT,
                        record.AgentCode_Display,
                        record.AgentCName,
                        record.AgentEName,
                        record.AgentNickName,
                        record.AgentAccountType,
                        record.AgentType,
                        record.RecordCount
                    })
                    .Select(record => {
                        if (recordCount <= 0)
                            recordCount = record.Key.RecordCount ?? 0;
                        return new GetNonStandardLossNoticeListItemRp() {
                            RowID = record.Key.RowID.Value,
                            CompNo = record.Key.CompNo.Value,
                            AgentCodeIn = record.Key.AgentCodeIn,
                            RefNo = record.Key.RefNo,
                            Title = record.Key.Title,
                            Reason = record.Key.Reason,
                            RecType = record.Key.RecType,
                            RecTypeName = record.Key.RecTypeName,
                            RecDate = record.Key.RecDate,
                            RecStatus = record.Key.RecStatus.Value,
                            RecStatusName = record.Key.RecStatusName,
                            CrtTimestamp = record.Key.CrtTimestamp.Value,
                            CrtBy = record.Key.CrtBy.Value,
                            CrtByCName = record.Key.CrtByCName,
                            CrtByUsrID = record.Key.CrtByUsrID,
                            UpdDT = record.Key.UpdDT.Value,
                            UpdBy = record.Key.UpdBy.Value,
                            UpdByCName = record.Key.UpdByCName,
                            SubmittedDT = record.Key.SubmittedDT,
                            AgentCode_Display = record.Key.AgentCode_Display,
                            AgentCName = record.Key.AgentCName,
                            AgentEName = record.Key.AgentEName,
                            AgentNickName = record.Key.AgentNickName,
                            AgentAccountType = record.Key.AgentAccountType,
                            AgentType = record.Key.AgentType,
                            AgentAccountTypeLabel = record.Select(r => new GetNonStandardLossNoticeListItemAgentLabel() { Title = r.AgentAccountTypeLabelTitle, FontColor = r.AgentAccountTypeLabelFontColor, BackgroundColor = r.AgentAccountTypeLabelBackGroundColor }).ToList(),
                            AgentTypeLabel = record.Select(r => new GetNonStandardLossNoticeListItemAgentLabel() { Title = r.AgentTypeLabelTitle, FontColor = r.AgentTypeLabelFontColor, BackgroundColor = r.AgentTypeLabelBackgroundColor }).ToList()
                        };
                    }).ToList();
                    return new Tuple<int, List<GetNonStandardLossNoticeListItemRp>>(recordCount, result);
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public GetNonStandardLossNoticeBaseRp RetrieveNonStandardLossNoticeBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetNonStandardLossNoticeBaseRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetNonStandardLossNoticeResult, GetNonStandardLossNoticeBaseRp>(dc.SUN_GetNonStandardLossNotice(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public SetNonStandardLossNoticeRp SetNonStandardLossNotice(string pJson, long pExecutedBy, int pMainCompNo) {

            Func<SUN_SUNERPDataContext, SetNonStandardLossNoticeRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetNonStandardLossNoticeRp rp = new SetNonStandardLossNoticeRp();
                    var result = dc.SUN_SetNonStandardLossNotice(pJson, pMainCompNo, pExecutedBy, 0, ref errCode, ref errMsg).ToList();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.RowIDList = result?.Select(r => r.RowID).ToList();
                    rp.RecordCount = rp.RowIDList.Count;
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }
    }
}