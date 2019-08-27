using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.FileDownload;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1
{
    public class ApiGeneralController : ApiSUNControllerBase
    {
        private readonly IOptionListService _optionListService;
        private readonly IDocumentService _documentService;
        public ApiGeneralController(IOptionListService optionListService, IDocumentService documentService)
        {
            _optionListService = optionListService;
            _documentService = documentService;
        }
        #region 1.0 Get
        [HttpPost]
        public IHttpActionResult GetOptionListBy(GetOptionListRt pGetOptionListRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetOptionListRp rp = new GetOptionListRp();
            Func<SUNCRMApiResponseBase, GetOptionListRp> logic = pRp =>
            {
                GetOptionListRp result = (GetOptionListRp)pRp;
                result.Result = _optionListService.GetOptionListBy<string>(pGetOptionListRt.Keys, null);
                return result;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetOptionListByAgentCodeIn(GetOptionListByAgentCodeInRt pGetOptionListRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetOptionListRp rp = new GetOptionListRp();
            Func<SUNCRMApiResponseBase, GetOptionListRp> logic = pRp =>
            {
                GetOptionListRp result = (GetOptionListRp)pRp;
                result.Result = _optionListService.GetOptionListBy<string>(pGetOptionListRt.Keys, pGetOptionListRt.AgentCodeIn);
                return result;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult DownloadDocument(DownloadDocumentRt pDownloadDocumentRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var result = _documentService.GetDocumentFileDataBy(pDownloadDocumentRt.RowID, pDownloadDocumentRt.RefRID);
            if (result == null)
                return ReplyFileNotExistMsg();
            else
            {
                var dataStream = new MemoryStream(result.wFileData.ToArray());
                return new FileDownloadResult(dataStream, Request, result.wDocName);
            }
        }
        #endregion
    }
}