using System;
using System.Collections.Generic;
using System.Web.Http;
using RollsMary.WebAPI.SC.Models;

//using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.RequestModels.WebApi;

using Newtonsoft.Json;
using RollsMary.WebAPI.SC.Service;

namespace RollsMary.WebAPI.SC.Controllers.V2 {

    public class ApiSCController : ApiController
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
