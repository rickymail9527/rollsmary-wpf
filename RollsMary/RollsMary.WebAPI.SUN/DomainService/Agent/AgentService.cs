using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using MultipartDataMediaFormatter.Infrastructure;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiAgent;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public class AgentService : IAgentService
    {
        private IAgentRepository _agentRepository;
        private const int MAX_PREVIOUS_MONTHS = 2;
        private const string TRAN_YEARMTH_FORMAT = "yyyyMM";
        private readonly DateTime CURRENT_DATE, MAX_PREVIOUS_DATE;
        private readonly BaseInfo _documentRepository;
        private readonly DocumentRepository _ownDocRepository;
        public AgentService(IAgentRepository pAgentRepository, BaseInfo pDocumentRepository, DocumentRepository pOwnDocRepository)
        {
            _agentRepository = pAgentRepository;
            CURRENT_DATE = DateTime.Today;
            MAX_PREVIOUS_DATE = CURRENT_DATE.AddMonths(-MAX_PREVIOUS_MONTHS).AddDays(-CURRENT_DATE.Day + 1);
            _documentRepository = pDocumentRepository;
            _ownDocRepository = pOwnDocRepository;
        }
        public GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn)
        {
            var dbResult = _agentRepository.RetrieveAgentAchievementSummary(pAgentCodeIn, "N", string.Empty, 
                pAmtType => (string.Compare(pAmtType, AgentAchievement.ROLLING, true) == 0 || string.Compare(pAmtType, AgentAchievement.WIN_LOSS) == 0),
                CheckTranRecordsDateNotExpireMaxPreviousMonths);
            GetAgentAchievementSummary result = new GetAgentAchievementSummary();
            result.CreatedDate = dbResult.CreatedDate;
            result.TotalCreatedDays = (int)(CURRENT_DATE - result.CreatedDate).TotalDays;
            decimal? totalRollings, totalWinLosses;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.ROLLING, out totalRollings);
            result.Latest3MonthsTotalRollings = totalRollings ?? 0;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.WIN_LOSS, out totalWinLosses);
            result.Latest3MonthsTotalWinLosses = totalWinLosses ?? 0;
            return result;
        }

        private bool CheckTranRecordsDateNotExpireMaxPreviousMonths(string pYearMth)
        {
            DateTime date;

            if (DateTime.TryParseExact(pYearMth,
                                       TRAN_YEARMTH_FORMAT,
                                       System.Globalization.CultureInfo.InvariantCulture,
                                       System.Globalization.DateTimeStyles.None,
                                       out date))
            {
                if (date.Date.CompareTo(MAX_PREVIOUS_DATE) >= 0 && date.Date.CompareTo(CURRENT_DATE) <= 0)
                    return true;
            }
            return false;
        }

        public GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn)
        {
            return _agentRepository.RetrieveAgentCreditSummary(pAgentCodeIn);
        }

        public async Task<List<long>> ManageDocuments(long pAgentRowID, List<HttpFile> pFileList, long[] pRowIDList, string[] pTypeList, string[] pDescList, RecordStatus[] pRecordStatusList, long pUpdBy)
        {
            var cageCodeIn = _agentRepository.GetCageCodeInBy(ConstantString.MOBILE_DOC_MAIN_COMPNO);
            if (string.IsNullOrWhiteSpace(cageCodeIn))
            {
                throw new Exception($"There is not cageCodeIn for the compNo: {ConstantString.MOBILE_DOC_MAIN_COMPNO}.");
            }
            var currentTime = DateTime.UtcNow.AddHours(8);
            List<Task<long?>> taskList = new List<Task<long?>>();
            int i = 0;
            foreach (var postedFile in pFileList)
            {
                long rowID = pRowIDList.Length > i ? pRowIDList[i] : 0;
                string type = pTypeList.Length > i ? pTypeList[i] : string.Empty;
                string desc = pDescList.Length > i ? pDescList[i] : string.Empty;
                RecordStatus recordStatus = pRecordStatusList.Length > i ? pRecordStatusList[i] : RecordStatus.UNKNOWN;
                taskList.Add(Task<long?>.Factory.StartNew(() => SetDocument(pAgentRowID, postedFile, rowID, type, desc, recordStatus, cageCodeIn, currentTime, pUpdBy)));
                i++;
            }
            return await Task.WhenAll(taskList.ToArray()).ContinueWith(rowIDs => rowIDs.Result.Where(r => r.HasValue).Select(r => r.Value).ToList());
        }

        private long? SetDocument(long pAgentRowID, HttpFile pFile, long pRowID, string pType, string pDesc, RecordStatus pRecordStatus, string pCageCodeIn, DateTime pCurrentTime, long pUpdBy)
        {
            int? pErrCode = null;
            string pMsg = null;

            List<GetDocumentResult> pDocumentModel = new List<GetDocumentResult>();
            string ext = Path.GetExtension(pFile.FileName);

            pDocumentModel.Add(new GetDocumentResult()
            {
                RowID = pRowID,
                wCageCodeIn = pCageCodeIn,
                wCompNo = ConstantString.MOBILE_DOC_MAIN_COMPNO,
                wRefTable = ConstantString.AGENT_TABLE_NAME,
                wRefRID = pAgentRowID,
                wType = pType,
                wUpdDt = pCurrentTime,
                wCategory = ConstantString.DOCUMENT_CAT_AGENT,
                wDesc = pDesc ?? string.Empty,
                wDocExt = ext.Length > 1 ? ext.Substring(1) : ext,
                wDocName = pFile?.FileName,
                wUpdBy = pUpdBy,
                wSysRemark = ConstantString.MOBILE_DOC_MAIN_COMPNO.ToString()
            });
            SetDocumentRt rt = new SetDocumentRt()
            {
                bActionType = (char)pRecordStatus,
                pDocumentModel = pDocumentModel,
                pByteFile = pRecordStatus == RecordStatus.INSERT ? pFile?.Buffer : null,
                bMainCompNo = ConstantString.MOBILE_DOC_MAIN_COMPNO
            };
            return _documentRepository.SetDocument(rt, ref pErrCode, ref pMsg).Select(r => r.RowID).FirstOrDefault();
        }

        public Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveEAgentDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize)
        {
            var cageCodeIn = _agentRepository.GetCageCodeInBy(ConstantString.MOBILE_DOC_MAIN_COMPNO);
            if (string.IsNullOrWhiteSpace(cageCodeIn))
            {
                throw new Exception($"There is not cageCodeIn for the compNo: {ConstantString.MOBILE_DOC_MAIN_COMPNO}.");
            }
            return _ownDocRepository.GetDocumentByCategoryAndTypes(pAgentRowID, ConstantString.DOCUMENT_CAT_AGENT, $"|{string.Join("|", pTypeList == null ? CreditApplicationDocumentType.TYPE_LIST : pTypeList.Distinct().Select(type => type))}|", pPage, pPageSize);
        }

        public GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pAgentRowID)
        {
            var cageCodeIn = _agentRepository.GetCageCodeInBy(ConstantString.MOBILE_DOC_MAIN_COMPNO);
            if (string.IsNullOrWhiteSpace(cageCodeIn))
            {
                throw new Exception($"There is not cageCodeIn for the compNo: {ConstantString.MOBILE_DOC_MAIN_COMPNO}.");
            }
            return _ownDocRepository.GetDocumentFileDataBy(pRowID, pAgentRowID);
        }
    }
}