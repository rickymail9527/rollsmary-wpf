using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.Agent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc {
    public class DocumentService : IDocumentService {
        private readonly DocumentRepository _ownDocRepository;
        private readonly BaseInfo _documentRepository;
        private IAgentRepository _agentRepository;
        private readonly IAutoMapper _autoMapper;
        public DocumentService(DocumentRepository pOwnDocRepository, BaseInfo pDocumentRepository, IAgentRepository pAgentRepository, IAutoMapper pAutoMapper) {
            _ownDocRepository = pOwnDocRepository;
            _documentRepository = pDocumentRepository;
            _agentRepository = pAgentRepository;
            _autoMapper = pAutoMapper;
        }
        public GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pRefRID) {
            var result = _autoMapper.Mapper.Map<GetDocumentFileData, GetDocumentByRowIDRp>(_ownDocRepository.GetDocumentFileDataBy(pRowID, pRefRID));
            GetDocumentByRowIDRp rp = new GetDocumentByRowIDRp();
            rp.wSuccess = true;
            if (result != null) {
                rp.wDocName = result.wDocName;
                rp.wFileData = result.wFileData;
            }
            return rp;
        }

        public async Task<List<long>> ManageDocuments(string pCategory, List<FileInfoRt> pFileInfoList, long pUpdBy) {
            var cageCodeIn = _agentRepository.GetCageCodeInBy(ConstantString.MOBILE_DOC_MAIN_COMPNO);
            if (string.IsNullOrWhiteSpace(cageCodeIn)) {
                throw new Exception($"There is not cageCodeIn for the compNo: {ConstantString.MOBILE_DOC_MAIN_COMPNO}.");
            }
            var currentTime = DateTime.UtcNow.AddHours(8);
            List<Task<long?>> taskList = new List<Task<long?>>();
            LoginInfo.wCompMainNo = ConstantString.MOBILE_DOC_MAIN_COMPNO;
            foreach (var postedFile in pFileInfoList) {
                long rowID = postedFile.RowID;
                string type = postedFile.Type;
                string desc = postedFile.Desc;
                DocumentStatus? recStatus = postedFile.RecStatus;
                DocumentSizeType? sizeType = postedFile.SizeType;
                RecordStatus recordStatus = postedFile.RecordStatus;
                string refTable = postedFile.RefTable;
                long refRID = postedFile.RefRID;
                taskList.Add(Task<long?>.Factory.StartNew(() => SetDocument(refRID, refTable, pCategory, string.IsNullOrWhiteSpace(postedFile.File) ? null : Convert.FromBase64String(postedFile.File), postedFile.FileName, rowID, type, desc, recStatus, sizeType, recordStatus, cageCodeIn, currentTime, pUpdBy)));
                Thread.Sleep(1000);//avoid same Guids when generating a new guid at the same time
            }
            return await Task.WhenAll(taskList.ToArray()).ContinueWith(rowIDs => rowIDs.Result.Where(r => r.HasValue).Select(r => r.Value).ToList());
        }

        private long? SetDocument(long pRefRID, string pRefTable, string pCategory, byte[] pFile, string pFileName, long pRowID, string pType, string pDesc, DocumentStatus? pStatus, DocumentSizeType? pSizeType, RecordStatus pRecordStatus, string pCageCodeIn, DateTime pCurrentTime, long pUpdBy) {
            int? pErrCode = null;
            string pMsg = null;

            List<GetDocumentResult> pDocumentModel = new List<GetDocumentResult>();
            string ext = string.IsNullOrWhiteSpace(pFileName) ? string.Empty : Path.GetExtension(pFileName);

            pDocumentModel.Add(new GetDocumentResult() {
                RowID = pRowID,
                wCageCodeIn = pCageCodeIn,
                wCompNo = ConstantString.MOBILE_DOC_MAIN_COMPNO,
                wRefTable = pRefTable,
                wRefRID = pRefRID,
                wType = pType,
                wUpdDt = pCurrentTime,
                wCategory = pCategory,
                wDesc = pDesc ?? string.Empty,
                wStatus = (char?)pStatus,
                wSizeType = (char?)pSizeType,
                wDocExt = ext.Length > 1 ? ext.Substring(1) : ext,
                wDocName = Path.GetFileNameWithoutExtension(pFileName),
                wUpdBy = pUpdBy,
                wSysRemark = ConstantString.MOBILE_DOC_MAIN_COMPNO.ToString()
            });
            SetDocumentRt rt = new SetDocumentRt() {
                bActionType = (char)pRecordStatus,
                pDocumentModel = pDocumentModel,
                pByteFile = pRecordStatus == RecordStatus.INSERT ? pFile : null,
                bMainCompNo = ConstantString.MOBILE_DOC_MAIN_COMPNO
            };
            return _documentRepository.SetDocument(rt, ref pErrCode, ref pMsg).Select(r => r.RowID).FirstOrDefault();
        }
    }
}