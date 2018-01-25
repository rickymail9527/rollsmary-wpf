using System;
using System.Collections.Generic;
using System.Web.Http;
using RollsMary.WebAPI.CRM.Models;

using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;

using Newtonsoft.Json;

namespace RollsMary.WebAPI.CRM.Controllers.V2 {

    public class ApiCRMController : ApiController
    {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;

        [HttpPost]
        public string GetVersion()
        {
            return "v2";
        }
        
    }
}
