using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web;
using System.Web.Http;
using System.Web.Http.ModelBinding;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V1
{
    public abstract class ApiSUNControllerBase : ApiController
    {
        protected SUNCRMApiResponseBase Execute<T>(SUNCRMApiResponseBase pRp, Func<SUNCRMApiResponseBase, T> logic)
        {
            if (pRp != null)
            {
                pRp.wCode = 0;
                pRp.wSuccess = true;
                pRp.wMessage = string.Empty;
            }
            try
            {
                return logic(pRp) as SUNCRMApiResponseBase;
            }
            catch (Exception e)
            {
                if (pRp == null)
                    pRp = new SUNCRMApiResponseBase();
                pRp.wCode = 999;
                pRp.wSuccess = false;
                pRp.wMessage = e.Message;
            }
            return pRp;
        }

        protected async Task<SUNCRMApiResponseBase> ExecuteAsync<T>(SUNCRMApiResponseBase pRp, Func<SUNCRMApiResponseBase, Task<T>> logic)
        {
            if (pRp != null)
            {
                pRp.wCode = 0;
                pRp.wSuccess = true;
                pRp.wMessage = string.Empty;
            }
            try
            {
                return await logic(pRp) as SUNCRMApiResponseBase;
            }
            catch (Exception e)
            {
                if (pRp == null)
                    pRp = new SUNCRMApiResponseBase();
                pRp.wCode = 999;
                pRp.wSuccess = false;
                pRp.wMessage = e.Message;
            }
            return await Task.Run(() => pRp);
        }

        protected IHttpActionResult CheckRequestValid()
        {
            if (!ModelState.IsValid)
            {
                var rp = new SUNCRMApiResponseBase()
                {
                    wCode = 101,
                    wSuccess = false,
                    wMessage = string.Join("\n\r",  ModelState.Values.Select(err => String.Concat(err.Errors.Where(e => !string.IsNullOrEmpty(e.ErrorMessage)).Select(e => e.ErrorMessage + " "))))
                };
                return Json(rp);
            }
            else
            {
                return null;
            }
        }

        protected IHttpActionResult ReplyFileNotExistMsg()
        {
            SUNCRMApiResponseBase rp = new SUNCRMApiResponseBase();
            rp.wCode = 404;
            rp.wSuccess = false;
            rp.wMessage = "File does not exist!";
            return Json(rp);
        }
    }
}