using System;
using System.Collections.Generic;
using System.Web.Http;
using RollsMary.WebAPI.UO.Models;

using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;

using Newtonsoft.Json;

namespace RollsMary.WebAPI.UO.Controllers.V2 {

    //[RoutePrefix("ApiUO/1.0")]
    public class ApiUOController : ApiController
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
