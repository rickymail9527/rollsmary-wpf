using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public abstract class ApiSUNControllerBase : ApiController {
        protected const int ERR_CODE_VALIDATION = 101;
        protected const int ERR_CODE_NO_RECORD_UPDATE = 301;
        protected const int ERR_CODE_FILE_NOT_EXIST = 404;
        protected SUNCRMApiResponseBase Execute<T>(SUNCRMApiResponseBase pRp, Func<SUNCRMApiResponseBase, T> logic) {
            if (pRp != null) {
                pRp.wCode = 0;
                pRp.wSuccess = true;
                pRp.wMessage = string.Empty;
            }
            try {
                return logic(pRp) as SUNCRMApiResponseBase;
            } catch (Exception e) {
                if (pRp == null)
                    pRp = new SUNCRMApiResponseBase();
                pRp.wCode = 999;
                pRp.wSuccess = false;
                pRp.wMessage = e.Message;
            }
            return pRp;
        }

        protected async Task<SUNCRMApiResponseBase> ExecuteAsync<T>(SUNCRMApiResponseBase pRp, Func<SUNCRMApiResponseBase, Task<T>> logic) {
            if (pRp != null) {
                pRp.wCode = 0;
                pRp.wSuccess = true;
                pRp.wMessage = string.Empty;
            }
            try {
                return await logic(pRp) as SUNCRMApiResponseBase;
            } catch (Exception e) {
                if (pRp == null)
                    pRp = new SUNCRMApiResponseBase();
                pRp.wCode = 999;
                pRp.wSuccess = false;
                pRp.wMessage = e.Message;
            }
            return await Task.Run(() => pRp);
        }

        protected IHttpActionResult CheckRequestValid() {
            if (!ModelState.IsValid) {
                var rp = new SUNCRMApiResponseBase() {
                    wCode = ERR_CODE_VALIDATION,
                    wSuccess = false,
                    wMessage = string.Join("\n\r", ModelState.Values.Select(err => String.Concat(err.Errors.Where(e => !string.IsNullOrEmpty(e.ErrorMessage)).Select(e => e.ErrorMessage + " "))))
                };
                return Json(rp);
            } else {
                return null;
            }
        }

        protected IHttpActionResult ReplyFileNotExistMsg() {
            SUNCRMApiResponseBase rp = new SUNCRMApiResponseBase();
            rp.wCode = ERR_CODE_FILE_NOT_EXIST;
            rp.wSuccess = false;
            rp.wMessage = "File does not exist!";
            return Json(rp);
        }

        protected async Task<SetAgentDocumentsRp> SetDocumentsAsync(IDocumentService pDocumentService, string pRefTable, long pRefRID, string pCategory, SetDocumentsRt uploadDocumentsRt, SUNCRMApiResponseBase pRp) {
            return await pDocumentService.ManageDocuments(pRefRID, pRefTable, pCategory, uploadDocumentsRt.FileInfoList, uploadDocumentsRt.UpdBy)
                                            .ContinueWith(r => {
                                                SetAgentDocumentsRp response = (SetAgentDocumentsRp)pRp;
                                                response.DocumentResult = r.Result;
                                                return response;
                                            });
        }
    }
}